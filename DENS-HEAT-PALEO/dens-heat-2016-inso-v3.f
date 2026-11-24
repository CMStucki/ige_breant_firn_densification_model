! ----------------------------------------------------------------------
! Non steady state densification model with heat transfer calculation
! -------------------------------------------------------------------
! Adapted from:
! - Arnaud, L., Barnola, J.-M., and Duval, P.: Physical modeling of the
!   densification of snow/firn and ice in the upper part of polar ice
!   sheets, In: The physics of ice core records, pp. 285–305, 2000.
! - Goujon, C., Barnola, J.-M., and Ritz, C.: Modeling the densification
!   of firn including heat diffusion: application to close-off, Journal
!   of Geophysical Research, 108, ACL10.1–ACL10.18, 2003.
! ---------------------------------------------------------------------
! This model version is under development at Laboratoire de Glaciologie et 
! Geophysique de l'Environnement, France.
! DO NOT SHARE WITH ANYBODY WITHOUT EXPLICIT PERMISSION FROM P. MARTINERIE
! IT SHOULD BE USED ONLY FOR TESTING AND CONSIDERED AS UNPUBLISHED
! Contact: patricia@lgge.obs.ujf-grenoble.fr
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: iopt_conv, nt_chrono, nz_out, nz, it_inp, it_inp_old,
     -          iz, iz_out, iz_co, nz_out_inp, nz2, nz_mul, it_inso,
     -          itest_inso, iopt_tac, iopt_tac2
      double precision:: start_date, end_date, surf_temp, thickness_rm,
     -                   shape_fact, base_velo, base_temp, surf_dust,
     -                   surf_inso, inso_min, inso_max, inso_moy,
     -                   aa_inso, bb_inso, cc_inso
      double precision:: rho_surf, press_atm, z_conv
      double precision, dimension(:), allocatable:: depth_inp, age_inp,
     -                                temp_inp, accu_inp, dust_inp,
     -                                depth_out, depth_out_inp,
     -                                inso_inp
      double precision, dimension(:), allocatable:: depth, rho, rho_new
      double precision, dimension(:), allocatable:: ddrel
      double precision, dimension(:), allocatable:: w_mid, w_dens
      character(len=180):: file_inp_chrono, file_depth_out

      integer:: nt_start, itest_gamma, iopt_num, iopt_dens, iit, 
     -          iz_conv, iz_dens_end, itest_drho_dz, iz_drho_dz
      double precision:: grav, gas_cst, mair, pi
      double precision:: dz_tmp, ddz_tmp, dz_snow, z_dens_end, depth_tmp
      double precision:: drel_co, drel_d0, eps, gamma
      double precision:: z_d0, z_d0_eps, z_drel_cyl, z_drel_spher
      double precision:: q_firn, a_firn, q_ice, a_ice
      double precision:: q_firn0, a_firn0, q_firn30, a_firn30
      double precision:: q_firn60, a_firn60
      double precision:: z_dens_surf, temp_firn, accu_firn
      double precision:: drho_dz, drho_dz_old

      integer:: nt, it, nz0, nz1, nloop_therm, il, itest_print
      double precision:: thickness, surf_accu, accu_max, accu_moy,
     -                   temp_moy, dt, time, z_time
      double precision, dimension(:), allocatable:: temp_ice, rho_ice,
     -                                heat_cap, conduc, temp_ice_new

      double precision:: crit_lid
      double precision, dimension(:), allocatable:: surf_depth,
     -                                surf_age, depth_cod, dage_cod,
     -                                temp_cod, depth_lid, dage_lid,
     -                                temp_lid, depth_conv, dage_conv,
     -                                temp_conv, temp_surf, temp_mean,
     -                                sink, lidie
      double precision, dimension(:), allocatable:: air_cont,
     -                                porvol_co
      double precision, dimension(:), allocatable:: d15n_g, d40ar_g,
     -                                d15n_th, d40ar_th

      double precision, dimension(:), allocatable:: rho_inp, w_inp

      double precision:: interpol

! Read input parameters
! ---------------------
      print*,'Chronology file name?'
      read*, file_inp_chrono
      print*,'Start date (input file unit)?'
      read*, start_date
      print*,'End date (input file unit)?'
      read*, end_date
      print*,'Surface temperature (Celcius)?'
      read*, surf_temp
      print*,'Ice sheet thickness (real meters)?'
      read*, thickness_rm
      print*,'Ice sheet shape factor?'
      read*, shape_fact
      print*,'Basal vertical velocity (m of ice/yr)?'
      read*, base_velo
      print*,'Basal temperature? (>0 if melting)'
      read*, base_temp
      print*,'Surface density (g/cm3)?'
      read*, rho_surf
      print*,'Critical density (relative to ice)?'
      read*, drel_d0
      print*,'Atmospheric pressure (bar, at surface)?'
      read*, press_atm
      print*,'Convective zone depth?'
      read*, z_conv
      print*,'Convective zone choice (0/1/2)?'
      read*, iopt_conv
      print*,'Epsilon parameter?'
      read*, eps
      print*,'Closed/total porosity at LID?'
      read*, crit_lid
      print*,'File for gas age output depths?'
      read*, file_depth_out

! Read input chronology file
! --------------------------
! temp_inp: temperature difference with present day surface temperature
! accu_inp: accumulation in cm water equivalent per year
      open(10, file=file_inp_chrono)
      nt_chrono = 0
      do
        read(10,*,end=100)
        nt_chrono = nt_chrono + 1
      end do
 100  rewind(10)
      allocate(depth_inp(nt_chrono))
      allocate(age_inp(nt_chrono))
      allocate(temp_inp(nt_chrono))
      allocate(accu_inp(nt_chrono))
      allocate(dust_inp(nt_chrono))
      allocate(inso_inp(nt_chrono))
      accu_max = 0.d0
      accu_moy = 0.d0
      temp_moy = 0.d0
      inso_max = 0.d0
      inso_min = 1.d6
      inso_moy = 0.d0
      do it = 1, nt_chrono
        read(10,*) depth_inp(it), age_inp(it), temp_inp(it),
     -             accu_inp(it), dust_inp(it), inso_inp(it)
        accu_max = max(accu_inp(it), accu_max)
        inso_min = min(inso_inp(it), inso_min)
        inso_max = max(inso_inp(it), inso_max)
        inso_moy = inso_moy + inso_inp(it)
        temp_moy = temp_moy + temp_inp(it)
        accu_moy = accu_moy + accu_inp(it)
      end do
      close(10)
      inso_moy = inso_moy / real(nt_chrono)
      temp_moy = temp_moy / real(nt_chrono)
      accu_moy = accu_moy / real(nt_chrono)
      print*,'Inso min max moy', inso_min, inso_max, inso_moy

! Read output depths for gas ages
! -------------------------------
      open(10, file=file_depth_out)
      nz_out_inp = 0
      do
        read(10,*,end=200)
        nz_out_inp = nz_out_inp + 1
      end do
 200  rewind(10)
      allocate(depth_out_inp(nz_out_inp))
      allocate(depth_out(nz_out_inp))
      nz_out = 0
      do iz = 1, nz_out_inp
        read(10,*) depth_out_inp(iz)
! Make sure that output depths are within the range of input depths
        if(depth_out_inp(iz) .lt. depth_inp(1)) cycle  ! Edge effect
        if(depth_out_inp(iz) .gt. depth_inp(nt_chrono)) exit  ! Edge effect
        nz_out = nz_out + 1
        depth_out(nz_out) = depth_out_inp(iz)
      end do
      close(10)

! Unit conversions
! ----------------
! Make sure that start and end dates are within the range of input dates
      start_date = min(start_date, age_inp(nt_chrono))
      end_date = max(end_date, age_inp(1))
! Time going forward
      start_date = -start_date
      end_date = -end_date
      do it = 1, nt_chrono
        age_inp(it) = -age_inp(it)                          ! time going forward
        temp_inp(it) = temp_inp(it) + surf_temp + 273.15d0  ! Kelvin
        accu_inp(it) = accu_inp(it)*1.d-2                   ! m w. eq. / yr
!       dust_inp(it) = -dust_inp(it)                        ! nodust calculation
!       dust_inp(it) = -1.d0                                ! nodust PM5
        if(dust_inp(it) .ge. 0.d0) then
          dust_inp(it) = max(2.0d0, dust_inp(it))           ! min dust PM5
          dust_inp(it) = min(dust_inp(it), 50.d0)           ! max dust PM5
        end if
!       inso_inp(it) = -1.d0                                ! noinso CB
      end do
      base_temp = base_temp + 273.15d0
      accu_max = accu_max*1.d-2
      accu_moy = accu_moy*1.d-2
      temp_moy = temp_moy + surf_temp + 273.15d0

      open(11, file='inp_temp_test.txt')
      do it = 1, nt_chrono
        write(11,'(f7.2, x, f8.3)') depth_inp(it), temp_inp(it)-273.15d0
!       temp_inp(it) = temp_moy  ! Test fixed temp.
!       accu_inp(it) = accu_moy  ! Test fixed accu.
      end do
      close(11)

! Air content calculation options (no inso : uncomment line above)
! -------------------------------
      iopt_tac = 1 ! calculation with Martinerie et al., JGR, 1994
!     iopt_tac = 2 ! calculation with Vc = f(accu)
!!    iopt_tac = 3 ! OBSOLETE Vc = f(accu), used for drel_co
!     iopt_tac = 4 ! calculation with Goujon et al., JGR, 2003

      iopt_tac2 = 0 ! Do not use modified Vc in densification module
!     iopt_tac2 = 1 ! Use modified Vc in densification module

      aa_inso = 1.5d-3  ! amplitude of TAC variability due to insolation
      bb_inso = 372.7d0 ! Long term mean insolation (EDC)
      cc_inso = 381.5d0 ! current insolation (EDC)

! Define initial surface temperature and accumulation
! ---------------------------------------------------
! Find closest date in chronology file
        nt_start = nt_chrono
        do it = nt_chrono, 2, -1
          if(age_inp(it) .le. start_date) then
            nt_start = it
          else
            exit
          end if
        end do
!       print*,'nt_start', nt_start, start_date, age_inp(nt_start)
! Interpolate surface temperature and accumulation
        surf_temp = interpol(start_date,
     -                       age_inp(nt_start), age_inp(nt_start-1),
     -                       temp_inp(nt_start), temp_inp(nt_start-1))
        surf_accu = interpol(start_date,
     -                       age_inp(nt_start), age_inp(nt_start-1),
     -                       accu_inp(nt_start), accu_inp(nt_start-1))
        z_time = interpol(start_date,
     -                    age_inp(nt_start), age_inp(nt_start-1),
     -                    depth_inp(nt_start), depth_inp(nt_start-1))
        surf_dust = interpol(start_date,
     -                       age_inp(nt_start), age_inp(nt_start-1),
     -                       dust_inp(nt_start), dust_inp(nt_start-1))
        surf_inso = interpol(start_date,
     -                       age_inp(nt_start), age_inp(nt_start-1),
     -                       inso_inp(nt_start), inso_inp(nt_start-1))
      accu_firn = surf_accu

! Build working depth grid
! ------------------------
!     nz = thickness_rm*5 + 1
!     allocate(depth(nz))
!     dz_snow = 0.2d0
!     do iz = 1, nz
!       depth(iz) = real(iz-1)*dz_snow
!     end do

      dz_snow = 0.25d0
!!    dz_snow = 0.10d0                                  ! 2014
      if(thickness_rm .lt. 150.d0) then
!!    if(thickness_rm .lt. 200.d0) then                 ! 2014
        nz = anint(thickness_rm/dz_snow) + 1
        dz_tmp = thickness_rm/real(nz-1)
        allocate(depth(nz))
        do iz = 1, nz
          depth(iz) = real(iz-1)*dz_tmp
        end do
      else if(thickness_rm .lt. 550.d0) then
        nz0 = anint(150.d0/dz_snow) + 1
        nz = nz0 + anint((thickness_rm-150.0d0)/2.5d0)
        dz_tmp = (thickness_rm-150.d0)/real(nz-nz0)
!!      nz0 = anint(200.d0/dz_snow) + 1                 ! 2014
!!      nz = nz0 + anint((thickness_rm-200.0d0)/1.0d0)  ! 2014
!!      dz_tmp = (thickness_rm-200.d0)/real(nz-nz0)     ! 2014
        allocate(depth(nz))
        do iz = 1, nz0
          depth(iz) = real(iz-1)*dz_snow
        end do
        do iz = nz0+1, nz
          depth(iz) = 150.d0+real(iz-nz0)*dz_tmp
!!        depth(iz) = 200.d0+real(iz-nz0)*dz_tmp        ! 2014
        end do
      else
        nz0 = anint(150.d0/dz_snow) + 1
        nz1 = nz0 + anint((550.0d0-150.0d0)/2.5d0)
        nz = nz1 + anint((thickness_rm-550.0d0)/25.d0)
!!      nz0 = anint(200.d0/dz_snow) + 1                 ! 2014
!!      nz1 = nz0 + anint((550.0d0-200.0d0)/1.0d0)      ! 2014
!!      nz = nz1 + anint((thickness_rm-550.0d0)/10.d0)  ! 2014
        dz_tmp = (thickness_rm-550.d0)/real(nz-nz1)
        allocate(depth(nz))
        do iz = 1, nz0
          depth(iz) = real(iz-1)*dz_snow
        end do
        do iz = nz0+1, nz1
          depth(iz) = 150.d0+real(iz-nz0)*2.5d0
!!        depth(iz) = 200.d0+real(iz-nz0)*1.0d0         ! 2014
        end do
        do iz = nz1+1, nz
          depth(iz) = 550.d0+real(iz-nz1)*dz_tmp
        end do
      end if
      depth(nz) = min(depth(nz), thickness_rm)

! Initialize time parameters
! --------------------------
!     dt = 1.d0  ! Used in old model
      dt = 3.d-1/accu_max        ! 2003 grid
!!    dt = 3.d-1/accu_max/2.5d0  ! 2014 grid
      nt = anint((end_date-start_date)/dt)
      dt = (end_date-start_date)/real(nt)
      time = start_date
      print*,'nt dt', nt, dt

! Initialize ice sheet temperature profile with linear decrease
! -------------------------------------------------------------
      allocate(temp_ice(nz))
      temp_ice(1) = surf_temp
      do iz = 2, nz
        temp_ice(iz) = (temp_ice(1)-min(base_temp, 270.d0))
     -                *(1.d0-depth(iz)/depth(nz))
     -                 + min(base_temp, 270.d0)
      end do

! Initialize physical parameters
! ------------------------------

! Gravity constant
      grav = 9.81d0  ! 2014 negligible effect

! Gas constant (J K-1 mol-1)
      gas_cst = 8.31436d0  ! 2014 negligible effect

! Molecular mass of air (kg/mol)
      mair = 28.96d-3

! pi
      pi = 3.14159d0

! Initialize constant density related parameters
! ----------------------------------------------
! Define surface density - WARNING: erases input value
!     rho_surf = 0.3689d0   ! 2014 (V1)
!     rho_surf = 0.37d0     ! 2014
      rho_surf = 0.35d0     ! 2016 (V2)

! Epsilon factor for continuity between Alley and Arzt 
! WARNING: erases input value
!     eps = 0.03d0          ! 2003
      eps = 0.05d0          ! 2014

! Top and bottom depths for density calculation
!     z_dens_surf = 2.d0  ! 2003
      z_dens_surf = 0.d0  ! 2014
      z_dens_end = 525.d0
      iz_dens_end = 1
      do iz = 1, nz
        if(depth(iz) .le. z_dens_end) then
          iz_dens_end = iz
        else
          exit
        end if
      end do

