! ----------------------------------------------------------------------
! Calculate 15N excess from 15Ntotal and 40Artotal in GISP2 files
! ----------------------------------------------------------------------

! Read input file
! ---------------
      real:: data_out(20)
      character(len=160):: file_inp

! Load input data
! ---------------
      print*,'Input file name ?'
      read*,file_inp
      print*,'Total number of columns ?'
      read*, ncol
      print*,'Column numbers for depth, 15N, 40Ar/4 ?'
      read*, icol1, icol2, icol3

! Calculate 15N excess
! --------------------
      open(10, file=file_inp)
      open(11, file='calc-15N-excess.r')
      do
        read(10,*,err=100,end=100) (data_out(i), i=1,ncol)
        excess = data_out(icol2) - data_out(icol3)
        write(11,*) data_out(icol1), data_out(icol2), data_out(icol3),
     -              excess
      end do
 100  close(10)
      close(11)

! End program
! -----------
      end
