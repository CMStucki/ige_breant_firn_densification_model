! ----------------------------------------------------------------------
! Read TALDICE Ca++ concentrations from Schupbach et al., CP, 2013
! Eliminate NaN lines and calculate 1m averages
! ----------------------------------------------------------------------

! Declarations
! ------------
      implicit none
      integer:: nlin, nhead, ndata, il, navg, iil
      real:: dumb
      real, dimension(:), allocatable:: depth, age, isot, ca
      character(len=80):: file_inp, clin

! Initializations
! ---------------
      file_inp ='gicc05-calcium-20yr.txt'
      nhead = 199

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
      allocate(isot(nlin))
      allocate(ca(nlin))
!     Read the data
      ndata = 0
      do il = 1, nlin
        ndata = ndata + 1
        read(10,*) age(ndata), dumb, depth(ndata), isot(ndata),ca(ndata)
        write(clin,*) ca(ndata)
        if(clin(len_trim(clin)-2:len_trim(clin)) .eq. 'NaN') 
     -    ndata = ndata - 1
      end do
      close(10)

! Write results
! -------------
      open(11, file='gicc05-calcium-20yr.d')
      do il = 1, ndata
        write(11,*) depth(il), age(il), isot(il), ca(il)
      end do
      close(11)

! End program
! -----------
      end