! Initialize temperature dependent density related parameters
! -----------------------------------------------------------
      iopt_dens = 1    ! Goujon et al., 2003 densification scheme
!     iopt_dens = 2    ! Barnola et al., 1991 densification scheme
!     iopt_dens = 3    ! Herron and Langway, 1980 densification scheme
      allocate(rho_ice(nz))
      iz_co = anint(80.d0/dz_snow)
      CALL dens_phys_param(nz, temp_ice, rho_ice, q_firn,
     -                     a_firn, q_ice, a_ice, iz_co, drel_d0,
     -                     drel_co, temp_firn, surf_dust,
     -                     q_firn0, a_firn0, q_firn30, a_firn30,
     -                     q_firn60, a_firn60, accu_firn, surf_inso,
     -                     aa_inso, bb_inso, cc_inso, iopt_tac,
     -                     iopt_tac2, iopt_dens)

! Initialize density profile
! --------------------------
      allocate(rho(nz))
      allocate(rho_new(nz))
      allocate(ddrel(nz))

      iopt_num = 0     ! Lagrangian calculation
!     iopt_num = 1     ! Eulerian calculation
      gamma = 3.0d9    ! Fixed viscosity value
      do iz = 1, nz
        if(depth(iz) .lt. z_dens_end) then
          rho(iz) = rho_surf
        else
          rho(iz) = rho_ice(1)
        end if
      end do
!     itest_gamma = 1  ! Fixed viscosity (above gamma value)
      itest_gamma = 0  ! Calculated viscosity

      if(iopt_dens .eq. 1) then
       CALL dens_drive_steady(iopt_num, itest_gamma, nz, dt, grav, mair,
     -                        gas_cst, pi, depth, temp_ice, rho_ice,
     -                        surf_accu, rho_surf, z_dens_surf, q_firn,
     -                        a_firn, q_ice, a_ice, drel_d0, drel_co,
     -                        press_atm, dz_snow, eps, z_dens_end,
     -                        rho, ddrel, temp_firn, iz_co, q_firn0,
     -                        a_firn0, q_firn30, a_firn30, q_firn60,
     -                        a_firn60)


      else if(iopt_dens .eq. 2) then
       do il = 1, 3
         CALL pbdens_drive_steady(iopt_num, nz, dt, grav, gas_cst,
     -                            z_dens_surf, z_dens_end, surf_accu,
     -                            rho_surf, press_atm, mair, rho_ice,
     -                            a_ice, q_ice, drel_co, depth,
     -                            temp_ice, surf_dust, rho)
       end do

      else if(iopt_dens .eq. 3) then
       do il = 1, 3
         CALL hldens_drive_steady(iopt_num, nz, dt, grav, gas_cst,
     -                            z_dens_surf, z_dens_end, surf_accu,
     -                            rho_surf, rho_ice, depth, temp_ice,
     -                            surf_dust, rho)
       end do
      else
        stop 'wrong value of iopt_dens'
      end if

! Write initial density profile
      open(11, file='dens_ini.txt')
      do iz = 1, nz
        write(11,'(f7.2, x, f9.5)') depth(iz), rho(iz)
      end do
      close(11)

! Ice sheet thickness in meters of ice
      thickness = 0.d0
      do iz = 2, nz
        thickness = thickness + (rho(iz-1)+rho(iz))*0.5d0
     -                         *(depth(iz)-depth(iz-1))/rho_ice(iz)
      end do


! Calculate basal temperature when basal melting occurs
! -----------------------------------------------------
! described in Section 2.7.2 and equation (8) of Goujon et al., JGR, 2003
      if(base_temp .gt. 273.15d0) then
        base_temp = -7.4d-3*917.d-5*grav*thickness-0.024
        base_temp = base_temp + 273.15d0
      end if

! Initialize time loop
! --------------------
      allocate(w_mid(nz))
      allocate(w_dens(nz))
      allocate(heat_cap(nz))
      allocate(conduc(nz))
      allocate(temp_ice_new(nz))
      allocate(surf_depth(nt))
      allocate(surf_age(nt))
      allocate(depth_cod(nt))
      allocate(dage_cod(nt))
      allocate(temp_cod(nt))
      allocate(depth_conv(nt))
      allocate(dage_conv(nt))
      allocate(temp_conv(nt))
      allocate(depth_lid(nt))
      allocate(dage_lid(nt))
      allocate(temp_lid(nt))
      allocate(temp_surf(nt))
      allocate(temp_mean(nt))
      allocate(sink(nt))
      allocate(lidie(nt))
      allocate(air_cont(nt))
      allocate(porvol_co(nt))

!     Set convective zone depth parameters
!     iopt_conv=1: depth_conv is set to z_d0 in age calculation
      if(iopt_conv .eq. 0) then
        iz_conv = 1
      else if(iopt_conv .eq. 1) then
        iz_conv = 1
        do iz = 2, nz
          if(rho(iz)/rho_ice(iz) .le. drel_d0+eps) then
            iz_conv = iz
          else
            exit
          end if
        end do
        depth_conv(1) = depth(iz_conv)
      else if(iopt_conv .eq. 2) then
        iz_conv = anint(2.d0/dz_snow) + 1
      else
        stop 'wrong input value for iopt_conv'
      end if

      nloop_therm = 10000
      it_inp = nt_start
      it_inp_old = nt_start
      iz_out = nz_out
      open(12, file='dens_thresh.txt')
      itest_print = 0
      sink(:) = 0.d0
      it_inso = nt_start

! Start time loop
! ---------------
      do it = 1, nt
        time = time + dt
        if(time .gt. end_date) exit

!       Calculate current surface temperature and accumulation
!       ------------------------------------------------------
!       Find closest date in chronology file
        do iit = it_inp, 2, -1
          if(age_inp(iit) .le. time) then
            it_inp = iit
          else
            exit
          end if
        end do
        itest_print = 0
        if(it_inp .ne. it_inp_old) then
          itest_print = 1
        end if
        it_inp_old = it_inp
!       Interpolate surface temperature accumulation
        surf_temp = interpol(time, age_inp(it_inp), age_inp(it_inp-1),
     -                       temp_inp(it_inp), temp_inp(it_inp-1))
        surf_accu = interpol(time, age_inp(it_inp), age_inp(it_inp-1),
     -                       accu_inp(it_inp), accu_inp(it_inp-1))
!       surf_accu = surf_accu*rho_ice(1)  ! m w. eq. /yr
        z_time = interpol(time, age_inp(it_inp), age_inp(it_inp-1),
     -                    depth_inp(it_inp), depth_inp(it_inp-1))
        temp_ice(1) = surf_temp
        surf_depth(it) = z_time
        surf_age(it) = time
        surf_dust = interpol(time, age_inp(it_inp), age_inp(it_inp-1),
     -                       dust_inp(it_inp), dust_inp(it_inp-1))
!       surf_inso = interpol(time, age_inp(it_inp), age_inp(it_inp-1),
!    -                       inso_inp(it_inp), inso_inp(it_inp-1))
!       if(time .gt. age_inp(it_inp-1) .or.
!    -     time .lt. age_inp(it_inp)) then
!         print*, age_inp(it_inp-1), time, age_inp(it_inp)
!         stop 'time interpolation error'
!       end if

!       Calculate ice sheet vertical speed and ice thickness
!       ----------------------------------------------------
        CALL vertic_speed(nz, shape_fact, base_velo, depth, rho,
     -                    rho_ice, surf_accu, w_mid, thickness)

!       Calculate thermal properties of firn and ice
!       --------------------------------------------
        do il = 1, nloop_therm
          CALL therm_prop(nz, rho_ice, temp_ice, rho, heat_cap, conduc)

!       Calculate ice sheet temperature
!       -------------------------------
          CALL diffusion(conduc, heat_cap, w_mid, temp_ice,
     -                   temp_ice_new, surf_temp, base_temp,
     -                   dt, depth, nz, iz_conv)
          temp_ice(:) = temp_ice_new(:)
        end do
        nloop_therm = 1  ! loop only at first time step

!       Update temperature dependent density related parameters
!       -------------------------------------------------------
        CALL dens_phys_param(nz, temp_ice, rho_ice, q_firn,
     -                       a_firn, q_ice, a_ice, iz_co, drel_d0,
     -                       drel_co, temp_firn, surf_dust,
     -                       q_firn0, a_firn0, q_firn30, a_firn30,
     -                       q_firn60, a_firn60, accu_firn, surf_inso,
     -                       aa_inso, bb_inso, cc_inso, iopt_tac,
     -                       iopt_tac2, iopt_dens)
        do iz = 1, nz
          w_dens(iz) = surf_accu/rho(iz)
        end do

!       Calculate time derivative of relative density
!       ---------------------------------------------
!       itest_gamma = 1  ! Fixed viscosity (above gamma value)
        itest_gamma = 0  ! Calculated viscosity

        if(iopt_dens .eq. 1) then
          CALL dens_deriv(iopt_num, itest_gamma, nz, dt, grav, mair,
     -                    gas_cst, pi, depth, temp_ice, rho_ice,
     -                    surf_accu, rho_surf, z_dens_surf, q_firn,
     -                    a_firn, q_ice, a_ice, drel_d0, drel_co,
     -                    press_atm, dz_snow, eps, z_dens_end,
     -                    rho, ddrel, z_d0, z_d0_eps, z_drel_cyl,
     -                    z_drel_spher, gamma, temp_firn, iz_co,
     -                    q_firn0, a_firn0, q_firn30, a_firn30,
     -                    q_firn60, a_firn60)

        else if(iopt_dens .eq. 2) then
          CALL pbdens_deriv(iopt_num, nz, dt, grav, gas_cst,
     -                      z_dens_surf, z_dens_end, surf_accu,
     -                      rho_surf, press_atm, mair, rho_ice,
     -                      a_ice, q_ice, drel_co, depth,
     -                      temp_ice, surf_dust, rho, ddrel)

        else if(iopt_dens .eq. 3) then
          CALL hldens_deriv(nz, gas_cst, z_dens_surf, z_dens_end,
     -                      surf_accu, rho_ice, depth, temp_ice,
     -                      surf_dust, rho, ddrel)
        end if

!       Calculate density profile
!       -------------------------
        do iz = 2, nz
          if(depth(iz) .le. z_dens_surf) then
            rho(iz) = rho_surf
            cycle
          end if

!         Lagrangian
!         ----------
          if(iopt_num .eq. 0) then
            depth_tmp = depth(iz)
            rho(iz) = rho(iz) + ddrel(iz)*rho_ice(iz)*dt
            depth_tmp = depth_tmp + dt*surf_accu/
     -                           (rho(iz)-ddrel(iz)*rho_ice(iz)*dt/2.d0)
            rho(iz) = interpol(depth(iz),
     -                         depth(iz-1), depth_tmp,
     -                         rho(iz-1), rho(iz))

!         Eulerian compaction component
!         -----------------------------
          else
            rho(iz) = rho(iz) + ddrel(iz)*rho_ice(iz)*dt
          end if
          if(depth(iz) .ge. z_dens_end) rho(iz) = rho_ice(iz)
        end do

!       Eulerian compaction + sinking components
!       ----------------------------------------
        if(iopt_num .eq. 1) then
!         w_mid used in 2003 model eulerian solver
!         CALL dens_solve(nz, iz_dens_end, rho, w_mid, dt, depth,
!    -                    dz_snow, rho_new)
!         Use w_dens to get same results as 2003 model with iopt_num=1
          CALL dens_solve(nz, iz_dens_end, rho, w_dens, dt, depth,
     -                    dz_snow, rho_new)
          rho(:) = rho_new(:)
        end if

!       Check deviations from monotonous density profile
!       ------------------------------------------------
!       Note: drho/dz increasing with depth does occur near the surface (see
!             Alley, 1987) and in deep ice due to thermal variations of rho_ice
        itest_drho_dz = 0
        iz_drho_dz = 0
        drho_dz = (rho(59)-rho(58))/dz_snow
        do iz = 60, nint(150.d0*dz_snow)+20  ! Restricted depth range
          drho_dz_old = drho_dz
          drho_dz = (rho(iz)-rho(iz-1))/(depth(iz)-depth(iz-1))
          if(drho_dz .gt. drho_dz_old*1.01d0) then
            itest_drho_dz = itest_drho_dz + 1
            if(itest_drho_dz .eq. 1) iz_drho_dz = iz
          end if
        end do

!       Write density threshold depths
!       ------------------------------
        if(itest_print .eq. 1) then
          write(12,'(f12.3, x, f15.3, 4(x, f12.2), x, g12.5, 2(x,i4))')
     -          z_time, -1.d-3*time, z_d0, z_d0_eps, z_drel_cyl,
     -          z_drel_spher, gamma*1.d-9, itest_drho_dz, iz_drho_dz
        end if

!       Write anomalous density profile (if occurring)
!       -------------------------------
!       if(itest_drho_dz .gt. 0) then
!         open(13, file='dens_anomaly.txt')
!         do iz = 1, nz
!           write(13,'(f7.2, x, f9.5)') depth(iz), rho(iz)
!         end do
!         close(13)
!         print*,'density anomaly at core depth:', z_time
!         stop 'non monotonous density'
!       end if

!       Track firn sinking for gas age calculations
!       -------------------------------------------
!       2014 WARNING: assumes that COD < 200m (saves a lot of CPU)
        do iit = it, 1, -1
          if(sink(iit) .gt. 200.d0) exit
          do iz = 2, nz
            if(sink(iit) .ge. depth(iz-1) .and.
     -         sink(iit) .lt. depth(iz)) then
              sink(iit) = sink(iit) + surf_accu/rho(iz)*dt
              exit
            end if
          end do
        end do

!     Save density and temperature profiles at selected dates
!     -------------------------------------------------------
        if(abs(time+18000) .lt. dt*0.5d0) then
          open(11, file='dens_tempice_18000.txt')
          do iz = 1, nz
            write(11,'(f7.2, x, f8.4, x, f8.3)')
     -            depth(iz), rho(iz), temp_ice(iz)-273.15d0
          end do
          close(11)
        end if

!       Calculate gas age related parameters
!       ------------------------------------
        CALL calc_gas_age(nz, nt, it, iopt_conv, iz_conv, depth,
     -                    temp_ice, rho, rho_ice, drel_co, crit_lid,
     -                    surf_age, sink, depth_lid, dage_lid,
     -                    temp_lid, temp_surf, temp_mean,
     -                    depth_conv, dage_conv, temp_conv,
     -                    depth_cod, dage_cod, temp_cod, lidie,
     -                    surf_accu)
        if(iopt_conv .eq. 1) then
          iz_conv = 1
          do iz = 2, nz
            if(rho(iz)/rho_ice(iz) .le. drel_d0+eps) then
              iz_conv = iz
            else
              exit
            end if
          end do
          depth_conv(it) = depth(iz_conv)
        else if(iopt_conv .eq. 2) then
          depth_conv(it) = 2.d0
        else if(iopt_conv .eq. 0) then
          depth_conv(it) = z_conv  ! Use input value 2014
        end if

! Calculate air content related parameters
! ----------------------------------------
!       print*,'coucou1'
        itest_inso = 0
        do iit = nt_start, 2, -1
          if(time-dage_cod(it) .le. age_inp(iit-1) .and.
     -       time-dage_cod(it) .gt. age_inp(iit)) then
            it_inso = iit
            itest_inso = 1
