! ----------------------------------------------------------------------
! Read Fischer et al., EPSL, 2007 nss-Ca++ data and convert back to Ca++
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: nlin, nhead, ndata, il
      real, dimension(:), allocatable:: depth, age, ss_na, nss_ca, ca
      character(len=80):: file_inp, clin

! Load input data
! ---------------
      print*,'Data file name ?'
      read*, file_inp
      print*,'Number of header lines ?'
      read*, nhead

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
      allocate(ss_na(nlin))
      allocate(nss_ca(nlin))
!     Read the data
      ndata = 0
      do il = 1, nlin
        read(10,'(a)') clin
        if(len_trim(clin) .le. 20) cycle
        ndata = ndata + 1
        read(clin,*) depth(ndata), age(ndata), ss_na(ndata),
     -               nss_ca(ndata)
      end do
      close(10)

! Re-calculate total calcium
! --------------------------
      allocate(ca(ndata))
      do il = 1, ndata
        ca(il) = nss_ca(il) + 0.038e0*ss_na(il)
      end do

! Write results
! -------------
      open(11, file='read-ca-fischer.r')
      do il = 1, ndata
        write(11,*) depth(il), age(il), ca(il)
      end do
      close(11)

! End program
! -----------
      end
