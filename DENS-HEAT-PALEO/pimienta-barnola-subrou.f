! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
! Subroutines to run the Pimienta & Barnola model in heat transfer coupled mode
! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

! ----------------------------------------------------------------------
! Driver for Pimienta & Barnola densification (steady state version)
! ----------------------------------------------------------------------
      subroutine pbdens_drive_steady(iopt_num, nz, dt, grav, gas_cst,
     -                               z_dens_surf, z_dens_end, surf_accu,
     -                               rho_surf, press_atm, mair, rho_ice, 
     -                               a_ice, q_ice, drel_co, depth,
     -                               temp_ice, surf_dust, rho)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, nz
      double precision:: dt, grav, gas_cst, z_dens_surf, z_dens_end,
     -                   surf_accu, rho_surf, press_atm, mair
      double precision:: surf_dust, a_ice, q_ice, drel_co
      double precision:: rho_ice(nz), depth(nz), temp_ice(nz)
      double precision:: drel(nz), rho(nz)

      integer:: iz, iz_co, iend
      double precision:: press, depth_tmp, press_co, press_eff
      double precision:: ddrel(nz)
      double precision:: hl_snow, pb_firn, cyl

! Initializations
! ---------------
      press = 0.d0
      iz_co = 1
      drel(:) = rho(:)/rho_ice(1)

! Main depth loop
! ---------------
      do iz = 2, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .le. z_dens_surf) then
          rho(iz) = rho_surf
          drel(iz) = rho_surf/rho_ice(iz)
          press = rho_surf*1.d3*grav*depth(iz)*1.d-5

!       Snow densification
!       ------------------
        else if(rho(iz) .lt. 0.55d0) then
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
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if

!       Firn densification
!       ------------------
        else if(rho(iz) .lt. 0.8d0) then
          iz_co = iz
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = pb_firn(drel(iz), gas_cst, rho_ice(iz),
     -                            temp_ice(iz), press, surf_dust)
              call lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = pb_firn(drel(iz), gas_cst, rho_ice(iz),
     -                          temp_ice(iz), press, surf_dust)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if

!       Pimienta densification (ice, cylindrical pores)
!       -----------------------------------------------
        else if(depth(iz) .lt. z_dens_end) then
          press_co = press_atm*exp(mair*grav*depth(iz_co)  ! 2014 - surf press
     -                         /(gas_cst*temp_ice(iz_co))) ! 2014   in input
!         press_co = press_atm
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                        press_co, press_eff, gas_cst,
     -                        q_ice, a_ice)
              call lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                      press_co, press_eff, gas_cst, q_ice, a_ice)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if

        else
          drel(iz) = 1.d0

! End main depth loop
! -------------------
        end if
        if(depth(iz+1) .lt. z_dens_end) drel(iz+1) = drel(iz)
        rho(iz) =  drel(iz)*rho_ice(iz)

      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Driver for mechanical densification, Pimienta & Barnola version
! ----------------------------------------------------------------------
      subroutine pbdens_deriv(iopt_num, nz, dt, grav, gas_cst,
     -                        z_dens_surf, z_dens_end, surf_accu,
     -                        rho_surf, press_atm, mair, rho_ice, 
     -                        a_ice, q_ice, drel_co, depth,
     -                        temp_ice, surf_dust, rho, ddrel)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, nz
      double precision:: dt, grav, gas_cst, z_dens_surf, z_dens_end,
     -                   surf_accu, rho_surf, press_atm, mair
      double precision:: surf_dust, a_ice, q_ice, drel_co
      double precision:: rho_ice(nz), depth(nz), temp_ice(nz)
      double precision:: drel(nz), rho(nz), ddrel(nz)

      integer:: iz, iz_co, iend
      double precision:: press, depth_tmp, press_co, press_eff
      double precision:: hl_snow, pb_firn, cyl

! Initializations
      press = 0.d0
      iz_co = 1

! Main depth loop
! ---------------
      drel(:) = rho(:)/rho_ice(:)
      do iz = 2, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .lt. z_dens_surf) then
          press = rho_surf*1.d3*grav*depth(iz)*1.d-5
          ddrel(iz) = 0.d0

!       Snow densification
!       ------------------
        else if(rho(iz) .lt. 0.55d0) then
          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel(iz) = hl_snow(drel(iz), gas_cst, rho_ice(iz),
     -                        temp_ice(iz), surf_accu, surf_dust)

!       Firn densification
!       ------------------
        else if(rho(iz) .lt. 0.8d0) then
          iz_co = iz
          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel(iz) = pb_firn(drel(iz), gas_cst, rho_ice(iz),
     -                        temp_ice(iz), press, surf_dust)

!       Pimienta densification (ice, cylindrical pores)
!       -----------------------------------------------
        else if(depth(iz) .lt. z_dens_end) then
          press_co = press_atm*exp(mair*grav*depth(iz_co)  ! 2014 - surf press
     -                         /(gas_cst*temp_ice(iz_co))) ! 2014   in input
          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel(iz) = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                    press_co, press_eff, gas_cst,
     -                    q_ice, a_ice)
         else
          ddrel(iz) = 0.d0

! End main depth loop
! -------------------
        end if
      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function pb_firn: Barnola et al. (1991) firn densification speed
! ----------------------------------------------------------------------
      double precision function pb_firn(drel, gas_cst, rho_ice,
     -                                  temp, press, surf_dust)

! Declarations
! ------------
      implicit none
      double precision:: drel, gas_cst, rho_ice,
     -                   temp, press, surf_dust
      double precision:: pre_exp, rho, q_firn
      double precision:: f1, beta, dust_crit

! Initializations
! ---------------
      pre_exp = 2.54d4*1.d-3*(365.25d0*24.d0*3600.d0)
      rho = drel*rho_ice
      q_firn = 6.0d+4
      f1 = 1.015d0
      beta = 0.0105d0
      dust_crit = 0.5d0

! Include dust effect as in Freitag et al., 2013
! ----------------------------------------------
! Use negative dust concentrations to exclude dust effect
      if(surf_dust .gt. dust_crit) then
        q_firn = f1*(1.d0-beta*log(surf_dust/dust_crit))*q_firn
      else if(surf_dust .ge. 0.d0) then
        q_firn = f1*q_firn
      end if

! Densification speed (relative density unit)
! -------------------
      pb_firn = drel*pre_exp*exp(-q_firn/gas_cst/temp)*press**3
     -        * (10.d0)**(-37.455d0*rho**3 + 99.743d0*rho**2
     -                    - 95.027d0*rho + 30.673d0)

! End function
! ------------
      end