!           print*,'it_inso', it, it_inso
            exit
          end if
        end do
        if(itest_inso .eq. 0) stop 'itest_inso'
!       print*,'it_ins2', it, it_inso
        surf_inso = interpol(time-dage_cod(it), 
     -                       age_inp(it_inso), age_inp(it_inso-1),
     -                       inso_inp(it_inso), inso_inp(it_inso-1))
!       print*,'coucou2'
!       print*, -time, -time+dage_cod(it), surf_inso  ! Test

      accu_firn = 0.
      do iz = 1, iz_co-1
        accu_firn = accu_firn + rho(iz)*(depth(iz+1)-depth(iz))
      end do
      accu_firn = accu_firn/max(dage_cod(it), 10.d0)
!     print*, time, accu_firn, surf_accu

      nz_mul = 10
      nz2 = nz_mul*(nz-1) + 1
      call calc_cbair(nz, nz2, nz_mul, iz_co, grav, gas_cst, mair,
     -                surf_accu, drel_co, press_atm, depth, temp_ice,
     -                rho_ice, rho, air_cont(it), porvol_co(it),
     -                surf_inso, aa_inso, bb_inso, cc_inso,
     -                iopt_tac, accu_firn)
!       print*,'coucou3'

! End time loop
! -------------
      end do
      close(12)

! Calculate diagnostics from input file
! -------------------------------------
! Density from chronology (no thinning assumption)
! Vertical speed (effective sinking speed)
      allocate(rho_inp(nt_chrono))
      allocate(w_inp(nt_chrono))
      open(11, file='input_diag.txt')
      do it = 1, nt_chrono-1
        rho_inp(it) = -1.d0*accu_inp(it)*(age_inp(it+1)-age_inp(it))
     -              / (depth_inp(it+1)-depth_inp(it))
        w_inp(it) = -1.d0*(depth_inp(it+1)-depth_inp(it))
     -            / (age_inp(it+1)-age_inp(it))
        write(11,'(5(g12.5,x))') depth_inp(it), rho_inp(it), w_inp(it)
      end do
      close(11)

! Write results at final time
! ---------------------------
      open(11, file='heat_param.txt')
      do iz = 1, nz
        write(11,'(5(g12.5,x))') depth(iz), w_mid(iz), conduc(iz),
     -                           heat_cap(iz)
      end do
      close(11)

      open(11, file='temp_ice.txt')
      do iz = 1, nz
        write(11,'(5(g12.5,x))') depth(iz), temp_ice(iz)-273.15d0
      end do
      close(11)

      open(11, file='dens_final.txt')
      do iz = 1, nz
        if(iz .eq. 1) then
          write(11,'(f7.2, 2(x, f9.5))') depth(iz), rho(iz),
     -         (rho(iz+1)-rho(iz))/(depth(iz+1)- depth(iz))
        else
          write(11,'(f7.2, 2(x, f9.5))') depth(iz), rho(iz),
     -         (rho(iz)-rho(iz-1))/(depth(iz)- depth(iz-1))
        end if
      end do
      close(11)
   
! Write results for multi-site plotting - Steady test
! -------------------------------------
      open(11, file='multi_site.txt')
      write(11,'(9(g12.5,x))') temp_ice(iz_co)-273.15d0, 
     -                         1.d3/temp_ice(iz_co),
     -                         surf_accu*1.d2,
     -                         drel_d0, gamma, log(1.d0/gamma),
     -                         rho_surf/rho_ice(iz_co),
     -                         porvol_co(nt-1), temp_ice(iz_co)
      close(11)

! Write results of log - steady test
! ----------------------------------

      open(11, file='log.txt')
      do iz= 1, nz
      write(11,'(9(g12.5,x))') depth(iz),
     -                         log(rho(iz)/(rho_ice(iz)-rho(iz)))
      end do
      close(11)

! Specific prints for comparison with Table 1 in Barnola et al., 1991
! -------------------------------------------------------------------
!     do iz = 1, nz
!       if(rho(iz) .ge. 0.80d0) then
!         print*,'JMB91, rho_crit, z_crit',rho(iz), depth(iz)
!         exit
!       end if
!     end do

!     do iz = 1, nz
!       if(rho(iz) .ge. 0.83d0) then
!         print*,'JMB91, rho_crit, z_crit',rho(iz), depth(iz)
!         exit
!       end if
!     end do

! Calculate equilibrium fractionations for del-15N(N2) and del-40Ar
! -----------------------------------------------------------------
! WARNING: results on ice age scale, gas age scale conversion in gas_write
      allocate(d15n_g(nt))
      allocate(d40ar_g(nt))
      allocate(d15n_th(nt))
      allocate(d40ar_th(nt))
      CALL isot_inert(nt, grav, gas_cst, depth_conv, depth_lid,
     -                temp_surf, temp_lid, temp_mean,
     -                d15n_g, d40ar_g, d15n_th, d40ar_th)

! Place gas related results on output depth grid and gas age scale, write
! -----------------------------------------------------------------------
      CALL gas_write(nt, nz_out, depth_out, surf_depth, surf_age,
     -               depth_cod, dage_cod, temp_cod, depth_lid,
     -               dage_lid, temp_lid, depth_conv, dage_conv,
     -               temp_conv, d15n_g, d40ar_g, d15n_th, d40ar_th,
     -               lidie, air_cont, porvol_co)

! End program
! -----------
      end

! ----------------------------------------------------------------------
! Calculate density-related physical parameters
! ----------------------------------------------------------------------
      subroutine dens_phys_param(nz, temp_ice, rho_ice, q_firn,
     -                           a_firn, q_ice, a_ice, iz_co, drel_d0,
     -                           drel_co, temp_firn, surf_dust,
     -                           q_firn0, a_firn0, q_firn30, a_firn30,
     -                           q_firn60, a_firn60, accu_firn,
     -                           surf_inso, aa_inso, bb_inso, cc_inso,
     -                           iopt_tac, iopt_tac2, iopt_dens)

! Declarations
! ------------
      implicit none
      integer:: nz, iz_co, iopt_tac, iopt_tac2, iopt_dens, iz
      double precision:: f1, beta, dust_crit, surf_dust, surf_inso
      double precision:: aa_inso, bb_inso, cc_inso, porvol_co
      double precision:: q_firn, a_firn, q_ice, a_ice, drel_d0,
     -                   drel_co, temp_firn, accu_firn
      double precision:: q_firn0, a_firn0, q_firn30, a_firn30,
     -                   q_firn60, a_firn60
      double precision:: temp_ice(nz), rho_ice(nz)

! Pure ice density (cm3/g) - Schwander et al., 1997  ! 2014
! -------------------------------------------------
      do iz = 1, nz
        rho_ice(iz) = 916.5d0 - 0.14438d0*(temp_ice(iz)-273.d0)
     -              - 0.00015175d0*(temp_ice(iz)-273.d0)**2
        rho_ice(iz) = rho_ice(iz)*1.d-3
      end do

! Define critical density
! -----------------------
! WARNING: erases input value
! Arnaud et al., 2000 - 2003 model
!     drel_d0 = .00226d0*temp_ice(1) + 0.03d0
!     drel_d0 = min(drel_d0, 0.59d0)
! 2014 1Q constant D0
      drel_d0 = 0.56d0  ! Steady test - comment this line
! 2016 3Q constant D0
!     drel_d0 = 0.57d0  ! Steady test - comment this line

! Close-off density (air content based) - Martinerie et al., 1994
! -------------------------------------
!     drel_co = rho_ice(1)
!    -        / (1.d0+rho_ice(1)*(6.95d-4*temp_ice(1)-0.043d0))
!     drel_co = drel_co/rho_ice(1)      ! 2003 - rho_ice(1), temp_ice(1)
      if (iopt_tac2 .ne. 1 
     -    .or. iopt_tac .eq. 1 .or. iopt_tac .eq. 4) then
        drel_co = rho_ice(iz_co)
     -          /(1.d0+rho_ice(iz_co)*(6.95d-4*temp_ice(iz_co)-0.043d0))
      else if (iopt_tac .eq. 2 .or. iopt_tac .eq. 3) then
        drel_co = (6.54d-3*log(1.d0/accu_firn)+0.816d0)
      end if
      drel_co = drel_co/rho_ice(iz_co)  ! 2014 - rho_ice(iz_co), temp_ice(iz_co)

      if (iopt_tac2 .eq. 1 .and. surf_inso .gt. 0.) then
        porvol_co = (1.d0/drel_co - 1.d0)/rho_ice(iz_co)
        porvol_co = porvol_co*(1.d0-aa_inso*(surf_inso-bb_inso))
     -                      /(1.d0-aa_inso*(cc_inso-bb_inso))
        drel_co = 1.d0/(porvol_co*rho_ice(iz_co) + 1.d0)
      end if

! Mean firn temperature
! ---------------------
      temp_firn = temp_ice(1)
      do iz = 2, iz_co
        temp_firn = temp_firn + temp_ice(iz)
      end do
      temp_firn = temp_firn/real(iz_co)

! Activation energy for firn and ice (Pimienta, PhD, 1987, also used in Arzt)
! ----------------------------------
      q_firn = 6.0d+4
      a_firn = 1.d0  ! pre-exponential factor adjustment
      q_ice = 6.0d+4
      a_ice = 1.d0   ! pre-exponential factor adjustment
!     q_firn = 5.90d+4          ! Camille 2014
!     a_firn = 0.621817284199589 ! Camille 2014
!     q_ice = 6.10d+4           ! Camille 2014
!     a_ice = 1.60818945598660 ! Camille 2014
! One energy for each temperature 0°C, -30 °C and -60°C
!     q_firn0 = 11.0d+4       ! Camille 2015
!     q_firn0 = 13.0d+4       ! Camille 2015 + Pat test
!     a_firn0 = 3.64d+9       ! Camille 2015
!     q_firn30 = 75.0d+3      ! Camille 2015
!     a_firn30 = 1668.58d0    ! Camille 2015
!     q_firn60 = 1500.0d0     ! Camille 2015
!     a_firn60 = 4.61d-15     ! Camille 2015

      q_firn0 = 11.0d+4       ! Camille august 2016
      a_firn0 = 1.05d+9       ! Camille august 2016
      q_firn30 = 75.0d+3      ! Camille august 2016
      a_firn30 = 1400.d0      ! Camille august 2016
      q_firn60 = 15.0d+2      ! Camille august 2016
      a_firn60 = 6.00d-15     ! Camille august 2016

! Dust effect (Freitag et al., 2013)  ! Test Camille 2015
! ----------------------------------
! f1, beta and dust_crit: parameters for the calculation of dust-dependent
! activation energies
      if(iopt_dens .ne. 2) then
        f1 = 1.025d0      ! Herron and Langway
!       f1 = 1.000d0      ! Herron and Langway
        beta = 0.01d0     ! Herron and Langway
!       f1 = 1.015d0      ! Pimienta-Barnola - Camille Test 2016
!       beta = 0.0105d0   ! Pimienta-Barnola - Camille Test 2016

      else if(iopt_dens .eq. 2) then
        f1 = 1.015d0      ! Pimienta-Barnola
        beta = 0.0105d0   ! Pimienta-Barnola
      end if
      dust_crit = 0.5d0
!     print*,'surf_dust', surf_dust
!     f1 = 1.d0

      if(surf_dust .gt. dust_crit) then
        q_firn = f1*((1.d0-beta*log(surf_dust/dust_crit))*q_firn)
        q_firn0 = f1*((1.d0-beta*log(surf_dust/dust_crit))*q_firn0)
        q_firn30 = f1*((1.d0-beta*log(surf_dust/dust_crit))*q_firn30)
        q_firn60 = f1*((1.d0-beta*log(surf_dust/dust_crit))*q_firn60)

      else if(surf_dust .ge. 0.d0) then
        q_firn = f1*q_firn
        q_firn0 = f1*q_firn0
        q_firn30 = f1*q_firn30
        q_firn60 = f1*q_firn60

      else if(surf_dust.lt.0.d0) then
        q_firn = q_firn
        q_firn0 = q_firn0
        q_firn30 = q_firn30
        q_firn60 = q_firn60

      end if

! Calculation for q_ice
! ---------------------

      if(surf_dust .gt. dust_crit) then
        q_ice = f1*((1.d0-beta*log(surf_dust/dust_crit))*q_ice)

      else if(surf_dust .ge. 0.d0) then
        q_ice = f1*q_ice

      else if(surf_dust.lt.0.d0) then
        q_ice = q_ice
 
      end if

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Driver for mechanical densification (numerical tests version)
! ----------------------------------------------------------------------
      subroutine dens_deriv(iopt_num, itest_gamma, nz, dt, grav, mair,
     -                      gas_cst, pi, depth, temp_ice, rho_ice,
     -                      surf_accu, rho_surf, z_dens_surf, q_firn,
     -                      a_firn, q_ice, a_ice, drel_d0, drel_co,
     -                      press_atm, dz_snow, eps, z_dens_end,
     -                      rho, ddrel, z_d0, z_d0_eps, z_drel_cyl,
     -                      z_drel_spher, gamma, temp_firn, iz_co,
     -                      q_firn0, a_firn0, q_firn30, a_firn30,
     -                      q_firn60, a_firn60)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, itest_gamma, nz, itest_spher, iz_co
      double precision:: dt, grav, mair, gas_cst, pi
      double precision:: surf_accu, rho_surf, z_dens_surf 
      double precision:: q_firn, a_firn, q_ice, a_ice
      double precision:: q_firn0, a_firn0, q_firn30, a_firn30
      double precision:: q_firn60, a_firn60
      double precision:: drel_d0, drel_co, press_atm, dz_snow
      double precision:: z_dens_end, eps, temp_firn
      double precision:: depth(nz), temp_ice(nz), rho_ice(nz)

      integer:: iz
      double precision:: press, press_eff
      double precision:: gamma, press_2m, press_3m
      double precision:: z_d0, z_d0_eps, z_drel_cyl, z_drel_spher
      double precision:: ddrel_cyl, ddrel_spher, press_co
      double precision:: rho(nz), ddrel(nz)
      double precision:: drel(nz)

      double precision:: alley, arzt, cyl, spher

! Initializations
! ---------------
      press = 0.d0
      press_2m = 0.d0
      press_3m = 0.d0
      z_d0 = 0.d0
      z_d0_eps = 0.d0
      z_drel_cyl = 0.d0
      z_drel_spher = 0.d0
      iz_co = 1
      itest_spher = 0
      drel(:) = rho(:)/rho_ice(:)

! Main depth loop
! ---------------
      do iz = 2, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .le. z_dens_surf) then
          press = rho_surf*1.d3*grav*depth(iz)*1.d-5
          ddrel(iz) = 0.d0

!       Alley densification (snow)
!       --------------------------
        else if(drel(iz-1) .lt. drel_d0+eps .or.
     -          drel(iz) .le. drel_d0) then
          if(drel(iz) .le. drel_d0) z_d0 = depth(iz)
          z_d0_eps = depth(iz)

!         Gamma parameter ("viscosity") for snow densification (Alley)
!         Note: viscosity calculation requires constant dz above drel_d0+eps
          if(itest_gamma .eq. 0) then
            CALL viscosity(nz, iz, grav, dt, depth, drel(iz),
     -                     rho_ice, surf_accu, press, drel_d0,
     -                     temp_ice, gas_cst, q_firn, a_firn, pi,
     -                     eps, iopt_num, gamma, q_firn0, a_firn0,
     -                     q_firn30, a_firn30, q_firn60, a_firn60)
            itest_gamma = 1
          end if

          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel(iz) = alley(drel(iz), gamma, press,  gas_cst,
     -                      temp_ice(iz))
          press_eff = press

          if(depth(iz-1) .lt. 2.d0 .and. depth(iz) .ge. 2.d0)
     -      press_2m = press
          if(depth(iz-1) .lt. 3.d0 .and. depth(iz) .ge. 3.d0)
     -      press_3m = press

