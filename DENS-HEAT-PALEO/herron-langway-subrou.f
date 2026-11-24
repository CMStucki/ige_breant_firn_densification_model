! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
! Subroutines to run the Herron & Langway model in heat transfer coupled mode
! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

! ----------------------------------------------------------------------
! Driver for Herron & Langway (1980) densification (steady state version)
! ----------------------------------------------------------------------
      subroutine hldens_drive_steady(iopt_num, nz, dt, grav, gas_cst,
     -                               z_dens_surf, z_dens_end, surf_accu,
     -                               rho_surf, rho_ice, depth, temp_ice,
     -                               surf_dust, rho)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, nz
      double precision:: dt, grav, gas_cst, z_dens_surf, z_dens_end,
     -                   surf_accu, rho_surf, surf_dust
      double precision:: rho_ice(nz), depth(nz), temp_ice(nz)
      double precision:: drel(nz), rho(nz)

      integer:: iz, iend
      double precision:: press, depth_tmp
      double precision:: ddrel(nz)
      double precision:: hl_snow, hl_firn

! Initializations
! ---------------
      press = 0.d0
      drel(:) = rho(:)/rho_ice(1)

! Main depth loop
! ---------------
      do iz = 2, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .le. z_dens_surf) then
          rho(iz) = rho_surf
          drel(iz) = rho_surf/rho_ice(iz)

!       Snow densification
!       ------------------
        else if(rho(iz) .le. 0.55d0) then
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = hl_snow(drel(iz), gas_cst, rho_ice(iz),
     -                            temp_ice(iz), surf_accu, surf_dust)
              call lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = hl_snow(drel(iz), gas_cst, rho_ice(iz),
     -                          temp_ice(iz), surf_accu, surf_dust)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
          end if

!       Firn densification (WARNING: strictly valid only for rho < 0.8)
!       ------------------
        else if(depth(iz) .lt. z_dens_end) then
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = hl_firn(drel(iz), gas_cst, rho_ice(iz),
     -                            temp_ice(iz), surf_accu, surf_dust)
              call lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = hl_firn(drel(iz), gas_cst, rho_ice(iz),
     -                          temp_ice(iz), surf_accu, surf_dust)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
          end if

        else
          drel(iz) = 1.d0

! End main depth loop
! -------------------
        end if
        if(depth(iz) .lt. z_dens_end-1) drel(iz+1) = drel(iz)
        rho(iz) =  drel(iz)*rho_ice(iz)

      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Driver for mechanical densification, Herron & Langway (1980) version
! ----------------------------------------------------------------------
      subroutine hldens_deriv(nz, gas_cst, z_dens_surf, z_dens_end,
     -                        surf_accu, rho_ice, depth, temp_ice,
     -                        surf_dust, rho, ddrel)

! Declarations
! ------------
      implicit none
      integer:: nz
      double precision:: gas_cst, z_dens_surf, z_dens_end, surf_accu,
     -                   surf_dust
      double precision:: rho_ice(nz), depth(nz), temp_ice(nz)
      double precision:: drel(nz), rho(nz), ddrel(nz)

      integer:: iz, iend
      double precision:: press, depth_tmp
      double precision:: hl_snow, hl_firn

! Main depth loop
! ---------------
      drel(:) = rho(:)/rho_ice(:)
      do iz = 1, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .le. z_dens_surf) then
          ddrel(iz) = 0.d0

!       Snow densification
!       ------------------
        else if(rho(iz) .le. 0.55d0) then
          ddrel(iz) = hl_snow(drel(iz), gas_cst, rho_ice(iz),
     -                        temp_ice(iz), surf_accu, surf_dust)

!       Firn densification (WARNING: strictly valid only for rho < 0.8)
!       ------------------
        else if(depth(iz) .lt. z_dens_end) then
          ddrel(iz) = hl_firn(drel(iz), gas_cst, rho_ice(iz),
     -                        temp_ice(iz), surf_accu, surf_dust)

        else
          ddrel(iz) = 0.d0

        end if

      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function hl_snow: Herron & Langway (1980) snow densification speed
! ----------------------------------------------------------------------
      double precision function hl_snow(drel, gas_cst, rho_ice,
     -                                  temp, accu, surf_dust)

! Declarations
! ------------
      implicit none
      double precision:: drel, gas_cst, rho_ice, temp, accu, surf_dust
      double precision:: pre_exp, activ_en, accu_expon
      double precision:: f1, beta, dust_crit

! Initializations
! ---------------
      pre_exp = 11.0d0
      activ_en = 1.0160d4
      accu_expon = 1.0d0  ! Value consistent with the model's "zeta formulation"
      f1 = 1.025d0        ! Possibly use different value if called by PB model
      beta = 0.01d0       ! Possibly use different value if called by PB model
      dust_crit = 0.5d0

! Include dust effect as in Freitag et al., 2013
! ----------------------------------------------
! Use negative dust concentrations to exclude dust effect
      if(surf_dust .gt. dust_crit) then
        activ_en = f1*(1.d0-beta*log(surf_dust/dust_crit))*activ_en
      else if(surf_dust .ge. 0.d0) then
        activ_en = f1*activ_en
      end if

! Densification speed (relative density unit)
! -------------------
      hl_snow = pre_exp*exp(-activ_en/gas_cst/temp)
     -        * (accu**accu_expon)*(1.d0-drel)

! End function
! ------------
      end

! ----------------------------------------------------------------------
! function hl_firn: Herron & Langway (1980) firn densification speed
! ----------------------------------------------------------------------
      double precision function hl_firn(drel, gas_cst, rho_ice,
     -                                  temp, accu, surf_dust)

! Declarations
! ------------
      implicit none
      double precision:: drel, gas_cst, rho_ice, temp, accu, surf_dust
      double precision:: pre_exp, activ_en, accu_expon
      double precision:: f1, beta, dust_crit

! Initializations
! ---------------
      pre_exp = 575.0d0
      activ_en = 2.1400d4
      accu_expon = 0.5d0
      f1 = 1.025d0
      beta = 0.01d0
      dust_crit = 0.5d0

! Include dust effect as in Freitag et al., 2013
! ----------------------------------------------
! Use negative dust concentrations to exclude dust effect
      if(surf_dust .gt. dust_crit) then
        activ_en = f1*(1.d0-beta*log(surf_dust/dust_crit))*activ_en
      else if(surf_dust .ge. 0.d0) then
        activ_en = f1*activ_en
      end if

! Densification speed (relative density unit)
! -------------------
      hl_firn = pre_exp*exp(-activ_en/gas_cst/temp)
     -        * (accu**accu_expon)*(1.d0-drel)

! End function
! ------------
      end
