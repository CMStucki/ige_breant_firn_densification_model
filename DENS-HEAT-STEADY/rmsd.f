! ----------------------------------------------------------------------
! Calculate root mean square difference between two signals (bicolumn files)
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: iz, nlin1, nlin2, nlin, nsd
      double precision:: depth_min, depth_max, temp, rmsd
      double precision, dimension(:), allocatable:: depth1, dens1
      double precision, dimension(:), allocatable:: depth2, dens2
      double precision, dimension(:), allocatable:: depth, sd
      character(len=160):: file_inp1, file_inp2, comment

! Load input data
! ---------------
      print*,'Reference density profile?'
      read*, file_inp1
      print*,'Test density profile?'
      read*, file_inp2
      print*,'Minimum depth for comparison?'
      read*, depth_min
      print*,'Maximum depth for comparison?'
      read*, depth_max
      print*,'Comment for output?'
      read*, comment

! Read input files
! ----------------
      open(10, file=file_inp1)
      nlin1 = 0
      do
        read(10, *, end=100)
        nlin1 = nlin1 + 1
      end do
 100  rewind(10)
      allocate(depth1(nlin1))
      allocate(dens1(nlin1))
      do iz = 1, nlin1
        read(10, *) depth1(iz), dens1(iz)
      end do
      close(10)

      open(10, file=file_inp2)
      nlin2 = 0
      do
        read(10, *, end=200)
        nlin2 = nlin2 + 1
      end do
 200  rewind(10)
      allocate(depth2(nlin2))
      allocate(dens2(nlin2))
      do iz = 1, nlin2
        read(10, *) depth2(iz), dens2(iz)
      end do
      close(10)

! Calculate root mean square difference
! -------------------------------------
      nlin = min(nlin1, nlin2)
      allocate(depth(nlin))
      allocate(sd(nlin))
      nsd = 0
      rmsd = 0.d0
      do iz = 1, nlin
        if(abs(depth1(iz)-depth2(iz)) .gt. 0.01d0) stop 'depth'
!       if(depth1(iz) .lt. depth_min) cycle
!       if(depth1(iz) .gt. depth_max) exit
        if(dens1(iz) .gt. 0.84d0) exit
        nsd = nsd + 1
        sd(nsd) = (dens2(iz)-dens1(iz))**2
        rmsd = rmsd + sd(nsd)
      end do
!     rmsd = sqrt(rmsd)/real(nsd)  ERROR
      rmsd = sqrt(rmsd/real(nsd))

! Write results
! -------------
      open(11, file='rmsd.r')
      write(11,*) rmsd, trim(comment)
      close(11)

! End program
! -----------
      end