!       Arzt densification (firn)
!       -------------------------
        else if(drel(iz-1) .lt. drel_co) then
          z_drel_cyl = depth(iz)
          z_drel_spher = depth(iz)
          iz_co = iz-1  ! Close-off depth
          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel(iz) = arzt(drel(iz), drel_d0, temp_ice(iz), press,
     -                     gas_cst, q_firn, a_firn, pi, press_eff,
     -                     q_firn0, a_firn0, q_firn30, a_firn30,
     -                     q_firn60, a_firn60)

!       Pimienta densification (ice)
!       ----------------------------
        else if(depth(iz-1) .lt. z_dens_end) then
          press_co = press_atm*exp(mair*grav*depth(iz_co)  ! 2014 - surf press
     -                             /(gas_cst*temp_firn))   ! 2014   in input
          press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                   *(depth(iz)-depth(iz-1))*1.d-5
          ddrel_cyl = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                    press_co, press_eff, gas_cst, q_ice, a_ice)
          ddrel_spher = spher(drel(iz), drel_co, temp_ice(iz), press,
     -                        press_co, press_eff, gas_cst,
     -                        q_ice, a_ice)
          ddrel(iz) = max(ddrel_cyl, ddrel_spher)
          if(ddrel_cyl .ge. ddrel_spher .and.
     -      itest_spher .eq. 0) then
            z_drel_spher = depth(iz)
          else
            itest_spher = 1
          end if

        else
          ddrel(iz) = 0.d0

! End main depth loop
! -------------------
        end if

      end do
!     print*, 'press 2m 3m', press_2m, press_3m

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Driver for mechanical densification (steady state version)
! ----------------------------------------------------------------------
      subroutine dens_drive_steady(iopt_num, itest_gamma, nz, dt, grav,
     -                      mair, gas_cst, pi, depth, temp_ice, rho_ice,
     -                      surf_accu, rho_surf, z_dens_surf, q_firn,
     -                      a_firn, q_ice, a_ice, drel_d0, drel_co,
     -                      press_atm, dz_snow, eps, z_dens_end,
     -                      rho, ddrel, temp_firn, iz_co, q_firn0,
     -                      a_firn0, q_firn30, a_firn30, q_firn60,
     -                      a_firn60)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, itest_gamma, nz
      double precision:: dt, grav, mair, gas_cst, pi
      double precision:: surf_accu, rho_surf, z_dens_surf
      double precision:: q_firn, a_firn, q_ice, a_ice, q_firn0, a_firn0
      double precision:: q_firn30, a_firn30, q_firn60, a_firn60
      double precision:: drel_d0, drel_co, press_atm, dz_snow
      double precision:: z_dens_end, eps, temp_firn
      double precision:: depth(nz), temp_ice(nz), rho_ice(nz), rho(nz)

      integer:: iz, iz_co, iend
      double precision:: press, press_eff
      double precision:: gamma, press_2m, press_3m
      double precision:: depth_tmp, ddrel_cyl, ddrel_spher, press_co
      double precision:: drel(nz), ddrel(nz)

      double precision:: alley, arzt, cyl, spher

! Initializations
! ---------------
      press = 0.d0
      drel(:) = rho(:)/rho_ice(1)
      press_2m = 0.d0
      press_3m = 0.d0
      iz_co = 1

! Main depth loop
! ---------------
      do iz = 2, nz

!       Above calculated density range
!       ------------------------------
        if(depth(iz) .le. z_dens_surf) then
          rho(iz) = rho_surf
          drel(iz) = rho_surf/rho_ice(iz)
          press = rho_surf*1.d3*grav*depth(iz)*1.d-5

!       Alley densification (snow)
!       --------------------------
        else if(rho(iz-1)/rho_ice(iz-1) .lt. drel_d0+eps) then

!         Gamma parameter ("viscosity") for snow densification (Alley)
!         Note: viscosity calculation requires constant dz above drel_d0+eps
          if(itest_gamma .eq. 0) then
            CALL viscosity(nz, iz, grav, dt, depth, drel(iz),
     -                     rho_ice, surf_accu, press, drel_d0,
     -                     temp_ice, gas_cst, q_firn, a_firn, pi,
     -                     eps, iopt_num, gamma, q_firn0, a_firn0,
     -                     q_firn30, a_firn30, q_firn60, a_firn60)
            itest_gamma = 1
          end if

          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = alley(drel(iz), gamma, press, gas_cst,
     -                          temp_ice(iz))
              CALL lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = alley(drel(iz), gamma, press, gas_cst,
     -                        temp_ice(iz))
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if
          press_eff = press

          if(depth(iz-1) .lt. 2.d0 .and. depth(iz) .ge. 2.d0)
     -      press_2m = press
          if(depth(iz-1) .lt. 3.d0 .and. depth(iz) .ge. 3.d0)
     -      press_3m = press
          rho(iz) = drel(iz)*rho_ice(iz)

!       Arzt densification (firn)
!       -------------------------
        else if(rho(iz-1)/rho_ice(iz-1) .le. drel_co) then
          iz_co = iz-1  ! Close-off depth
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel(iz) = arzt(drel(iz), drel_d0, temp_ice(iz), press,
     -                         gas_cst, q_firn, a_firn, pi, press_eff,
     -                         q_firn0, a_firn0, q_firn30, a_firn30,
     -                         q_firn60, a_firn60)
              CALL lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel(iz) = arzt(drel(iz), drel_d0, temp_ice(iz), press,
     -                       gas_cst, q_firn, a_firn, pi, press_eff,
     -                       q_firn0, a_firn0, q_firn30, a_firn30,
     -                       q_firn60, a_firn60)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if
          rho(iz) = drel(iz)*rho_ice(iz)

!       Pimienta densification (ice)
!       ----------------------------
        else if(depth(iz-1) .lt. z_dens_end) then
          press_co = press_atm*exp(mair*grav*depth(iz_co)  ! 2014 - surf press
     -                             /(gas_cst*temp_firn))   ! 2014   in input
          if(iopt_num .eq. 0) then  ! Lagrangian
            depth_tmp = depth(iz-1)
            do
              ddrel_cyl = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                        press_co, press_eff, gas_cst,
     -                        q_ice, a_ice)
              ddrel_spher = spher(drel(iz), drel_co, temp_ice(iz),
     -                            press, press_co, press_eff, gas_cst, 
     -                            q_ice, a_ice)
              ddrel(iz) = max(ddrel_cyl, ddrel_spher)
              CALL lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                           drel(iz), ddrel(iz), depth_tmp,
     -                           surf_accu, press, grav, iend)
              if(iend .eq. 1) exit
            end do
          else  ! Eulerian
            ddrel_cyl = cyl(drel(iz), drel_co, temp_ice(iz), press,
     -                      press_co, press_eff, gas_cst, q_ice, a_ice)
            ddrel_spher = spher(drel(iz), drel_co, temp_ice(iz),
     -                          press, press_co, press_eff, gas_cst,
     -                          q_ice, a_ice)
            ddrel(iz) = max(ddrel_cyl, ddrel_spher)
            drel(iz) = drel(iz)*(1.d0 + ddrel(iz)
     -                 *(depth(iz)-depth(iz-1))/surf_accu*rho_ice(iz))
            press = press + drel(iz)*rho_ice(iz)*1.d3*grav
     -                     *(depth(iz)-depth(iz-1))*1.d-5
          end if
          rho(iz) = drel(iz)*rho_ice(iz)

        else
          rho(iz) = rho_ice(iz)
          drel(iz) = 1.d0

! End main depth loop
! -------------------
        end if
        if(depth(iz) .lt. z_dens_end) drel(iz+1) = drel(iz)

      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! subroutine dens_solve: Solve densification equation in Eulerian framework.
