! ----------------------------------------------------------------------
! Read TALDICE Ca++ concentrations from Schupbach et al., CP, 2013
! Eliminate NaN lines and calculate 1m averages
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: nlin, nhead, ndata, il
      integer, dimension(:), allocatable:: navg
      real:: dumb
      real, dimension(:), allocatable:: depth, age, ca
      real, dimension(:), allocatable:: depth_avg, age_avg, ca_avg
      character(len=80):: file_inp, clin

! Initializations
! ---------------
      file_inp ='taldice2013ca-na.txt'
      nhead = 94

! Read input file
! ---------------
      open(10, file=file_inp)
!     Skip the header
      do il = 1, nhead
        read(10,*)
      end do
!     Calculate total number of data lines in input file
      nlin = 0
      do
        read(10,*, end=100)
        nlin = nlin + 1
      end do
!     Go back to first data line
 100  rewind(10)
      do il = 1, nhead
        read(10,*)
      end do
!     Allocate input variables
      allocate(depth(nlin))
      allocate(age(nlin))
      allocate(ca(nlin))
!     Read the data
      ndata = 0
      do il = 1, nlin
        read(10,'(a)') clin
        if(clin(len_trim(clin)-2:len_trim(clin)) .eq. 'NaN') cycle
        ndata = ndata + 1
        read(clin,*) depth(ndata), age(ndata), dumb, ca(ndata)
      end do
      close(10)

! Calculate 1m averages
! ---------------------
      allocate(depth_avg(1435))
      allocate(age_avg(1435))
      allocate(ca_avg(1435))
      allocate(navg(1435))
      do il = 1, 1435
        depth_avg(il) = 0.5e0 + real(il-1)
      end do
      navg(:) = 0
      age_avg(:) = 0.
      ca_avg(:) = 0.
      do il = 1, ndata
        ca_avg(int(depth(il)+1)) = ca_avg(int(depth(il)+1)) + ca(il)
        age_avg(int(depth(il)+1)) = age_avg(int(depth(il)+1)) + age(il)
        navg(int(depth(il)+1)) = navg(int(depth(il)+1)) + 1
      end do
      do il = 1, 1435
        if(navg(il) .le. 0) cycle
        age_avg(il) = age_avg(il)/real(navg(il))
        ca_avg(il) = ca_avg(il)/real(navg(il))
      end do

! Write results
! -------------
      open(11, file='taldice2013ca-na.d')
      do il = 1, ndata
        write(11,*) depth(il), age(il), ca(il)
      end do
      close(11)

      open(11, file='taldice2013ca-na-avg.d')
      do il = 1, 1435
        if(navg(il) .le. 0) cycle
        write(11,*) depth_avg(il), age_avg(il), ca_avg(il)
      end do
      close(11)

! End program
! -----------
      end
