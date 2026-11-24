! ----------------------------------------------------------------------
! Read Sierstad et al., 2014 NGRIP Ca data
! ----------------------------------------
! WARNING: "double lines" data structure (concentrations in step changes
!          at both ends of averaging interval)
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: nlin, ndata, il
      real, dimension(:), allocatable:: depth, age, ca
      character(len=80):: file_inp

! Initializations
! ---------------
      file_inp ='gicc05-calcium-20yr-2014.txt'

! Read input file
! ---------------
      open(10, file=file_inp)
!     Calculate total number of data lines in input file
      nlin = 0
      do
        read(10,*, end=100)
        nlin = nlin + 1
      end do
!     Go back to first data line
 100  rewind(10)
!     Allocate input variables
      allocate(depth(nlin))
      allocate(age(nlin))
      allocate(ca(nlin))
!     Read the data
      ndata = 1
      read(10,*) depth(ndata), age(ndata), ca(ndata)
      do il = 2, nlin
        ndata = ndata + 1
        read(10,*) depth(ndata), age(ndata), ca(ndata)
        if(depth(ndata) .eq. depth(ndata-1)) ndata = ndata - 1
      end do
      close(10)

! Shift ages by 10 years
! ----------------------
! WARNING: equivalent shift in depth ignored
      do il = 1, ndata
        age(il) = age(il)-10.e0
      end do

! Write results
! -------------
      open(11, file='gicc05-calcium-20yr-2014.d')
      do il = 1, ndata
        write(11,*) depth(il), age(il), ca(il)
      end do
      close(11)

! End program
! -----------
      end