! ----------------------------------------------------------------------
! Solve densification equation in Eulerian framework. This calculation is
! briefly described in Section A.4 and equation (A15) of Goujon et al., 2003
! Above described expressions of dD/dT in snow/firn/ice are used (see
! functions alley, arzt, cyl and spher).
!
! Description below contributed with the help of E Witrant:
! Equation (A15) can be discretized (implicit time discretization) as:
! dD/dt = 1/roi*( ro(t+1,z)-ro(t,z))/dt + w(t+1,z)*(ro(t+1,z)-ro(t+1,z-1))/dz )
! multiplying this equation by dt*roi gives:
! dD/dt*dt*roi = ro(t+1,z)-ro(t,z) + dt/dz*(w(t+1,z)*(ro(t+1,z)-ro(t+1,z-1))
! or:
! ro(t,z) + dD/dt*dt*roi+ro(t+1,z) = dt/dz*(w(t+1,z)*(ro(t+1,z)-ro(t+1,z-1))
! Right hand term in matrix form (A):
! the diagonal terms in factor of ro(t+1,z) are diag = 1 + dt/dz*w(t+1,z)
! the sub diagonal terms in factor of ro(t+1,z-1) are ssdiag = - dt/dz*w(t+1,z)
! the equation writes ro(t)+dD/dt*dt*roi = A*ro(t+1)
! ro_i(t) = ro(t)+dD/dt*dt*roi is calculated first
! then ro_i(t) = A*ro(t+1) is solved as ro(t+1) = Inv(A)*ro_i(t)
! ----------------------------------------------------------------------
      subroutine dens_solve(nz, iz_dens_end, rho, w_mid, dt, depth,
     -                      dz_snow, rho_new)

! Declarations
! ------------
      implicit none
      integer:: nz, iz_dens_end, iz, ilim
      double precision:: dt, dz_snow
      double precision:: rho(nz), w_mid(nz), depth(nz), rho_new(nz)

      double precision:: diag(nz), ssdiag(nz), surdiag(nz)

! Upper boundary condition
! ------------------------
! (constant density: surface value from surface to ilim)
      ilim = 1                        ! 2014 To be checked with Emmanuel
!     ilim = anint(2.d0/dz_snow) + 1  ! 2003
      do iz = 1, ilim
        diag(iz) = 1.d0
        ssdiag(iz) = 0.d0
        surdiag(iz) = 0.d0
      end do

! Lower boundary condition  (use pure ice density)
! ------------------------
      do iz = iz_dens_end, nz
        diag(iz) = 1.d0
        ssdiag(iz) = 0.d0
        surdiag(iz) = 0.d0
      end do

! Fill a tridiagonal matrix for inversion
! ---------------------------------------
! (the system is bidiagonal: surdiag=0)
      do iz = ilim+1, iz_dens_end-1
        diag(iz) = 1.d0 + dt/(depth(iz)-depth(iz-1))*w_mid(iz)
        ssdiag(iz) = -1.d0*w_mid(iz)*dt/(depth(iz)-depth(iz-1))
        surdiag(iz) = 0.d0
      end do

! Tridiagonal matrix inversion
! ----------------------------
      CALL tridiag(ssdiag, diag, surdiag, rho, rho_new, nz)

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! subroutine viscosity: Calculate gamma term used in Alley densification
! ----------------------------------------------------------------------
! Based on Alley, J. Phys., 1987
! LGGE model implementation: Arnaud, Physics of ice core records, 2000
! The calculation below is commented in Section A1 in Goujon et al., JGR, 2003
!
! viscosity: depends on the viscosity of grains boundary and geometrical
! parameters. It is set such that the densification rate is continuous at
! the transition between the first (Alley) and second (Arzt) stages of
! densification (at density D0)
!
! Principle: initialize with an overestimated value of viscosity
! (=> dD/dt Alley overestimated), then reduce viscosity until
! dD/dt Alley < dD/dt Arzt
!
! Uses function alley, function arzt
! ----------------------------------------------------------------------
      subroutine viscosity(nz, iz, grav, dt, depth, drel,
     -                     rho_ice, surf_accu, press, drel_d0,
     -                     temp_ice, gas_cst, q_firn, a_firn, pi,
     -                     eps, iopt_num, gamma, q_firn0, a_firn0,
     -                     q_firn30, a_firn30, q_firn60, a_firn60)

! Declarations
! ------------
      implicit none
      integer:: iopt_num, nz, iz, iiz
      double precision:: grav, dt, drel, surf_accu, press, drel_d0,
     -                   gas_cst, q_firn, a_firn, pi, eps,
     -                   gamma, q_firn0, a_firn0, q_firn30, a_firn30,
     -                   q_firn60, a_firn60
      double precision:: depth(nz), rho_ice(nz), temp_ice(nz)

      double precision:: drel_old, press_eff, ddrel_min, depth_new,
     -                   depth_old, ddrel, press_old
      double precision:: depth_sav, drel_sav, press_sav

      double precision:: interpol, alley, arzt

! Save input variables
! --------------------
      depth_sav = depth(iz)
      drel_sav = drel
      press_sav = press

! Initialize
! ----------
! Goujon et al., 2003 value
!     gamma = 0.5d0
!     gamma = 50.d0  ! Avoids some failure at high accum sites
! 2014 - Higher value needed with modified Alley equation (gamma')
      gamma = 1.0d11  ! 2014 use gamma'

      iiz = iz
      depth_new = depth(iz)

! Loop over decreasing gamma values
! ---------------------------------
      ddrel = 1.d-4
      ddrel_min = ddrel*9.99d-1
      do while (ddrel .ge. ddrel_min)
!       gamma = gamma/1.1d0   ! 2003
        gamma = gamma/1.01d0  ! 2014

! Restore input variables
! -----------------------
        depth_new = depth_sav
        drel = drel_sav
        press = press_sav

! Explicit loop
! -------------
        do while (drel .lt. (drel_d0+eps))
          drel_old = drel
          depth_old = depth_new
          press_old = press
          ddrel = alley(drel, gamma, press, gas_cst, temp_ice(iiz))
          drel = drel + ddrel*dt
          depth_new = depth_new + dt*surf_accu/(drel-ddrel*dt/2.d0)
     -                           /rho_ice(iiz)
          press = press + drel*rho_ice(iiz)*1.d3*grav
     -                   *(depth_new-depth_old)*1.d-5
          if(depth_new .gt. depth(iiz+1)) iiz = iiz+1
          if(drel .eq. drel_old) then
            print*,'Error: viscosity calculation impossible'
            print*,'drel = drel_old', drel
            stop
          end if
        end do
        if(iopt_num .eq. 0) then
          press = interpol(drel_d0+eps, drel_old, drel,
     -                     press_old, press)
        end if

        ddrel_min = arzt(drel_d0+eps, drel_d0, temp_ice(iiz), press,
     -                   gas_cst, q_firn, a_firn, pi, press_eff,
     -                   q_firn0, a_firn0, q_firn30, a_firn30,
     -                   q_firn60, a_firn60)

      end do

! Restore input variables
! -----------------------
      drel = drel_sav
      press = press_sav

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function alley: isothermal snow densification by boundary sliding
! ----------------------------------------------------------------------
! Based on Alley, J. Phys., 1987
! LGGE model implementation: Arnaud, Physics of ice core records, 2000
! The formula below is equation (A1) in Goujon et al., JGR, 2003
!
! alley: dD/dt (D: relative density rho/rho_ice)
! viscosity: see function viscosity
! P: overburden pressure due to accumulation
!
! Used between 2m depth and D=D0+eps (D0=.00226*T_act+.647 e.g. ~0.55)
! ----------------------------------------------------------------------
      double precision function alley(drel, viscosity, press, gas_cst,
     -                                temp)

      implicit none
      double precision:: drel, viscosity, press, gas_cst, temp
      double precision:: coef1, coef2, coef3, coef4

! Original calculation in Goujon et al., 2003
! viscosity calculation fails at many sites
!     alley = viscosity*press*(1.d0-5.d0*drel/3.d0)/(drel*drel)
!!    alley = viscosity*max(1.d-4,press)*(1.d0-5.d0*drel/3.d0)
!!   -      / (drel*drel)*exp(-4.76d4/(gas_cst*temp))
! 2014 - Laurent Arnaud - better fit of data on Figure 1 of Alley, 1987
! Modified calculation: use a minimum pressure value (~pressure at 2-3m depth)
! solves problems of impossible viscosity calculation
!     coef1 = 1.d0 ; coef2 = 1.d0/6.d0 ; coef3 = 1.d1 ; coef4 = -0.5d0
!     alley = viscosity*(coef1/(coef3*drel+coef4)-coef2)
!    -      * max(1.d-4,press)/drel
! 2014 - minimum pressure to increase near surface densification rate
!     coef1 = 1.d0 ; coef2 = 1.d0/6.d0 ; coef3 = 1.d1 ; coef4 = -0.5d0
!     alley = viscosity*(coef1/(coef3*drel+coef4)-coef2)
!    -      * max(1.d-1,press)/drel*exp(-4.76d4/(gas_cst*temp))
!!   -      * max(1.d-1,press)/drel  ! Steady test Activ. En. calculation
! 2016 corrected
      coef1 = 1.d0 ; coef2 = 1.d0/6.d0 ; coef3 = 1.d1 ; coef4 = -0.5d0
      alley = viscosity*(coef1 - coef2*(coef3*drel+coef4))
     -      * max(1.d-1,press)/(drel*drel)*exp(-49.5d3/(gas_cst*temp))
!    -      * max(1.d-1,press)/(drel*drel) ! Steady test Activ. En. calculation

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function arzt: firn densification by elastic and plastic deformation
!                power law creep mechanism with exponent n=3
! ----------------------------------------------------------------------
! Based on Arzt, Acta Metall., 1982 and  Arzt et al., Metall. Trans. A, 1983
! LGGE model implementation: Arnaud, Ann Glaciol., 1998
! The calculation below is equations (A3-A5) in Goujon et al., JGR, 2003
!
! This function uses functions coord and area
! Peff: effective pressure applied on an average contact area
! A factor: 7.89e3*exp(-Q/RT) (MPa-3 s-1) with Q=60 kJ mol-1 (activation energy)
! area: average contact area on which Peff is applied (see function area)
! coord: coordination number at the relative density D (see function coord)
!
! Used between D=D0+eps (D0=.00226*T_act+.647 e.g. ~0.55)
!          and D=Dc (air content defined close-off density)
! ----------------------------------------------------------------------
      double precision function arzt(drel, drel_d0, temp, press,
     -                               gas_cst, q_firn, a_firn, pi,
     -                               press_eff, q_firn0, a_firn0,
     -                               q_firn30, a_firn30, q_firn60,
     -                               a_firn60)

      implicit none
      double precision:: drel, drel_d0, temp, press, press_eff
      double precision:: gas_cst, q_firn, a_firn, pi, a0, a, var
      double precision:: q_firn0, a_firn0, q_firn30, a_firn30
      double precision:: q_firn60, a_firn60
      double precision:: coord, area

! Conversion from MPa-3 s-1 to bar-3 yr-1, Pimienta)
      a0=7.89d3*(1.d-3)*(365.25d0*24.d0*3600.d0)
! Pat slightly different value used in Arnaud (no impact on results)
!!    a0=3.03d22*.833d-14
!     a = a_firn*a0*exp(-q_firn/(gas_cst*temp))            ! temp in Kelvin

! Pat 2016 test Zwally and Li (2002) modified to get Qeq ~ 40 - 65 kJ/mol
! Qeq variations are too strong for a reasonable simulation of all modern sites
!     a = a0*5.d-8*8.36d0*(temp**(-2.061d0))
!    -            *exp(-(883.8*(temp**(-0.885d0))))

!     a = a_firn*a0*exp(-q_firn/(gas_cst*max(temp,273.15d0-55.d0)))  ! PM test
!     a = 1.d-13*a0                                                  ! PM test
!     a = 0.8d0*a_firn*a0*(exp(-q_firn/(gas_cst*temp))               ! PM test
!    -                     +5.0d-13*exp(-1.d4/(gas_cst*temp)))       ! PM test
!     a = a_firn*a0*(2.0d+4*exp(-8.d4/(gas_cst*temp))                ! PM test
!    -                     +6.0d-13*exp(-1.d4/(gas_cst*temp)))       ! PM test
!!   -                     +7.0d-14*exp(-5.d3/(gas_cst*temp)))       ! PM test
!     a = a_firn*a0*(4.0d+8*exp(-1.d5/(gas_cst*temp))                ! PM test
!    -                     +9.0d-13*exp(-1.d4/(gas_cst*temp)))       ! PM test
!     a = a_firn*a0*(5.0d+8*exp(-1.d5/(gas_cst*temp))                ! PM test
!    -                     +7.0d-15*exp(-1.d3/(gas_cst*temp)))       ! PM test
!     a = a_firn*a0*(3.5d+8*exp(-1.d5/(gas_cst*temp))                ! PM test
!    -                     +1.0d-5*exp(-4.d4/(gas_cst*temp))         ! PM test
!    -                     +3.0d-15*exp(-1.d3/(gas_cst*temp)))       ! PM test
!     a = a_firn*a0*(2.0d+8*exp(-1.d5/(gas_cst*temp))                ! PM test
!    -                     +0.5d+0*exp(-6.d4/(gas_cst*temp))         ! PM test
!    -                     +4.0d-15*exp(-1.d3/(gas_cst*temp)))       ! PM test

!!    a = a_firn*a0*(6.7d+3*exp(-8.d4/(gas_cst*temp))      ! Camille 2015
!!   -             +5.6d-13*exp(-1.d4/(gas_cst*temp)))     ! Camille 2015
      a = a0*(a_firn0*exp(-q_firn0/(gas_cst*temp))         ! Camille 2015
     -       +a_firn30*exp(-q_firn30/(gas_cst*temp))       ! Camille 2015
     -       +a_firn60*exp(-q_firn60/(gas_cst*temp)))      ! Camille 2015

      var = 5.3d0*((drel_d0*drel**2.d0)**(1.d0/3.d0))
     -     *((area(drel,drel_d0, pi)/pi)**(0.5d0))
     
      press_eff = 4.d0*pi*press/(area(drel,drel_d0, pi)
     -           *coord(drel,drel_d0)*drel)
      arzt = a*var*(press_eff/3.d0)**3.d0
!     arzt = 4.d0*a*var*(press_eff/3.d0)**3.d0  ! 2014 test

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function area: Average contact area (used in function arzt)
! ----------------------------------------------------------------------
! Based on Arzt, Acta Metall., 1982 and  Arzt et al., Metall. Trans. A, 1983
! LGGE model implementation: Arnaud, Ann Glaciol., 1998
! The calculation below is equations (A6-A9) in Goujon et al., JGR, 2003
!
! Based on random dense packing of monosized spheres (initial radius r)
! These equations suppose cylindrical pores (Pimienta, 1987)
! and a stress exponent n=3
! Densification induces size increase: rprim = (D/Dini)**1/3
!
! This fuction uses function coord
! area: average contact area per unit of r**2, with r: initial radius
! coord: coordination number at the relative density D (see function coord)
! rprim: density-dependent radius
! Z: density dependent coordination number
! Z0: coordination number at D0 (obtained by assuming that Peff tends towards
!     P and D tends towards 1)
! ----------------------------------------------------------------------
      double precision function area(drel, drel_d0, pi)

      implicit none
      double precision:: drel, drel_d0
      double precision:: pi, rprim, rsec, var1, var2, var3, var4, z, z0
      double precision:: coord

      rprim = (drel/drel_d0)**(1.d0/3.d0)
      z0 = 110.2d0*drel_d0**3.d0 - 148.594d0*drel_d0**2.d0
     -   + 87.6166d0*drel_d0-17.d0
!     z0 = 4.819d0  ! drel_d0=0.56  2014
!     z0 = 7.d0  ! 2014 test
      z = coord(drel,drel_d0)
      var1 = 4.d0*z0*(2.d0*rprim+1.d0)*(rprim-1.d0)**2.d0
      var2 = 15.5d0*(3.d0*rprim+1.d0)*(rprim-1.d0)**3.d0
      var3 = 12.d0*rprim*(4.d0*rprim-2.d0*z0*(rprim-1.d0)
     -                    -15.5d0*(rprim-1.d0)**2.d0)
      rsec = rprim+(var1+var2)/var3
      var4 = 3.d0*(rsec**2.d0-1.d0)*z0
     -     + 15.5d0*(2.d0*rsec-3.d0)*(rsec**2.d0)+15.5d0
      area = pi*var4/(3.d0*z*rprim**2.d0)

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function coord: coordination number (used in functions arzt and area)
! ----------------------------------------------------------------------
! Based on Arzt, Acta Metall., 1982 and  Arzt et al., Metall. Trans. A, 1983
! LGGE model implementation: Arnaud, Ann Glaciol., 1998
! The calculation below is equation (A7) in Goujon et al., JGR, 2003
!
! The coodination number is the number of neighbouring grains in contact
! with a grain of firn
!
! coord: coordination number at the relative density D
! rprim: density-dependent radius
! Z: density dependent coordination number
! Z0: coordination number at D0 (obtained by assuming that Peff tends towards
!     P and D tends towards 1)
! ----------------------------------------------------------------------

      double precision function coord(drel, drel_d0)

      implicit none
      double precision:: drel, drel_d0
      double precision:: z0, rprim
!     double precision:: rsec, var1, var2, var3

! z0(drel_d0) calculated with the assumption that Peff -> P when drel -> 1)
      z0 = 110.2d0*drel_d0**3.d0 - 148.594d0*drel_d0**2.d0
     -   + 87.6166d0*drel_d0-17.d0
!     z0 = 4.819d0  ! drel_d0=0.56  2014
!     z0 = 7.d0  ! 2014 test
      rprim = (drel/drel_d0)**(1.d0/3.d0)
      coord = z0 + 15.5d0*(rprim-1.d0)

! Pat - use second correction in Arzt (1982) - results unchanged 2014
!     var1 = 4.d0*z0*(2.d0*rprim+1.d0)*(rprim-1.d0)**2.d0
!     var2 = 15.5d0*(3.d0*rprim+1.d0)*(rprim-1.d0)**3.d0
!     var3 = 12.d0*rprim*(4.d0*rprim-2.d0*z0*(rprim-1.d0)
!    -                    -15.5d0*(rprim-1.d0)**2.d0)
!     rsec = rprim+(var1+var2)/var3
!     var1 = 4.d0*z0*(2.d0*rprim+1.d0)*(rprim-1.d0)**2.d0
!     var2 = 15.5d0*(3.d0*rsec+1.d0)*(rsec-1.d0)**3.d0
!     var3 = 12.d0*(4.d0*rprim**2-2.d0*z0*(rprim-1.d0)*rprim
!    -              -15.5d0*rsec*(rsec-1.d0)**2.d0)
!     rsec = rprim+(var1+var2)/var3
!     coord = z0 + 15.5d0*(rsec-1.d0)

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function cyl: ice densification for cylindrical pores (n=3)
! ----------------------------------------------------------------------
! Based on Wilkinson and Ashby, Acta Metall., 1975
! The stress exponent n equals 3 (Duval and Castelnau, J. Phys. II, 1995)
! LGGE model implementation: Arnaud, Physics of ice core records, 2000
! The calculation below is equations (A10-A12) in Goujon et al., JGR, 2003
! It applies to relative density values in the range 0.9-0.95
!
! Pb: pressure in the bubbles, calculated from their compression since close-off
! Patm: atmopheric pressure at the altitude of the site
! A0: same value as in Arzt parameterization
! ----------------------------------------------------------------------
      double precision function cyl(drel, drel_co, temp, press,
     -                              press_co, press_eff, gas_cst,
     -                              q_ice, a_ice)

      implicit none
      double precision:: drel, drel_co, temp, press, press_co
      double precision:: press_eff, gas_cst, q_ice, a_ice
      double precision:: a0, a, press_bul_rel, var1

      if(drel .lt. 1.d0) then
        press_bul_rel = (drel_co-drel)/(drel_co*(1.d0-drel))  ! (1-Pbul)/Patm
        press_eff = press + press_co*press_bul_rel
      else
        press_eff = 0.d0
      end if

! Cylindrical pores, n=3, conversion from MPa-3 s-1 to bar-3 yr-1, Pimienta)
      a0=7.89d3*(1.d-3)*(365.25d0*24.d0*3600.d0)
! Pat slightly different value used in Arnaud (no impact on results)
!     a0=3.03d22*.833d-14
! Pat test: use value calculated from Pimienta, 1987, Table 5.2
!     a0=1.6d4*(1.d-3)*(365.25d0*24.d0*3600.d0)
      a = a_ice*a0*exp(-q_ice/(gas_cst*temp))
      var1 = drel*(1.d0-drel)
     -     / ((1.d0-(1.d0-drel)**(1.d0/3.d0))**3.d0)
      cyl = 2.d0*a*var1*((2.d0*press_eff/3.d0)**3.d0)

      end

! ----------------------------------------------------------------------
! function spher: ice densification for spherical pores (n=1)
! ----------------------------------------------------------------------
! The stress exponent n equals 1 (Pimienta and Duval, 1987)
! LGGE model implementation: Arnaud, Physics of ice core records, 2000
! The calculation below is equations (A13-A14) in Goujon et al., JGR, 2003
! It applies to relative density values higher than 0.95
! ----------------------------------------------------------------------
      double precision function spher(drel, drel_co, temp, press, 
     -                                press_co, press_eff, gas_cst,
     -                                q_ice, a_ice)

      implicit none
      double precision:: drel, drel_co, temp, press, press_co
      double precision:: press_eff, gas_cst, q_ice, a_ice
      double precision:: a0, a, press_bul_rel

      if(drel .lt. 1.d0) then
        press_bul_rel = (drel_co-drel)/(drel_co*(1.d0-drel))  ! (1-Pbul)/Patm
        press_eff = press + press_co*press_bul_rel
      else
        press_eff = 0.d0
      end if

! Spherical pores, n=1, conversion from MPa-1 s-1 to bar-1 yr-1, Pimienta)
      a0 = 1.2d3*0.1d0*(365.25d0*24.d0*3600.d0)
! Pat slightly different value used in Arnaud (no impact on results)
!     a0 = 3.115d12*1.2d-3
      a = a_ice*a0*exp(-q_ice/(gas_cst*temp))
      spher = (9.d0/4.d0)*a*(1.d0-drel)*press_eff

      end

! ----------------------------------------------------------------------
! subroutine lagran_steady: Increment time step in steady-state density
!                           calculation, lagrangian framework
!                           and update working variables
! ----------------------------------------------------------------------
! calculate new realtive density value as D(t+1)=D(t)+ddrel*dt and
! update corresponding depth and overlying burden pressure
!
! Input variables:
! ---------------
! drel: Old value of relative density (density / pure ice density)
! ddrel: dD/dt from relevant mechanical expression (alley, arzt, cyl or spher)
! dt: time step
! depth: Old value for depth (m)
! accu: accumulation rate (m of water yr-1) (1 m w yr-1 = 1e3 kg m-2 yr-1)
! rho_ice: Pure ice density
! press: Old value for burden pressure of overlying snow
!        (in Bar: 1 Bar = 1e5 kg m-1 s-2)
!
! Output variables:
! ----------------
! drel: New value at (t+dt) of relative density
! depth: New value at (t+dt) for depth (m)
! press: New value at (t+dt) for burden pressure of overlying snow
! ----------------------------------------------------------------------
      subroutine lagran_steady(nz, iz, depth, rho, rho_ice, dt,
     -                         drel, ddrel, depth_tmp,
     -                         surf_accu, press, grav, iend)

! Declarations
! ------------
      implicit none
      integer:: nz, iz, iend
      double precision:: dt, drel, ddrel, depth_tmp,
     -                   surf_accu, press, grav
      double precision:: depth(nz), rho(nz), rho_ice(nz)
      double precision:: interpol

       double precision:: depth_old

! Increment relative density and depth
! ------------------------------------
      depth_old = depth_tmp
      drel = drel + ddrel*dt
      depth_tmp = depth_tmp + dt*surf_accu/
     -                       ((drel-ddrel*dt/2.d0)*rho_ice(iz))
      press = press + drel*rho_ice(iz)*1.d3*grav
     -               *(depth_tmp-depth_old)*1.d-5

! Interpolation if the next grid point is reached
! -----------------------------------------------
      iend = 0
      if(depth_tmp .ge. depth(iz)) then
        press = press - drel*rho_ice(iz)*1.d3*grav
     -                 *(depth_tmp-depth(iz-1))*1.d-5
        drel = interpol(depth(iz),
     -                  depth(iz-1), depth_tmp,
     -                  rho(iz-1)/rho_ice(iz-1), drel)
        press = press + drel*rho_ice(iz)*1.d3*grav
     -                 *(depth(iz)-depth(iz-1))*1.d-5
        iend = 1
      end if

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Calculate ice sheet vertical speed (real meters per year)
! ----------------------------------------------------------------------
! Described in Section 2.2.2 and equation (6) in Goujon et al., JGR, 2003
! Vertical velocity is calculated from the horizontal velocity and the
! ice incompressibility equation. A simple cold ice sheet model from
! Lliboutry, Z. Gletscherdk. Glazialgeol., 1979 is used to calculate the
! horizontal velocity (analytical solution). To adapt it to the firn where
! density sharply increases with depth, a relative vertical coordinate
! (zeta) is used. A shape parameter (m), with lower values at domes than
! along slope lines is used (e.g. 12 at Vostok and 10 at GISP2).
!
! Input variables
! ---------------
! rho(nz): density (cm3 g-1)
! rho_ice: pure ice density (cm3 g-1)
! accu: accumulation rate (m of water yr-1)
!
! Site dependent parameters
! -------------------------
! shape_fact: shape parameter
! base_velo: vertical velocity at the bedrock (dependent on basal melting)
!
! Output variables
! ----------------
! w_mid(nz): vertical velocity (real meters per year) at midpoints of grid
! thickness: ice sheet thickness in meters of ice equivalent
! ----------------------------------------------------------------------
      subroutine vertic_speed(nz, shape_fact, base_velo, depth,
     -                        rho, rho_ice, accu, w_mid, thickness)

! Declarations
! ------------
      implicit none
      integer:: nz, iz
      double precision:: shape_fact, base_velo, accu, thickness
      double precision:: depth(nz), rho(nz), rho_ice(nz)
      double precision:: w_mid(nz)

      double precision:: coef
      double precision:: depth_ice(nz), zeta(nz), w(nz)

! Calculate depths in meters of ice and reduced depths
! ----------------------------------------------------
      depth_ice(1) = 0.d0
      do iz = 2, nz
        depth_ice(iz) = depth_ice(iz-1) + (rho(iz-1)+rho(iz))*0.5d0
     -                                   *(depth(iz)-depth(iz-1))
     -                                   /rho_ice(iz)
      end do
      thickness = depth_ice(nz)

      do iz = 1, nz
        zeta(iz) = depth_ice(iz)/depth_ice(nz)
      end do

! Shape parameter
! ---------------
      coef = (shape_fact+2.d0)/(shape_fact+1.d0)

! Vertical velocity in meters of ice
! ----------------------------------
      w(1)=accu/rho_ice(1)
      w(nz)=base_velo
      do iz = 2, nz-1
        w(iz) = w(1) - (w(1)-w(nz))*(zeta(iz)*coef
     -                *(1.d0 - (zeta(iz)**(shape_fact+1.d0)
     -                        /(shape_fact+2.d0))))
      end do

! Convert to real meters
! ----------------------
      do iz = 1, nz
        w(iz) = w(iz)*rho_ice(iz)/rho(iz)
      end do

! Vertical velocity at mid points of depth grid
! ---------------------------------------------
! WARNING: w_mid(1) undefined
      do iz = 2, nz
        w_mid(iz) = (w(iz-1)+w(iz))/2.d0
      end do
      w_mid(1) = w_mid(2)  ! For plotting, not used in calculations

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Calculate thermal properties of firn and ice
! ----------------------------------------------------------------------
! conductivity and heat capacity
! Described in Table 1 and Section 3.3.3 in Goujon et al., JGR, 2003
! Thermal conductivity of pure ice: Weller and Schwerdtfeger, J. Glaciol, 1971
! Thermal conductivity of firn: Schwander et al., JGR, 1997
! Heat capacity of pure ice: Paterson, The physics of glaciers, 1994
! Heat capacity of firn: Schwander et al., JGR, 1997 (just multiply by ro)
!
! Input variables:
! ---------------
! temp_ice(nz): borehole temperature (Celcius)
! rho(nz): borehole density (g cm-3)
! rho_ice: density of pure ice
!
! Working variables:
! -----------------
! k_gp: pure ice conductivity (W m-1 C-1)
!
! Output variables:
! ----------------
! heat_cap(nz): firn and ice heat capacity (J kg-1 K-1)
! conduc(nz): firn and ice conductivity (W m-1 K-1)
! ----------------------------------------------------------------------
      subroutine therm_prop(nz, rho_ice, temp_ice, rho, heat_cap,
     -                      conduc)

! Declarations
! ------------
      implicit none
      integer:: nz, iz
      double precision:: temp_ice(nz), rho(nz), rho_ice(nz),
     -                   heat_cap(nz), conduc(nz)

      do iz = 1, nz

!       Pure ice conductivity
!       ---------------------
!       Preferred formulation: Weller and Schwerdtfeger, J. Glaciol, 1971
!       Other formulations: Salamatin et al., JGR, 1998, Yin-Chao Yen, 1981
        conduc(iz) = 2.22d0*(1.d0-6.7d-3*(temp_ice(iz)
     -                                    -273.15d0))       ! Weller, 1971
!       conduc(iz) = 9.828d0*exp(-5.7d-3*temp_ice(iz))      ! Yin-Chao Yen, 1981
!       conduc(iz) = 2.55d0*(1.d0-4.4d-3*(temp_ice(iz)
!    -                                    -273.15d0+30.d0)) ! Salamatin, 1998

!        Firn and ice conductivity
!        -------------------------
!        Preferred formulation: Paterson, 1994 + Schwander 1997
!        Other fomulations: Salamatin, J. Glaciol., 2000 and
!        Festa et al., Ann. Glaciol., 1999 and Festa and Rossi, in book, 1999
!+       conduc(iz) = conduc(iz)*((rho(iz)/rho_ice(iz))**
!+   -                     (2.d0-0.5d0*(rho(iz)/rho_ice(iz)))) ! Schwander, 1997
!        conduc(iz) = conduc(iz)*0.45d0
!                   * (1.d0-(1.d0-rho(iz)/rho_ice(iz)))
!    -              / (0.45d0+1.d0-(rho(iz)/rho_ice(iz)))      ! Salamatin, 2000
!        conduc(iz) = conduc(iz)
!    -              * (1.556d0*rho(iz)/rho_ice(iz)-0.556d0)    ! Festa, 1999
         conduc(iz) = conduc(iz)/2.279496d0                    ! Calonne, 2011
     -              * (2.5d0*(rho(iz)/rho_ice(iz)*0.917075d0)**2
     -                 - 1.23d-1*(rho(iz)/rho_ice(iz)*0.917075d0)
     -                 + 0.024d0)

!       Heat capacity (pure ice value multiplied by density)
!       -------------
!       Preferred formulation: Paterson, 1994
!       Other fomulation: Salamatin, JGR, 1998
        heat_cap(iz) = (152.5d0+7.122d0*temp_ice(iz))
     -                *rho(iz)*1.d3                              ! Paterson
!       heat_cap(iz) = 1.88d3*(1.d0+4.d-3*(temp_ice(iz)-273.15d0
!                                          +30.d0))*rho(iz)*1.d3 ! Salamatin
      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! subroutine diffusion: heat diffusion
! ----------------------------------------------------------------------
! Described in Section 2.2.1 in Goujon et al., JGR, 2003
! Solves equation: rho*heat_cap*DT/Dt=D(K*DT/Dz)/Dz-rho*heat_cap*w*DT/Dz
! Underlying assumptions: horizontal heat diffusion neglected (because ice
! sheets are ~1000 times wider than thick), heat produced by horizontal
! advection and strain heating are neglected.
! 
! Temperature is not calculated in the top few meters of the firn (isothermal
! snow approximation). The upper boundary for temperature calculation is set
! at the depth where density is D0 if choix=1 or 2 m depth if choix=2
!
! WARNING: upper boundary setup for seasonal variations not active
! ----------------------------------------------------------------------
      subroutine diffusion(conduc, heat_cap, w_mid, temp_ice,
     -                     temp_ice_new, surf_temp, base_temp,
     -                     dt, depth, nz, iz_conv)

      implicit none
      integer:: nz, iz_conv, iz
      double precision:: surf_temp, base_temp, dt
      double precision:: conduc(nz), conduc_mid(nz), heat_cap(nz),
     -                   heat_cap_mid(nz), w_mid(nz), depth(nz)
      double precision:: temp_ice(nz), temp_ice_new(nz)

      double precision:: yr, dts
      double precision:: term1, term2, term3, term4
      double precision:: dz(nz), diag(nz), ssdiag(nz), surdiag(nz)

! Calculate depth step
! --------------------
      do iz = 2, nz
        dz(iz) = depth(iz)-depth(iz-1)
      end do

! Thermal properties at mid distance between gridpoints
! -----------------------------------------------------
      conduc_mid(1) = conduc(1)
      heat_cap_mid(1) = heat_cap(1)
      do iz = 2, nz
        conduc_mid(iz) = (2.d0*conduc(iz-1)*conduc(iz))
     -                 / (conduc(iz-1)+conduc(iz))
        heat_cap_mid(iz) = (2.d0*heat_cap(iz-1)*heat_cap(iz))
     -                   / (heat_cap(iz-1)+heat_cap(iz))
      end do
! Numerical test: constant thermal properties, no advection
!     do iz = 1, nz
!        conduc_mid(iz) = conduc(nz)
!        heat_cap_mid(iz) = heat_cap(nz)
!     end do
!     w_mid(:) = 0.d0

! Convert time step from years to seconds
! ---------------------------------------
      yr = 365.25d0*24.d0*3600.d0
      dts = dt*yr

      do iz = 2, nz-1

        term1 = dt*heat_cap_mid(iz)*w_mid(iz) / (dz(iz)*heat_cap(iz))
        term2 = dts*2.d0*dz(iz+1)*conduc_mid(iz)
     -        / (heat_cap(iz)*(dz(iz)+dz(iz+1))*dz(iz)*dz(iz))
        term3 = dts*2.d0*dz(iz)*conduc_mid(iz+1)
     -        / (heat_cap(iz)*(dz(iz)+dz(iz+1))*dz(iz+1)*dz(iz+1))
        term4 = dts*2.d0*(dz(iz+1)*dz(iz+1)-dz(iz)*dz(iz))*conduc(iz)
     -        / (heat_cap(iz)*(dz(iz)+dz(iz+1))*(dz(iz)+dz(iz+1)))

        ssdiag(iz) = -term1 - term2 + term4/(dz(iz)*dz(iz))

        diag(iz) = 1.d0 + term1 + term2 + term3
     -           + term4/(dz(iz+1)*dz(iz+1)) - term4/(dz(iz)*dz(iz))

        surdiag(iz) = -term3 - term4/(dz(iz+1)*dz(iz+1))

      end do

!     Upper boundary conditions
!     -------------------------
!     do iz = 1, iz_conv  ! 2003
!       temp_ice(iz) = surf_temp
!       diag(iz) = 1.d0
!       ssdiag(iz) = 0.d0
!       surdiag(iz) = 0.d0
!     end do
      temp_ice(1) = surf_temp  ! 2014
      diag(1) = 1.d0
      ssdiag(1) = 0.d0
      surdiag(1) = 0.d0

!     Lower boundary conditions
!     -------------------------
      temp_ice(nz) = base_temp
      diag(nz) = 1.d0
      ssdiag(nz) = 0.d0
      surdiag(nz) = 0.d0

!     Tridiagonal matrix inversion
!     ----------------------------
      CALL tridiag(ssdiag, diag, surdiag, temp_ice, temp_ice_new, nz)
!     CALL solve_tridiag(ssdiag, diag, surdiag, temp_ice,
!    -                   temp_ice_new, nz)

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Calculate gas age related parameters
! ----------------------------------------------------------------------
      subroutine calc_gas_age(nz, nt, it, iopt_conv, iz_conv, depth,
     -                        temp_ice, rho, rho_ice, drel_co, crit_lid,
     -                        surf_age, sink, depth_lid, dage_lid,
     -                        temp_lid, temp_surf, temp_mean,
     -                        depth_conv, dage_conv, temp_conv,
     -                        depth_cod, dage_cod, temp_cod, lidie,
     -                        surf_accu)

! Declarations
! ------------
      implicit none
      integer:: nz, nt, it, iopt_conv, iz_conv
      double precision:: drel_co, crit_lid, surf_accu
      double precision:: depth(nz), temp_ice(nz), rho(nz), rho_ice(nz)
      double precision:: surf_age(nt), sink(nt)
      double precision:: depth_lid(nt), dage_lid(nt), temp_lid(nt),
     -                   temp_surf(nt), temp_mean(nt), depth_conv(nt),
     -                   dage_conv(nt), temp_conv(nt), lidie(nt)
      double precision:: depth_cod(nt), dage_cod(nt), temp_cod(nt)

      integer:: iz, iz_lid, iiz_conv, iz_cod, iit
      double precision:: drel_lid
      double precision:: interpol

! Calculate lock-in zone depth ice equivalent
! -------------------------------------------
! WARNING: erased below with diffusive zone width calculation
! Modified drel_lid for comparison with Fig 1 in Barnola et al., 1991
!     lidie(it) = 0.d0
!     do iz = 1, nz
!       lidie(it) = lidie(it) + (depth(iz+1)-depth(iz))
!    -                         *rho(iz)/rho_ice(iz)
!       if(lidie(it) .ge. 57.2d0) then
!         drel_lid = rho(iz)/rho_ice(iz)
!         exit
!       end if
!     end do

! Find lock-in depth and related parameters
! -----------------------------------------
      iz_lid = 1
      do iz = 1, nz
! 2003: fixed porosity ratio (crit_lid)
!       crit_lid = 0.17  ! for "critporo" test
!       drel_lid = 1.d0-(1.d0-drel_co)*(crit_lid/0.37d0)**(-1.d0/7.6d0)
! Modified criterion for comparison with Fig 1 in Barnola et al., 1991
!       drel_lid = 0.815d0/rho_ice(iz)  ! JMB91
! Accumulation rate dependent criterion based on Witrant et al., 2012
! Camille 2015
        drel_lid = (1.43d-2*log(1.d0/surf_accu)+0.783d0)/rho_ice(iz)
        if(drel_lid .ge. drel_co) then           ! Camille aout 2016  
          drel_lid = drel_co                     ! Camille aout 2016
        end if
        if(rho(iz)/rho_ice(iz) .lt. drel_lid) then
          iz_lid = iz
        else
          exit
        end if
      end do
!     print*,'drel_lid, rho_lid', drel_lid, drel_lid*rho_ice(iz_lid)
      depth_lid(it) = interpol(drel_lid*rho_ice(iz_lid),
     -                         rho(iz_lid+1), rho(iz_lid),
     -                         depth(iz_lid+1), depth(iz_lid))
      temp_lid(it) = interpol(drel_lid*rho_ice(iz_lid),
     -                        rho(iz_lid+1), rho(iz_lid),
     -                        temp_ice(iz_lid+1), temp_ice(iz_lid))

      temp_surf(it) = temp_ice(1)
      temp_mean(it) = temp_ice(1)
      do iz = 2, iz_lid
        temp_mean(it) = temp_mean(it) + temp_ice(iz)
      end do
      temp_mean(it) = temp_mean(it)/real(iz_lid)

! Find convective zone depth and related parameters
! -------------------------------------------------
      iiz_conv = 1
      do iz = 2, nz
        if(depth(iz) .le. depth_conv(it)) then
          iiz_conv = iz
        else
          exit
        end if
      end do
      if(iopt_conv .eq. 1) iz_conv = iiz_conv
      temp_conv(it) = temp_ice(iiz_conv)

! Find close-off depth and related parameters
! -------------------------------------------
      iz_cod = 1
      do iz = 1, nz
        if(rho(iz)/rho_ice(iz) .lt. drel_co) then
          iz_cod = iz
        else
          exit
        end if
      end do
      depth_cod(it) = interpol(drel_co*rho_ice(iz_cod),
     -                         rho(iz_cod+1), rho(iz_cod),
     -                         depth(iz_cod+1), depth(iz_cod))
      temp_cod(it) = interpol(drel_co*rho_ice(iz_cod),
     -                        rho(iz_cod+1), rho(iz_cod),
     -                        temp_ice(iz_cod+1), temp_ice(iz_cod))

! Calculate threshold ages
! ------------------------
      do iit = it, 1, -1
        if(sink(iit) .le. depth_conv(it)) then
          dage_conv(it) = surf_age(it)-surf_age(iit)
        end if
        if(sink(iit) .le. depth_lid(it)) then
          dage_lid(it) = surf_age(it)-surf_age(iit)
        end if
        if(sink(iit) .le. depth_cod(it)) then
          dage_cod(it) = surf_age(it)-surf_age(iit)
        else
          exit
        end if
      end do

! Calculate diffusive zone width in meters of ice equivalent
! ----------------------------------------------------------
      lidie(it) = 0.d0
      do iz = iiz_conv+1, iz_lid
        lidie(it) = lidie(it) + (depth(iz+1)-depth(iz))
     -                         *rho(iz)/rho_ice(iz)
      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! subroutine calc_cbair: calculate air concentration in bubbles
! ----------------------------------------------------------------------
! Based on Rommelaere et al., JGR, 1997 - steady state calculation
! Non steady-state version to be discussed with Emmanuel Witrant
!
! Input variables:
! ----------------
! nz           : number of depth layers
! iz_co        : current close-off depth
! drel_co      : current relative density at close-off
! grav         : gravity constant (m s-2)
! gas_cst      : gas constant (J K-1 mol-1)
! mair         : Molecular mass of air (kg/mol)
! surf_accu    : site accumulation rate (m w. eq./yr)
! press_atm    : atmospheric pressure (bars, at surface)
! depth(nz)    : model depth levels
! temp_ice(nz) : temperature in firn and ice (K)
! rho_ice(nz)  : pure ice density (g/cm3)
! rho(nz)      : firn density (g/cm3)
!
! Gas transport model variables
! -----------------------------
! poro_rap(nz) : closed/total porosity ratio
! epsil(nz)    : total porosity (pores volume / firn layer volume)
! f(nz)        : open porosity (open pores volume / firn layer volume)
! v(nz)        : firn sinking speed (m/yr)
!
! Output variable:
! ----------------
! air_cont     : air content (cm3 stp / g if ice)
! porvol_co    : close-off porous volume (cm3  / g if ice)
! ----------------------------------------------------------------------
      subroutine calc_cbair(nz, nz2, nz_mul, iz_co, grav, gas_cst, mair,
     -                      surf_accu, drel_co, press_atm, depth,
     -                      temp_ice, rho_ice, rho, air_cont, porvol_co,
     -                      surf_inso, aa_inso, bb_inso, cc_inso,
     -                      iopt_tac, accu_firn)

! Declarations
! ------------
      implicit none
      integer:: nz, nz2, nz_mul, iz_co, iopt_tac
      double precision:: grav, gas_cst, mair, surf_accu, drel_co,
     -                   press_atm, surf_inso, accu_firn
      double precision:: aa_inso, bb_inso, cc_inso
      double precision, dimension(:):: depth(nz), temp_ice(nz)
      double precision, dimension(:):: rho_ice(nz), rho(nz)

      double precision:: press_co, air_cont, porvol_co

      integer:: iz, iiz, nz_firn
      double precision:: poro_co, poro_rap_cont
      double precision, dimension(:):: dept2(nz2), temp_ic2(nz2)
      double precision, dimension(:):: rh2_ice(nz2), rh2(nz2)
      double precision, dimension(:):: poro_rap(nz2), cbair(nz2)
      double precision, dimension(:):: epsil(nz2), f(nz2), v(nz2)
      double precision, dimension(:):: ctot(nz2), puits(nz2)

! Interpolate input variables on finer depth grid
! -----------------------------------------------
      dept2(1) = depth(1)
      temp_ic2(1) = temp_ice(1)
      rh2(1) = rho(1)
      rh2_ice(1) = rho_ice(1)
      do iz = 2, nz
        dept2(nz_mul*(iz-1)+1) = depth(iz)
        temp_ic2(nz_mul*(iz-1)+1) = temp_ice(iz)
        rh2(nz_mul*(iz-1)+1) = rho(iz)
        rh2_ice(nz_mul*(iz-1)+1) = rho_ice(iz)
        if(nz_mul .gt. 1) then
          do iiz = 2, nz_mul
            dept2(nz_mul*(iz-2)+iiz) = depth(iz-1)
     -                               + (depth(iz)-depth(iz-1))
     -                                *real(iiz-1)/real(nz_mul)
            temp_ic2(nz_mul*(iz-2)+iiz) = temp_ice(iz-1)
     -                                  + (temp_ice(iz)-temp_ice(iz-1))
     -                                   *real(iiz-1)/real(nz_mul)
            rh2(nz_mul*(iz-2)+iiz) = rho(iz-1) + (rho(iz)-rho(iz-1))
     -                                         *real(iiz-1)/real(nz_mul)
            rh2_ice(nz_mul*(iz-2)+iiz) = rho_ice(iz-1)
     -                                 + (rho_ice(iz)-rho_ice(iz-1))
     -                                  *real(iiz-1)/real(nz_mul)
        end do
        end if
      end do
!     print*,'coucou2b'

! Calculate gas transport model variables
! ---------------------------------------
!     aa = amplitude of TAC variability attributed to insolation
!     bb = inso_moy (at a given site)
!     aa = 1.5d-3
!     bb = 372.7d0 ! mean insolation
!     cc = 381.5d0 ! current insolation
      if (iopt_tac .ne. 2 .and. iopt_tac .ne. 3) then
!       porvol_co = (1.d0/drel_co - 1.d0)/rho_ice(iz_co)
        porvol_co = 6.95d-4*temp_ice(iz_co)-0.043d0
      else if (iopt_tac .eq. 2 .or. iopt_tac .eq. 3) then
!       porvol_co = (1.d0/(6.54d-3*log(1.d0/accu_firn) + 0.815d0) ! EDC adjust
!       porvol_co = (1.d0/(6.54d-3*log(1.d0/surf_accu) + 0.816d0) ! test
        porvol_co = (1.d0/(6.54d-3*log(1.d0/accu_firn) + 0.816d0)
     -               - 1.d0/rho_ice(iz_co))
      end if
      if(surf_inso .ge. 0) then
        porvol_co = porvol_co*(1.d0-aa_inso*(surf_inso-bb_inso))
     -                       /(1.d0-aa_inso*(cc_inso-bb_inso))
      end if
      poro_co = 1.d0- 1.d0/(1.d0+rho_ice(iz_co)*porvol_co)

      do iz = 1, nz2
        epsil(iz) = 1.d0 - rh2(iz)/rh2_ice(iz)
! Goujon et al., 2003
        poro_rap(iz) =  0.37d0*(epsil(iz)/poro_co)**(-7.6d0)
!       poro_rap(iz) =  0.31d0*(epsil(iz)/poro_co)**(-7.6d0) ! EDC adjusted
! Schwander et al., 1993
!       poro_rap(iz) = exp(75.d0*(rh2(iz)/0.8373d0-1.d0))
!       poro_rap(iz) = 0.25d0*exp(75.d0*(rh2(iz)/0.8365d0-1.d0)) ! EDC adjusted
! Severinghaus and Battle, 2006
!       if(rho(iz) .lt. 0.815d0) then
!         poro_rap(iz) = exp(75.d0*(rh2(iz)/0.8373d0-1.d0))
!       else
!         poro_rap(iz) = (1.6105d0*rh2(iz) - 1.297d0)/epsil(iz)
!       end if

        if(poro_rap(iz) .gt. 1.d0) poro_rap(iz) = 1.d0
        f(iz) = epsil(iz)*(1.d0-poro_rap(iz))
        f(iz) = max(0.d0, f(iz))
        if(poro_rap(iz) .lt. 1.d0) nz_firn = iz + 1  ! Full close-off depth
        v(iz) = surf_accu/rh2(iz)  ! Sinking speed
      end do
!     print*,'coucou2c'

! Air concentration at hydrostatic equilibrium (open pores)
! --------------------------------------------
      do iz = 1, nz2
        if(f(iz) .gt. 0.d0) then
          ctot(iz) = exp(mair*grav*dept2(iz)/(gas_cst*temp_ic2(iz)))
        else
          ctot(iz) = exp(mair*grav*dept2(nz_firn)
     -             / (gas_cst*temp_ic2(nz_firn)))
        end if
      end do

! Initialize nul air concentration in closed bubbles of top layer
! ---------------------------------------------------------------
      cbair(1) = 0.d0

! Calculate air concentration in bubbles (Rommelaere et al., 1997)
! --------------------------------------
      do iz = 1, nz2-1
        if(f(iz+1) .gt. 0.d0) then
          puits(iz)=ctot(iz)*(epsil(iz)/epsil(iz+1)*f(iz+1)-f(iz))
          cbair(iz+1)=v(iz)/v(iz+1)*(cbair(iz)-puits(iz))
        else
          cbair(iz+1)=v(iz)/v(iz+1)*cbair(iz)
        end if
      end do

! Calculate air content
! ---------------------
      press_co = press_atm*exp(mair*grav*depth(iz_co)
     -                         /(gas_cst*temp_ice(iz_co)))

      if(iopt_tac .le. 3) then
        air_cont = press_co*porvol_co/temp_ice(iz_co)
     -           * 273.15d0/1.01325d0

      else if(iopt_tac .eq. 4) then
        porvol_co = cbair(nz_firn)/rh2(nz_firn)
        air_cont = press_co*porvol_co/temp_ice(iz_co)
     -           * 273.15d0/1.01325d0

      end if

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Calculate equilibrium fractionations for del-15N(N2) and del-40Ar
! -----------------------------------------------------------------
! The calculation below is described in Section 4.3.1 and
! equations 14-20 in Goujon et al., JGR, 2003
!
! Input variables
! ---------------
! depth_conv: bottom depth of the convective zone (m)
! depth_lid: lock-in depth (crit_lid defined)
! temp_surf: temperature at the firn surface (Kelvin)
! temp_lid: Temperature at lock in depth (Kelvin)
! temp_mean: mean temperature of the firn (Kelvin)
!
! Output variables
! ----------------
! d15n_g: gravitational fractionation for del-15N
! d40ar_g: gravitational fractionation for del-40Ar
! d15n_th: thermal fractionation for del-15N
! d40ar_th: thermal fractionation for del-40Ar
! ----------------------------------------------------------------------
      subroutine isot_inert(nt, grav, gas_cst, depth_conv, depth_lid,
     -                      temp_surf, temp_lid, temp_mean,
     -                      d15n_g, d40ar_g, d15n_th, d40ar_th)

! Declarations
! ------------
      implicit none
      integer:: nt, it
      double precision:: grav, gas_cst
      double precision:: depth_conv(nt), depth_lid(nt),
     -                   temp_surf(nt), temp_lid(nt), temp_mean(nt)
      double precision:: d15n_g(nt), d40ar_g(nt),
     -                   d15n_th(nt), d40ar_th(nt)

      double precision:: del_m_15n, del_m_40ar
      double precision:: omega_15n, omega_40ar
      double precision:: temp_hot, temp_cold, temp_eff, var, dz_diffus

! Initializations
! ---------------
      del_m_15n  = 0.001d0
      del_m_40ar = 0.004d0

! Start time loop
! ---------------
      do it = 1, nt-1

!       Diffusive zone thickness
!       ------------------------
        dz_diffus = depth_lid(it)-depth_conv(it)

!       Effective mean firn temperature for thermal convection
!       ------------------------------------------------------
!       This calculation is equation (17) in Goujon et al., JGR, 2003
        temp_hot  = max(temp_surf(it), temp_lid(it))
        temp_cold = min(temp_surf(it), temp_lid(it))
        if(temp_hot .ne. temp_cold) then
         temp_eff = temp_hot*temp_cold/(temp_hot-temp_cold)
     -            * log(temp_hot/temp_cold)
        else
          temp_eff = 0.d0
        end if

!       Series development in order to avoid singularity at T_hot=T_cold
!       (no change in results with ifort as well as gfortran)
!       var = (temp_hot-temp_cold)/temp_cold
!       temp_eff = temp_hot*(1.d0-var*(0.5d0-var*(1.d0/3.d0-var*(0.25d0
!    -                -var*(1.d0/5.d0-var*(1.d0/6.d0-var*(1.d0/7.d0
!    -                -var*(1.d0/8.d0-var*(1.d0/9.d0-var*0.1d0)))))))))

!       Calculate gravitational fractionation
!       -------------------------------------
!       This calculation is equation (14) in Goujon et al., JGR, 2003
        d15n_g(it)  = 1.d3*(exp(del_m_15n*grav*dz_diffus
     -                      /gas_cst/temp_mean(it))-1.d0)
        d40ar_g(it) = 1.d3*(exp(del_m_40ar*grav*dz_diffus
     -                      /gas_cst/temp_mean(it))-1.d0)

!       Thermal diffusion sensitivities for del-15N and del-40Ar
!       --------------------------------------------------------
!       This calculation is equation (16) in Goujon et al., JGR, 2003
!       Measured values from Grachev and Severinghaus, J. Pys. Chem. A, 2003
!       and Grachev and Severinghaus, Geochim. Cosmochim. Acta, 2003
        if(temp_eff .ne. 0.d0) then
          omega_15n  = 8.656d0/temp_eff - 1232.d0/temp_eff**2
          omega_40ar = 26.08d0/temp_eff - 3952.d0/temp_eff**2
        else
          omega_15n  = 0.d0
          omega_40ar = 0.d0
        end if

!       Calculate thermal fractionation
!       -------------------------------
        d15n_th(it)  = omega_15n*(temp_surf(it)-temp_lid(it))
        d40ar_th(it) = omega_40ar*(temp_surf(it)-temp_lid(it))

! End time loop
! -------------
      end do

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! Place gas related results on output depth grid and gas age scale, write
! ----------------------------------------------------------------------
      subroutine gas_write(nt, nz_out, depth_out, surf_depth, surf_age,
     -                     depth_cod, dage_cod, temp_cod, depth_lid,
     -                     dage_lid, temp_lid, depth_conv, dage_conv,
     -                     temp_conv, d15n_g, d40ar_g, d15n_th,
     -                     d40ar_th, lidie, air_cont, porvol_co)

! Declarations
! ------------
      implicit none
      integer:: nt, nz_out, it, iz, itt, iz0
      double precision:: depth_out(nz_out), surf_depth(nt), surf_age(nt)
      double precision:: depth_cod(nt), dage_cod(nt), temp_cod(nt),
     -                   depth_lid(nt), dage_lid(nt), temp_lid(nt),
     -                   depth_conv(nt), dage_conv(nt), temp_conv(nt),
     -                   d15n_g(nt), d40ar_g(nt),
     -                   d15n_th(nt), d40ar_th(nt), lidie(nt),
     -                   air_cont(nt), porvol_co(nt)
      double precision:: iceage_out(nz_out), log_rho(nz_out)
      double precision:: codage_out(nz_out), depth_codo(nz_out),
     -                   dage_codo(nz_out), temp_codo(nz_out),
     -                   air_conto(nz_out), porvol_codo(nz_out)
      double precision:: lidage_out(nz_out), depth_lido(nz_out),
     -                   dage_lido(nz_out), temp_lido(nz_out),
     -                   depth_convo(nz_out), dage_convo(nz_out),
     -                   temp_convo(nz_out), d15n_go(nz_out),
     -                   d40ar_go(nz_out), d15n_tho(nz_out),
     -                   d40ar_tho(nz_out), lidieo(nz_out)
      double precision:: interpol

! Interpolate ice ages on output depth grid
! -----------------------------------------
      iz0 = 1
      itt = nt
      do iz = 1, nz_out
        if(depth_out(iz) .lt. surf_depth(nt)) then
          depth_out(iz) = surf_depth(nt)
        end if
        if(depth_out(iz) .gt. surf_depth(1)) then
          depth_out(iz) = surf_depth(1)
        end if

!       Find appropriate input depth interval
!       -------------------------------------
        do it = itt, 2, -1
          if(surf_depth(it) .lt. depth_out(iz)) then
            itt = it
          else
            exit
          end if
        end do

!       Interpolate
!       -----------
        iceage_out(iz) = interpol(depth_out(iz),
     -                            surf_depth(itt), surf_depth(itt-1),
     -                            surf_age(itt), surf_age(itt-1))
      end do

! LID-related parameters
! ----------------------
      itt = nt
      do iz = 1, nz_out

!       Find appropriate gas age interval
!       ---------------------------------
        do it = itt, 2, -1
          if(surf_age(it)-dage_lid(it) .gt. iceage_out(iz)) then
            itt = it
            cycle
          else
            exit
          end if
          iz0 = max(iz0, iz)
        end do

!       Interpolate
!       -----------
        depth_lido(iz) = interpol(iceage_out(iz),
     -                            surf_age(itt)-dage_lid(itt),
     -                            surf_age(itt-1)-dage_lid(itt-1),
     -                            depth_lid(itt), depth_lid(itt-1))
        dage_lido(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_lid(itt),
     -                           surf_age(itt-1)-dage_lid(itt-1),
     -                           dage_lid(itt), dage_lid(itt-1))
        lidage_out(iz) = iceage_out(iz)-dage_lido(iz)
        temp_lido(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_lid(itt),
     -                           surf_age(itt-1)-dage_lid(itt-1),
     -                           temp_lid(itt), temp_lid(itt-1))
        depth_convo(iz) = interpol(iceage_out(iz),
     -                             surf_age(itt)-dage_lid(itt),
     -                             surf_age(itt-1)-dage_lid(itt-1),
     -                             depth_conv(itt), depth_conv(itt-1))
        dage_convo(iz) = interpol(iceage_out(iz),
     -                            surf_age(itt)-dage_lid(itt),
     -                            surf_age(itt-1)-dage_lid(itt-1),
     -                            dage_conv(itt), dage_conv(itt-1))
        temp_convo(iz) = interpol(iceage_out(iz),
     -                            surf_age(itt)-dage_lid(itt),
     -                            surf_age(itt-1)-dage_lid(itt-1),
     -                            temp_conv(itt), temp_conv(itt-1))
        d15n_go(iz) = interpol(iceage_out(iz),
     -                         surf_age(itt)-dage_lid(itt),
     -                         surf_age(itt-1)-dage_lid(itt-1),
     -                         d15n_g(itt), d15n_g(itt-1))
        d40ar_go(iz) = interpol(iceage_out(iz),
     -                          surf_age(itt)-dage_lid(itt),
     -                          surf_age(itt-1)-dage_lid(itt-1),
     -                          d40ar_g(itt), d40ar_g(itt-1))
        d15n_tho(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_lid(itt),
     -                           surf_age(itt-1)-dage_lid(itt-1),
     -                          d15n_th(itt), d15n_th(itt-1))
        d40ar_tho(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_lid(itt),
     -                           surf_age(itt-1)-dage_lid(itt-1),
     -                           d40ar_th(itt), d40ar_th(itt-1))
        lidieo(iz) = interpol(iceage_out(iz),
     -                        surf_age(itt)-dage_lid(itt),
     -                        surf_age(itt-1)-dage_lid(itt-1),
     -                        lidie(itt), lidie(itt-1))
      end do

! COD-related parameters
! ----------------------
      itt = nt
      do iz = 1, nz_out

!       Find appropriate gas age interval
!       ---------------------------------
        do it = itt, 2, -1
          if(surf_age(it)-dage_cod(it) .gt. iceage_out(iz)) then
            itt = it
            cycle
          else
            exit
          end if
          iz0 = max(iz0, iz)
        end do
        if(depth_out(iz) .lt. depth_cod(itt)) cycle

!       Interpolate
!       -----------
        depth_codo(iz) = interpol(iceage_out(iz),
     -                            surf_age(itt)-dage_cod(itt),
     -                            surf_age(itt-1)-dage_cod(itt-1),
     -                            depth_cod(itt), depth_cod(itt-1))
        dage_codo(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_cod(itt),
     -                           surf_age(itt-1)-dage_cod(itt-1),
     -                           dage_cod(itt), dage_cod(itt-1))
        codage_out(iz) = iceage_out(iz)-dage_codo(iz)
        temp_codo(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_cod(itt),
     -                           surf_age(itt-1)-dage_cod(itt-1),
     -                           temp_cod(itt), temp_cod(itt-1))
        air_conto(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_cod(itt),
     -                           surf_age(itt-1)-dage_cod(itt-1),
     -                           air_cont(itt), air_cont(itt-1))
        porvol_codo(iz) = interpol(iceage_out(iz),
     -                           surf_age(itt)-dage_cod(itt),
     -                           surf_age(itt-1)-dage_cod(itt-1),
     -                           porvol_co(itt), porvol_co(itt-1))
      end do

! Write results
! -------------
! Edge effects minimized by if tests below
      open(11, file='cod_thresh.txt')
      do iz = iz0, nz_out
        if(depth_out(iz) .gt. surf_depth(1)) exit
        if(depth_out(iz) .lt. surf_depth(nt-1)+depth_codo(iz)) cycle
        if(-iceage_out(iz) .lt. +dage_codo(iz)-surf_age(nt-1)) cycle
        if(depth_codo(iz) .le. 0.d0) cycle
        write(11,'(2(f8.3, x), f11.3, x, 3(f10.5, x), 3(x,g12.5))')
     -       depth_out(iz), depth_codo(iz), dage_codo(iz),
     -       temp_codo(iz)-273.15d0, air_conto(iz), porvol_codo(iz),
     -       -iceage_out(iz), -iceage_out(iz)-dage_codo(iz)
      end do
      close(11)
      open(11, file='lid_thresh.txt')
      do iz = iz0, nz_out
        if(depth_out(iz) .gt. surf_depth(1)) exit
! Comment the line below for steady state outputs
!       if(depth_out(iz) .lt. surf_depth(nt-1)+depth_lido(iz)) cycle
        if(-iceage_out(iz) .lt. +dage_lido(iz)-surf_age(nt-1)) cycle
        if(depth_lido(iz) .le. 0.d0) cycle
        write(11,'(2(f8.3, x), f11.3, x, f9.3, x, f8.3)') 
     -       depth_out(iz), depth_lido(iz), dage_lido(iz),
     -       temp_lido(iz)-273.15d0, depth_convo(iz)
      end do
      close(11)
! Modified output for comparison with Fig 1 in Barnola et al., 1991
! WARNING: erases previous lid_thresh.r file
!     open(11, file='lid_thresh.txt')
!     do iz = iz0, nz_out
!       if(depth_out(iz) .gt. surf_depth(1)) exit
!       if(depth_out(iz) .lt. surf_depth(nt)) cycle
!       if(depth_out(iz) .lt. depth_lid(nt-1)) cycle
!       if(dage_lido(iz) .gt. -iceage_out(iz)) cycle
!       write(11,*) -iceage_out(iz)*1.d-3, -dage_lido(iz)  ! JMB91
!     end do
!     close(11)

      open(11, file='isot_inert.txt')
      do iz = iz0, nz_out
        if(depth_out(iz) .gt. surf_depth(1)) exit
        if(depth_out(iz) .lt. surf_depth(nt-1)+depth_lido(iz)) cycle
        if(-iceage_out(iz) .lt. +dage_lido(iz)-surf_age(nt-1)) cycle
        if(depth_lido(iz) .le. 0.d0) cycle
        write(11,'(2(f8.3, x), f9.3, x, 8(f9.4, x), x, f9.3, x, f8.3,
     -       5(x,g12.5))') 
     -       depth_out(iz), depth_lido(iz)-depth_convo(iz),
     -       dage_lido(iz)-dage_convo(iz),
     -       d15n_go(iz)+d15n_tho(iz), d40ar_go(iz)+d40ar_tho(iz),
     -       d15n_go(iz), d40ar_go(iz), d15n_tho(iz), d40ar_tho(iz),
     -       (d15n_go(iz)+d15n_tho(iz))-(d40ar_go(iz)+d40ar_tho(iz))
     -        /4.d0, (d40ar_go(iz)+d40ar_tho(iz))/4.d0, dage_lido(iz),
     -       lidieo(iz), iceage_out(iz), 
!    -       iceage_out(iz) + dage_lido(iz)+dage_convo(iz),
     -       -(iceage_out(iz) + dage_lido(iz)+dage_convo(iz)),
     -       log_rho(iz)
      end do
      close(11)

      open(11, file='isot_diag.txt')
      do iz = iz0, nz_out
        if(depth_out(iz) .gt. surf_depth(1)) exit
        if(depth_out(iz) .lt. surf_depth(nt-1)+depth_lido(iz)) cycle
        if(-iceage_out(iz) .lt. +dage_lido(iz)-surf_age(nt-1)) cycle
        if(depth_lido(iz) .le. 0.d0) cycle
        write(11,'(3(f8.3, x), 7(f8.4, x), x, f9.3, x, f8.3)') 
     -       depth_out(iz), temp_convo(iz)-273.15d0,
     -       temp_lido(iz)-273.15d0, depth_convo(iz), depth_lido(iz),
     -       d15n_go(iz), d40ar_go(iz), d15n_tho(iz), d40ar_tho(iz),
     -       (d15n_go(iz)+d15n_tho(iz))-(d40ar_go(iz)+d40ar_tho(iz))
     -        /4.d0, dage_lido(iz), lidieo(iz)
      end do
      close(11)

! End subroutine
! --------------
      end

! ----------------------------------------------------------------------
! function interpol: linear interpolation
! ----------------------------------------------------------------------
      double precision function interpol(x, x1, x2, y1, y2)

! Declarations
! ------------
      implicit none
      double precision:: x, x1, x2, y1, y2

! Interpolation
! -------------
      interpol = y1 + (y2-y1)*(x-x1)/(x2-x1)

! End function
! ------------
      end

! ----------------------------------------------------------------------
! subroutine tridiag: tridiagonal matrix inversion
! ----------------------------------------------------------------------
! Same routine as in gas transport model from Rommelaere et al., JGR, 1997
! ----------------------------------------------------------------------

      subroutine tridiag(a,b,c,r,u,N)
      implicit none
      integer N,IFAIL,JJ
      double precision:: a(N),b(N),c(N),r(N),u(N),gam(N),BET

      IFAIL=0
      IF (abs(B(1)).LT.1.d-20) THEN
       B(1)=1.0d0
       IFAIL=1
      ENDIF

      BET=B(1)
      U(1)=R(1)/BET

      DO JJ=2,N
        GAM(JJ)=C(JJ-1)/BET
        BET=B(JJ)-A(JJ)*GAM(JJ)
        IF (abs(BET).LT.1.d-20) THEN
          BET=1.0d0
          IFAIL=1
        ENDIF
        U(JJ)=(R(JJ)-A(JJ)*U(JJ-1))/BET
      ENDDO

      DO JJ=N-1,1,-1
        U(JJ)=U(JJ)-GAM(JJ+1)*U(JJ+1)
      ENDDO
      IF (IFAIL.EQ.1) THEN
        WRITE(6,*) 'ERREUR: Un pivot est nul dans tridiag ...'
      ENDIF

      END

! ----------------------------------------------------------------------
! subroutine solve_tridiag: tridiagonal matrix inversion
! ----------------------------------------------------------------------
! Alternative to tridiag for numerical testing, provided by Emmanuel
! (the call parameters, described just below, are the same as for tridiag)
!     a - sub-diagonal (means it is the diagonal below the main diagonal)
!     b - the main diagonal
!     c - sup-diagonal (means it is the diagonal above the main diagonal)
!     d - right part
!     x - the answer
!     n - number of equations
! ----------------------------------------------------------------------
      subroutine solve_tridiag(a,b,c,d,x,n)
      implicit none

        integer,intent(in) :: n
        double precision,dimension(n),intent(in) :: a,b,c,d
        double precision,dimension(n),intent(out) :: x
        double precision,dimension(n) :: cp,dp
        double precision :: m
        integer i

! initialize c-prime and d-prime
        cp(1) = c(1)/b(1)
        dp(1) = d(1)/b(1)
! solve for vectors c-prime and d-prime
         do i = 2,n
           m = b(i)-cp(i-1)*a(i)
           cp(i) = c(i)/m
           dp(i) = (d(i)-dp(i-1)*a(i))/m
         enddo
! initialize x
         x(n) = dp(n)
! solve for x from the vectors c-prime and d-prime
        do i = n-1, 1, -1
          x(i) = dp(i)-cp(i)*x(i+1)
        end do

      end 
