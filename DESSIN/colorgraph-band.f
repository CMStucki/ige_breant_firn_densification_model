!     autograph.f, mars 1993


!           ****************************************
!           *      PLOT XY AVEC NCAR GRAPHICS      *
!           *       programme semi interactif      *
!           *contient des ameliorations de pat-xy.f*
!           ****************************************
!
!
!
!------------------------------------------------------------------------------
! chercher :
! --------
! log          -  pour dessin log ou semi log
! cz           -  pour legende a cote de chaque point de donnee
! inversion    -  pour inversion du sens des axes
! operation    -  pour operation sur les donnees
! commentaires -  pour ecriture de commentaires dans la fenetre de grille
!------------------------------------------------------------------------------


!   declarations
!   ------------
      integer nlin,ke
      real x(1000000),y(10000000),a(10000000,20)
      real ysav(10000000), xhor(10000000), xbar(2), ybar(2)
      character dfich*160,dpara*160,titre*40
      character left*30,right*30,bottom*30,top*30
      character AGDSHN*16,dshp(4)*8
      character ch(10)
      character fich*80
      integer ht(10)
!     cz : legende a cote de chaque point de donnee
!     character cz(20)*8

!   utilisation de caracteres de meilleure qualite
!   ----------------------------------------------
      common/purser/mode
      mode=1

!   restauration des valeurs par defaut de AUTOGRAPH
!   ------------------------------------------------
!     fich='../ftn99'
!     open(99,file=fich,form='unformatted')
!     call agrstr(99)
!     close(99)

!   initialisations
!   ---------------
      ysav(:) = 0.
      xhor(:) = 0.
      y(:) = 0.
      icadre=1
      call opngks
!     define the background color as white
      call gscr(1,0,1.,1.,1.)
!     define the foreground color as black
      call gscr(1,1,0.,0.,0.)          ! Couleur N°1 noir
!     define other colors (violet, turquoise, red, green, pink, blue, yellow)
!     call gscr(1,2,.937,0.518,.937)   ! Couleur N°2 violet
      call gscr(1,2,.627,0.128,.960)   ! Couleur N°2 violet
!     call gscr(1,3,1.00,0.90,0.00)    ! Couleur N°3 orange
      call gscr(1,3,1.00,0.66,0.00)    ! Couleur N°3 orange
      call gscr(1,4,0.,1.,1.)          ! Couleur N°4 turquoise
      call gscr(1,5,0.,1.,0.)          ! Couleur N°5 vert
!     call gscr(1,6,1.,.71,0.77)       ! Couleur N°6 rose
      call gscr(1,6,1.,.42,0.72)       ! Couleur N°6 rose
!     call gscr(1,7,1.,1.,0.5)         ! Couleur N°7 jaune
      call gscr(1,7,1.,1.,0.0)         ! Couleur N°7 jaune
!     call gscr(1,8,0.,0.7,0.9)        ! Couleur N°8 bleu
      call gscr(1,8,0.,0.,0.95)        ! Couleur N°8 bleu
!     call gscr(1,9,0.9,0.,0.4)        ! Couleur N°9 rouge
      call gscr(1,9,0.9,0.,0.0)        ! Couleur N°9 rouge
!     call gscr(1,10,0.8,0.8,0.8)      ! Gris trop clair
      call gscr(1,10,0.7,0.7,0.7)      ! Couleur N°10 gris
      call gscr(1,11,0.55,0.28,0.08)   ! Couleur N°11 marron


!   changement de l'epaisseur de trait
!   ----------------------------------
!     call setusv('LW',3000)
      call gslwsc(5.)

!   changement de la taille des polymarkers
!   ---------------------------------------
      call gsmksc(1.)

!   changement de police GKS
!   ------------------------
      call gstxfp(-12,2)

!   changement de la taille des chiffres le long des axes
!   -----------------------------------------------------
!     call agsetf('AXIS/BOTTOM/NUMERIC/WIDTH/MANTISSA.',.02)
!     call agsetf('AXIS/BOTTOM/NUMERIC/WIDTH/EXPONENT.',.013)
!     call agsetf('AXIS/TOP/NUMERIC/WIDTH/MANTISSA.',.02)
!     call agsetf('AXIS/TOP/NUMERIC/WIDTH/EXPONENT.',.013)
!     call agsetf('AXIS/LEFT/NUMERIC/WIDTH/MANTISSA.',.02)
!     call agsetf('AXIS/LEFT/NUMERIC/WIDTH/EXPONENT.',.013)
!     call agsetf('AXIS/RIGHT/NUMERIC/WIDTH/MANTISSA.',.02)
!     call agsetf('AXIS/RIGHT/NUMERIC/WIDTH/EXPONENT.',.013)
      call agsetf('AXIS/BOTTOM/NUMERIC/WIDTH/MANTISSA.',.04)
      call agsetf('AXIS/BOTTOM/NUMERIC/WIDTH/EXPONENT.',.02)
      call agsetf('AXIS/TOP/NUMERIC/WIDTH/MANTISSA.',.04)
      call agsetf('AXIS/TOP/NUMERIC/WIDTH/EXPONENT.',.02)
      call agsetf('AXIS/LEFT/NUMERIC/WIDTH/MANTISSA.',.04)
      call agsetf('AXIS/LEFT/NUMERIC/WIDTH/EXPONENT.',.02)
      call agsetf('AXIS/RIGHT/NUMERIC/WIDTH/MANTISSA.',.04)
      call agsetf('AXIS/RIGHT/NUMERIC/WIDTH/EXPONENT.',.02)

!   changement de la taille des legendes
!   ------------------------------------
!   doit se faire apres la definition des lignes -> voir plus loin
!     call agsetf('LINE/DEFINITION/CHARACTER.',.03)

!   entree des parametres du programme
!   ----------------------------------
      print*,'PLOT XY AVEC NCAR GRAPHICS, mars 1993'
      print*,'programme semi interactif'
      print*,'certaines possibilites d''entrees de parametres'
      print*,'au clavier sont mises en commentaire'
      print*,'d''autres parametres peuvent etre modifies'
      print*,'dans le programme'
      print*,''
      print*,''
      print*,''
      print*,'entree des parametres du programme'
      print*,'au clavier   -> taper 0'
      print*,'dans fichier -> taper 1'
      print*,' '
      read*,iii
      if(iii.eq.0)then
        ke=5
      else if(iii.eq.1)then
        ke=7
        print*,'nom du fichier parametres'
        print*,' '
        read(5,*) dpara
        open(7,file=dpara)
      end if

!   DEFINITION DES FENETRES
!   ***********************

!   place occupee par l'ensemble du graphique
!   -----------------------------------------
!   (y compris les legendes) sur le support (ecran, papier ...)
!   par defaut, le dessin occupe tout le support
!
!   Remarque : NCAR graphics cree des dessins dont la taille n'excede
!   pas le carre dont l'arete est egale au plus petit cote du support
!   (feuille ...). Pour contourner la difficulte, creer un fichier 
!   postscript et le modifier a la main :
!   remplacer la ligne No15 (qui fait partie de l'entete du GRAPHCAP ps.mono):
!     .125 .125 s
!   par :
!     /T /translate load def
!     .175 .175 s
!     -400 -800 T
!   la 1ere de ces trois lignes definit la commande T; a la 2eme ligne la 
!   commande s (scale) definit les facteurs d'agrandissement; a la 3eme ligne
!   la commande T permet de recentrer le dessin
!     
      call agsetf('GRAPH/LEFT.',0.)
      call agsetf('GRAPH/RIGHT.',1.)
      call agsetf('GRAPH/BOTTOM.',0.)
      call agsetf('GRAPH/TOP.',0.8)

!   place occupee par le dessin proprement dit
!   ------------------------------------------
!   (par defaut, zone situee entre les axes)
      call agsetf('GRID/LEFT.',.15)
      call agsetf('GRID/RIGHT.',.85)
!     call agsetf('GRID/BOTTOM.',.15)
      call agsetf('GRID/BOTTOM.',.45)
      call agsetf('GRID/TOP.',.7)
      call agsetf('GRID/SHAPE.',0.)
!     'grid/shape'=0. => the grid window is centered and 
!                        made as large as possible

!   parametre 'window'
!   -----------------
!   0 -> les portions de la courbe sortant de la fenetre de grille sont tracees
!   1 -> les portions de la courbe sortant de la fenetre de grille sont omises
      call agsetf('WINDOW.',0.)



!   sauvegarde des parametres AUTOGRAPH pour trace d'autres dessins
!   ---------------------------------------------------------------
      call agsave(97)
      close(97)

!   Etiquette de retour pour un 2eme dessin (sur une nouvelle page)
!   ---------------------------------------
 110  continue

!   restauration des valeurs de AUTOGRAPH pour tracer d'autres dessins
!   ------------------------------------------------------------------
      call agrstr(97)
      close(97)

!   titre du dessin
!   ---------------
      if(ke.eq.5)then
        print*,'titre du dessin'
        print*,' n       -> pas de titre'
        print*,' ''texte$''  -> entree du titre suivi de $'
        print*,' '
      end if
      read(ke,*) titre
      open(9,file='reponse')
      write(9,*) '''',titre,'''','                   titre du dessin'
      if(titre.ne.'n')then
!       'LABEL/CONTROL'=2 autorise l'ecriture de labels
!       et specifie que les labels peuvent etre reduits
!       en cas de problemes de surimpression
        call agsetf('LABEL/CONTROL.',2.)
!       'LABEL/NAME'=T utilise un label predefini situe au dessus
!       de la fenetre de grille
        call agsetc('LABEL/NAME.','T')
!       ecriture de deux lignes vides pour ecarter le titre de
!       l'axe haut
        call agseti('LINE/NUMBER.',200)
        call agsetc('LINE/TEXTE.',' ')
!       call agseti('LINE/NUMBER.',300)
!       call agsetc('LINE/TEXTE.',' ')
!       'LINE/NUMBER'=300 specifie que le label sera ecrit
!       au dessus de la ligne de base
!       call agseti('LINE/NUMBER.',400)
        call agseti('LINE/NUMBER.',300)
!       call agsetf('LINE/DEFINITION/CHARACTER.',.03)
!       call agsetf('LINE/DEFINITION/CHARACTER.',.035)
        call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!       entree du texte du label
        call agsetc('LINE/TEXTE.',titre)
      end if

!   sauvegarde des parametres AUTOGRAPH pour trace d'autres courbes
!   ---------------------------------------------------------------
      call agsave(98)
      close(98)

!   retour de boucle pour tracer plusieurs courbes
!   ----------------------------------------------
 100  continue

!   LECTURE DES DONNEES
!   *******************

!   entree du nom de fichier
!   ------------------------
      if(ke.eq.5)then
        print*,'nom du fichier de donnees'
        print*,' '
      end if
      read(ke,*) dfich
      open(8,file=dfich)
      write(9,*) '''',dfich,'''','nom du fichier de donnees'

!   entree du nombre de couples (x,y)
!   ---------------------------------
      if(ke.eq.5)then
        print*,'nombre de donnees dans le fichier'
        print*,'0     -> dans le fichier'
        print*,'-1    -> calculer       '
        print*,'sinon -> nombre de donnees'
        print*,' '
      end if
      read(ke,*) nlin_rd
      write(9,*) nlin_rd,'                   nombre de donnees'
      nlin = nlin_rd
      if(nlin_rd.eq.0) read(8,*)nlin
      if(nlin_rd.eq.-1) then
        nlin = 0
        do
          read(8,*,end=222)
          nlin = nlin + 1
        end do
 222    continue
        rewind(8)
      end if
      if(nlin.gt.1000000)print*,'trop de lignes dans le fichier'

!   position des colonnes x et y
!   ----------------------------
      if(ke.eq.5)then
        print*,'numeros de colonnes X,Y'
        print*,' '
      end if
      read(ke,*) icolx,icoly
      write(9,*) icolx,icoly,'                 numeros de colonnes X,Y'
      icolma=max(icolx,icoly)
      if(icolma.gt.20) print*,'trop de colonnes dans le fichier'

!   lecture des donnees
!   -------------------
      ysav(:) = y(:)
      itest_hor = 0
      do i=1,nlin
        read(8,*,err=999,end=999)(a(i,jcol),jcol=1,icolma+1)
      end do
      itest_hor = 1
 999  rewind(8)
      if(nlin_rd .eq. 0) read(8,*)
      do i=1,nlin
!       cz : legende a cote de chaque point de donnee
!       read(8,*)(a(i,jcol),jcol=1,7),cz(i)
        if(itest_hor .eq. 1) then
          read(8,*)(a(i,jcol),jcol=1,icolma+1)
        else
          read(8,*)(a(i,jcol),jcol=1,icolma)
        end if
        x(i)=a(i,icolx)
        y(i)=a(i,icoly)
        if(itest_hor .eq. 1) xhor(i)=a(i,icolx+1)
      end do
      close(8)

!   choix de retracer ou non les axes
!   ---------------------------------
      if(icadre.eq.0) then
        if(ke.eq.5)then
          print*,'definition de nouveaux axes ?'
          print*,'0 -> non'
          print*,'1 -> oui'
          print*,' '
        end if
        read(ke,*)icadre
        write(9,*) icadre,'                   nouveaux axes'
      end if

!   restauration des valeurs de AUTOGRAPH pour tracer d'autres courbes
!   ------------------------------------------------------------------
      if(icadre.eq.1)then
        call agrstr(98)
        close(98)
      end if


!   OPERATIONS SUR LES DONNEES
!   **************************
!     if(ke.eq.5)then
!       print*,' operation sur les donnees'
!       print*,' 0 -> rien'
!       print*,' 1 -> multiplication'
!       print*,' 2 -> addition'
!       print*,' 3 -> addition + multiplication'
!       print*,' '
!     end if
!     read(ke,*) nop
!     write(9,*) nop,'                   operation sur les donnees'
!     if (nop.eq.0) go to 310
!     if ((nop.eq.1).or.(nop.eq.3)) then

!       if(ke.eq.5)then
!         print*,'coefficient multiplicateur x,y'
!         print*,' '
!       end if
!       read(ke,*)coefx,coefy
!       write(9,*)coefx,coefy,'             coefficient multiplicateur'
!       addx=0.
!       addy=0.

!     else if ((nop.eq.2).or.(nop.eq.3)) then
!       if(ke.eq.5)then
!         print*,'terme additif x,y'
!         print*,' '
!       end if
!       read(ke,*)addx,addy
!       write(9,*)addx,addy,'             terme additif'

!       if (nop.eq.2) then
!         coefx=1
!         coefy=1
!       endif

!     endif

!     do 300 i=1,nlin
!     x(i)=(x(i)+addx)*coefx
!     y(i)=(y(i)+addy)*coefy
!300  continue
!310  continue

!   DEFINITION DES AXES
!   *******************

!   aller a la suite si les axes ne doivent pas etre retraces
!   ---------------------------------------------------------
      if(icadre.eq.0) go to 360

!   recherche du minimum et du maximum des donnees en x et y
!   --------------------------------------------------------
      xmin=x(1)
      xmax=x(1)
      ymin=y(1)
      ymax=y(1)

      do i=1,nlin
        xmin=min(x(i),xmin)
        xmax=max(x(i),xmax)
        ymin=min(y(i),ymin)
        ymax=max(y(i),ymax)
      end do

!   inversion eventuelle du sens des axes
!   -------------------------------------
!     if(ke.eq.5)then
!       print*,'inversion du sens de l''axe des abcisses ?'
!       print*,'0 -> valeurs croissantes de gauche a droite'
!       print*,'1 -> valeurs croissantes de droite a gauche'
!       print*,' '
!     end if
!     read(ke,*) iii
!     write(9,*) iii,'                   inversion du sens de l''axe x'
!     call agseti('X/ORDER.',iii)

!     if(ke.eq.5)then
!       print*,'inversion du sens de l''axe des ordonnees ?'
!       print*,'0 -> valeurs croissantes de gauche a droite'
!       print*,'1 -> valeurs croissantes de droite a gauche'
!       print*,' '
!     end if
!     read(ke,*) iii
!     write(9,*) iii,'                   inversion du sens de l''axe y'
!     call agseti('Y/ORDER.',iii)

!   echelle logarithmique pour l'axe des abcisses
!   ---------------------------------------------
!   toutes les donnees doivent etre strictement positives
!     call agsetf('X/LOGARITHMIC.',1.)

!   echelle logarithmique pour l'axe des ordonnees
!   ----------------------------------------------
!   toutes les donnees doivent etre strictement positives
!     call agsetf('Y/LOGARITHMIC.',1.)

!   tracer x en fonction de y
!   -------------------------
!     call agsetf('INVERT.',1.)

!   trace du cadre : 'AXIS/s/LINE.'
!   -------------------------------
!   0 -> trace du cadre
!   1 -> suppression du cadre
      call agsetf('AXIS/LEFT/LINE.',0.)
      call agsetf('AXIS/RIGHT/LINE.',0.)
      call agsetf('AXIS/BOTTOM/LINE.',0.)
      call agsetf('AXIS/TOP/LINE.',0.)
      if(ke.eq.5)then
        print*,'par defaut, les echelles numeriques'
        print*,'sont au niveau des grands tirets'
      end if

!   minimum et maximum : axe x
!   --------------------------
      print*,'minimum, maximum des donnees en x'
      print*,xmin,xmax
      print*,' '
      if(ke.eq.5)then
        print*,' donner minimum, maximum de l''axe x'
        print*,' 0,0   -> automatique'
        print*,' autre -> manuel'
        print*,' '
      end if
      read(ke,*)xsmall,xlarge
      write(9,*)xsmall,xlarge,'             min,max de l''axe x'
      if(xsmall.ne.0..or.xlarge.ne.0.) then
        call agsetf('X/NICE.',0.)
        call agsetf('X/MINIMUM.',xsmall)
        call agsetf('X/MAXIMUN.',xlarge)
      else 
        call agsetf('X/MINIMUN.',1.e36)
        call agsetf('X/MAXIMUM.',1.e36)
      end if

!   trace des echelles : axe x
!   --------------------------
!   pour echelles log, remplacer 'AXIS/s/TICKS/MAJOR/SPACING/TYPE.'=1 par 2
      if(ke.eq.5)then
        print*,'axe x, type d''echelles ?'
        print*,'0 -> pas d''echelle'
        print*,'1 -> echelle en bas'
        print*,'2 -> 2 echelles'
        print*,'3 -> echelle en haut'
        print*,' '
      end if
      read(ke,*) iii
      write(9,*) iii,'                   axe x, type d''echelles'
      if(iii.eq.0)then
        call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/BOTTOM/TICKS/MINOR/SPACING.',0.)
        call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/TOP/TICKS/MINOR/SPACING.',0.)
      else
        if(ke.eq.5)then
          print*,'axe x, taille de l''intervalle entre grands tirets ?'
          print*,'(en unite utilisateur)'
          print*,' -1    -> automatique'
          print*,' autre -> manuel'
        end if
        read(ke,*)ppp
        write(9,*) ppp,'                   intervalle grands tirets'     
        if(ke.eq.5)then
          print*,'axe x, nombre de petits tirets entre grands tirets ?'
          print*,' -1    -> automatique'
          print*,' autre -> manuel'
        end if
        read(ke,*)kkk
        write(9,*)kkk,'                   nombre de petits tirets'     
!       legende de l'axe x
        if(ke.eq.5)then
          print*,'legende de l''axe x'
          print*,' n       -> pas de legende'
          print*,' ''texte$''  -> entree de la legende suivi de $'
          print*,' '
        end if
        if(iii.lt.3)then
          read(ke,*) bottom
          write(9,*) '''',bottom,'''','                   legende axe x'
          top='n'
        else if(iii.eq.3)then
          read(ke,*) top
          write(9,*) '''',top,'''','                   legende axe x'
          bottom='n'
        end if
      end if
      if(iii.eq.1) then
        call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/TOP/TICKS/MINOR/SPACING.',0.)
        if(ppp.ne.-1)then
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/BOTTOM/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(bottom.ne.'n')then
!         'LABEL/NAME'=B utilise un label predefini situe au dessous
!         de la fenetre de grille
          call agsetc('LABEL/NAME.','B')
!         'LINE/NUMBER'=-100 specifie que le label sera ecrit
!         au dessous de la ligne de base
          call agseti('LINE/NUMBER.',-100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.035)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',bottom)
        else
          call agsetc('LABEL/NAME.','B')
          call agseti('LINE/NUMBER.',-100)
          call agsetc('LINE/TEXTE.',' ')
        end if
      else if(iii.eq.2) then
        if(ppp.ne.-1)then
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/TOP/TICKS/MAJOR/LENGTH/INWARD.',0.025)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MAJOR/LENGTH/INWARD.',0.025)
          call agsetf('AXIS/TOP/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/BOTTOM/TICKS/MINOR/SPACING.',kkk)
          call agseti('AXIS/TOP/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/LENGTH/INWARD.',0.015)
          call agsetf('AXIS/TOP/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/BOTTOM/TICKS/MINOR/LENGTH/INWARD.',0.015)
          call agsetf('AXIS/TOP/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(bottom.ne.'n')then
!         'LABEL/NAME'=B utilise un label predefini situe au dessous
          call agsetc('LABEL/NAME.','B')
!         'LINE/NUMBER'=-100 specifie que le label sera ecrit
!         au dessous de la ligne de base
          call agseti('LINE/NUMBER.',-100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',bottom)
        end if
      else if(iii.eq.3) then
        call agsetf('AXIS/TOP/NUMERIC/TYPE.',1.e36)
        call agsetf('AXIS/BOTTOM/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/BOTTOM/TICKS/MINOR/SPACING.',0.)
        if(ppp.ne.-1)then
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/TOP/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/TOP/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/TOP/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/TOP/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/TOP/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(top.ne.'n')then
!         'LABEL/NAME'=T utilise un label predefini situe au dessus
!         de la fenetre de grille
          call agsetc('LABEL/NAME.','T')
!         'LINE/NUMBER'=100 specifie que le label sera ecrit
!         au dessus de la ligne de base et au dessous du titre
          call agseti('LINE/NUMBER.',100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',top)
!         supprimer le label par defaut en bas
          call agsetc('LABEL/NAME.','B')
          call agseti('LINE/NUMBER.',-100)
          call agsetc('LINE/TEXTE.',' ')
        end if
      end if


!   minimum et maximum : axe y
!   --------------------------
      print*,'minimum, maximum des donnees en y'
      print*,ymin,ymax
      print*,' '
      if(ke.eq.5)then
        print*,' donner minimum, maximum de l''axe y'
        print*,' 0,0   -> automatique'
        print*,' autre -> manuel'
        print*,' '
      end if
      read(ke,*)ysmall,ylarge
      write(9,*)ysmall,ylarge,'             min,max de l''axe y'
      if(ysmall.ne.0..or.ylarge.ne.0.) then
        call agsetf('Y/NICE.',0.)
        call agsetf('Y/MINIMUM.',ysmall)
        call agsetf('Y/MAXIMUM.',ylarge)
      else 
        call agsetf('Y/MINIMUM.',1.e36)
        call agsetf('Y/MAXIMUM.',1.e36)
      end if

!   trace des echelles : axe y
!   --------------------------
!   pour echelles log, remplacer 'AXIS/s/TICKS/MAJOR/SPACING/TYPE.'=1 par 2
      if(ke.eq.5)then
        print*,'axe y, type d''echelles ?'
        print*,'0 -> pas d''echelle'
        print*,'1 -> echelle en gauche'
        print*,'2 -> 2 echelles'
        print*,'3 -> echelle en droite'
        print*,' '
      end if
      read(ke,*) iii
      write(9,*) iii,'                   axe y, type d''echelles'
      if(iii.eq.0)then
        call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/LEFT/TICKS/MINOR/SPACING.',0.)
        call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/RIGHT/TICKS/MINOR/SPACING.',0.)
      else
        if(ke.eq.5)then
          print*,'axe y, taille de l''intervalle entre grands tirets ?'
          print*,'(en unite utilisateur)'
          print*,' -1    -> automatique'
          print*,' autre -> manuel'
        end if
        read(ke,*)ppp
        write(9,*) ppp,'                   intervalle grands tirets'     
        if(ke.eq.5)then
          print*,'axe y, nombre de petits tirets entre grands tirets ?'
          print*,' -1    -> automatique'
          print*,' autre -> manuel'
        end if
        read(ke,*)kkk
        write(9,*)kkk,'                   nombre de petits tirets'     
!       legende de l'axe y
        if(ke.eq.5)then
          print*,'legende de l''axe y'
          print*,' n       -> pas de legende'
          print*,' ''texte$''  -> entree de la legende suivi de $'
          print*,' '
        end if
        if(iii.lt.3)then
          read(ke,*) left
          write(9,*) '''',left,'''','                   legende axe y'
          right='n'
        else if(iii.eq.3)then
          read(ke,*) right
          write(9,*) '''',right,'''','                   legende axe y'
          left='n'
        end if
      end if
      if(iii.eq.1) then
        call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/RIGHT/TICKS/MINOR/SPACING.',0.)
        if(ppp.ne.-1)then
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/LEFT/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/LEFT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/LEFT/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(left.ne.'n')then
!         'LABEL/NAME'=L utilise un label predefini situe a gauche
!         de la fenetre de grille
          call agsetc('LABEL/NAME.','L')
!         'LINE/NUMBER'=100 specifie que le label sera ecrit
!         a gauche de la ligne de base
          call agseti('LINE/NUMBER.',100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',left)
        else
          call agsetc('LABEL/NAME.','L')
          call agseti('LINE/NUMBER.',100)
          call agsetc('LINE/TEXTE.',' ')
        end if
      else if(iii.eq.2) then
        if(ppp.ne.-1)then
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/LEFT/TICKS/MINOR/SPACING.',kkk)
          call agseti('AXIS/RIGHT/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/LEFT/TICKS/MINOR/LENGTH/INWARD.',0.015)
          call agsetf('AXIS/RIGHT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/LEFT/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/LEFT/TICKS/MINOR/LENGTH/INWARD.',0.015)
          call agsetf('AXIS/RIGHT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(left.ne.'n')then
!         'LABEL/NAME'=L utilise un label predefini situe a gauche
!         de la fenetre de grille
          call agsetc('LABEL/NAME.','L')
!         'LINE/NUMBER'=100 specifie que le label sera ecrit
!         a gauche de la ligne de base
          call agseti('LINE/NUMBER.',100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',left)
        end if
      else if(iii.eq.3) then
        call agsetf('AXIS/RIGHT/NUMERIC/TYPE.',1.e36)
        call agsetf('AXIS/LEFT/TICKS/MAJOR/SPACING/TYPE.',0.)
        call agsetf('AXIS/LEFT/TICKS/MINOR/SPACING.',0.)
        if(ppp.ne.-1)then
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',1.)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/BASE.',ppp)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        else
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/TYPE.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/SPACING/BASE.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MAJOR/LENGTH/INWARD.',0.025)
        end if
        if(kkk.ne.-1)then
          call agseti('AXIS/RIGHT/TICKS/MINOR/SPACING.',kkk)
          call agsetf('AXIS/RIGHT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        else
          call agsetf('AXIS/RIGHT/TICKS/MINOR/SPACING.',1.e36)
          call agsetf('AXIS/RIGHT/TICKS/MINOR/LENGTH/INWARD.',0.015)
        end if
        if(right.ne.'n')then
!         'LABEL/NAME'=R utilise un label predefini situe a droite
!         de la fenetre de grille
          call agsetc('LABEL/NAME.','R')
!         'LINE/NUMBER'=-100 specifie que le label sera ecrit
!         a droite de la ligne de base
          call agseti('LINE/NUMBER.',-100)
!         call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
!         entree du texte du label
          call agsetc('LINE/TEXTE.',right)
!         supprimer le label par defaut a gauche
          call agsetc('LABEL/NAME.','L')
          call agseti('LINE/NUMBER.',100)
!     call agsetf('LINE/DEFINITION/CHARACTER.',.03)
          call agsetf('LINE/DEFINITION/CHARACTER.',.045)
          call agsetc('LINE/TEXTE.',' ')
        end if
      end if

!   calcul des parametres secondaires
!   ---------------------------------
      call agstup(x,1,1,nlin,1,y,1,1,nlin,1)

!   dessin du fond
!   --------------
      call agback

!   fin du trace des axes
!   ---------------------
 360  continue

!   TRACE DES COURBES
!   *****************
!   type de dessin : ligne/nuage
!   ----------------------------
      if(ke.eq.5)then
        print*,'type de dessin'
        print*,' 1 -> ligne'
        print*,' 2 -> nuage'
        print*,' 3 -> barre verticale'
        print*,' 4 -> barre horizontale'
        print*,' '
      end if
      read(ke,*) iii
      write(9,*) iii,'                   ligne ou nuage ou barre'

!   couleur courbe : noir / couleur
!   -------------------------------
      if(ke.eq.5)then
        print*,'couleur courbe'
        print*,' 1 -> noir'
        print*,' 2 -> violet'
        print*,' 3 -> turquoise'
        print*,' 4 -> vert'
        print*,' 5 -> rose'
        print*,' 6 -> rose'
        print*,' '
      end if
      read(ke,*) lll
      write(9,*) lll,'                   couleur'

!   ligne
!   -----
      if(iii.eq.1) then
        call gsplci(lll)
        if(ke.eq.5)then
          print*,'type de ligne'
          print*,' 1 -> continue'
          print*,' 2 -> --  --  '
          print*,' 3 -> - - - - '
          print*,' 4 -> --- - --- -'
          print*,' 5 -> ---    '
          print*,' '
        end if
        read(ke,*) jjj
        write(9,*) jjj,'                   type de ligne'
        dshp(1)='$$$$$$$$'
        dshp(2)='$$''''$$'''''
        dshp(3)='$''$''$''$'''
        dshp(4)='$$$''''$'''''
        call agsetc(AGDSHN(1),dshp(jjj))
        call agcurv(x,1,y,1,nlin,1)
        call gsplci(1)

!   nuage
!   -----
      else if(iii.eq.2) then
        call gstxci(lll)
!       utilisation des polices de caracteres GKS
        if(ke.eq.5)then
          print*,'type de nuage'
          print*,' 1 -> +'
          print*,' 2 -> *'
          print*,' 3 -> triangle'
          print*,' 4 -> o'
          print*,' 5 -> x'
          print*,' '
        end if
        read(ke,*) jjj
        write(9,*) jjj,'                   type de nuage'
        if(jjj.eq.1)call gstxfp(-12,2)
        if(jjj.eq.1)ch(1)='+'
        if(jjj.eq.1)ht(1)=2
        if(jjj.eq.2)call gstxfp(-19,2)
        if(jjj.eq.2)ch(2)='c' 
        if(jjj.eq.2)ht(2)=2
        if(jjj.eq.3)call gstxfp(-19,2)
        if(jjj.eq.3)ch(3)='a' 
        if(jjj.eq.3)ht(3)=2
        if(jjj.eq.4)call gstxfp(-19,2)
        if(jjj.eq.4)ch(4)='y'
        if(jjj.eq.4)ht(4)=0
        if(jjj.eq.5)call gstxfp(-12,2)
        if(jjj.eq.5)ch(5)='x'
        if(jjj.eq.5)ht(5)=0
        if(jjj.eq.6) then
          call setusv('MS',100000)
          call points(x,y,nlin,0,0)
        else
          do i=1,nlin
            call wtstr(x(i),y(i),ch(jjj),ht(jjj),0,0)
          end do
        end if
        call gstxfp(-12,2)
        call gstxci(1)
!   ecriture d'une legende au dessus de chaque point de donnee
!       police gks
!       call gstxfp(-12,2)
!       do i=1,nlin
!         ecriture a 0.001 UU au dessus du point. 
!         0 ->taille de caractere
!         90=angle horiz-direction du texte sens inv. des aiguilles
!         -1 ->centrage sur la gauche du 1er caractere
!         call wtstr(x(i),y(i)+.001,cz(i),0,90,-1)
!       end do

!   utilisation des polymarkers GKS
!   probleme : l'epaisseur de trait n'est pas modifiable
!       if(ke.eq.5)then
!         print*,'type de nuage'
!         print*,' 1 -> .'
!         print*,' 2 -> +'
!         print*,' 3 -> *'
!         print*,' 4 -> o'
!         print*,' 5 -> x'
!         print*,' '
!       end if
!       read(ke,*) jjj
!       write(9,*) jjj,'                   type de nuage'
!       jjj=-1*jjj
!   changer le dernier parametre 0 -> 1 permet de tracer une ligne continue
!   entre les points + les points
!   call points(x,y,nlin,jjj,0)

!   barre verticale
!   ---------------
!   (mean values must be read as the previous data, stored in ysav)
      else if(iii.eq.3) then
        call gsplci(lll)
        if(ke.eq.5)then
          print*,'type de ligne'
          print*,' 1 -> continue'
          print*,' 2 -> --  --  '
          print*,' 3 -> - - - - '
          print*,' 4 -> --- - --- -'
          print*,' 5 -> ---    '
          print*,' '
        end if
        read(ke,*) jjj
        write(9,*) jjj,'                   type de ligne'
        dshp(1)='$$$$$$$$'
        dshp(2)='$$''''$$'''''
        dshp(3)='$''$''$''$'''
        dshp(4)='$$$''''$'''''
        call agsetc(AGDSHN(1),dshp(jjj))
        do ilin = 1, nlin
          xbar(1) = x(ilin)
          xbar(2) = x(ilin)
          ybar(1) = ysav(ilin) - y(ilin)
          ybar(2) = ysav(ilin) + y(ilin)
          call agcurv(xbar,1,ybar,1,2,1)
          xbar(1) = x(ilin)-(x(nlin)-x(1))/200.
          xbar(2) = x(ilin)+(x(nlin)-x(1))/200.
          ybar(1) = ysav(ilin) - y(ilin)
          ybar(2) = ysav(ilin) - y(ilin)
          call agcurv(xbar,1,ybar,1,2,1)
          xbar(1) = x(ilin)-(x(nlin)-x(1))/200.
          xbar(2) = x(ilin)+(x(nlin)-x(1))/200.
          ybar(1) = ysav(ilin) + y(ilin)
          ybar(2) = ysav(ilin) + y(ilin)
          call agcurv(xbar,1,ybar,1,2,1)
        end do
        call gsplci(1)

!   barre horizontale
!   -----------------
!   (assumes line to be plotted is between values in col icolx and icolx+1)
      else if(iii.eq.4) then
        call gsplci(lll)
        if(ke.eq.5)then
          print*,'type de ligne'
          print*,' 1 -> continue'
          print*,' 2 -> --  --  '
          print*,' 3 -> - - - - '
          print*,' 4 -> --- - --- -'
          print*,' 5 -> ---    '
          print*,' '
        end if
        read(ke,*) jjj
        write(9,*) jjj,'                   type de ligne'
        dshp(1)='$$$$$$$$'
        dshp(2)='$$''''$$'''''
        dshp(3)='$''$''$''$'''
        dshp(4)='$$$''''$'''''
        call agsetc(AGDSHN(1),dshp(jjj))
        do ilin = 1, nlin
          xbar(1) = x(ilin)
          xbar(2) = xhor(ilin)
          ybar(1) = y(ilin)
          ybar(2) = y(ilin)
          call agcurv(xbar,1,ybar,1,2,1)
        end do
        call gsplci(1)

      end if

!   FIN DE PROGRAMME
!   ****************
      if(ke.eq.5)then
        print*,'autre courbe ?'
        print*,'0 -> non'
        print*,'1 -> oui'
        print*,' '
      end if
      read(ke,*) iii
      write(9,*) iii,'                   autre courbe'
      if(iii.eq.1)then
        icadre=0
        go to 100
      end if

      if(ke.eq.5)then
        print*,'autre dessin ?'
        print*,'0 -> non'
        print*,'1 -> oui'
        print*,' '
      end if
      read(ke,*) iii
      write(9,*) iii,'                   autre dessin'
      if(iii.eq.1)then
        icadre=1
        call frame
        go to 110
      end if

!   ecriture de commentaires dans la fenetre de grille
!   ----------------------------------------------
!     call gstxfp(-19,2)
!     ch(2)='c' 
!     call wtstr(-44.,.135,ch(2),2,0,-1)
!     call gstxfp(-12,2)
!     call wtstr(-45.,.135,': Martinerie et al. 1992',1,0,-1)
!     call gstxfp(-19,2)
!     ch(4)='y' 
!     call wtstr(-44.,.132,ch(4),0,0,-1)
!     call gstxfp(-12,2)
!     call wtstr(-45.,.132,': new data',1,0,-1)

!   restauration des valeurs par defaut de AUTOGRAPH
!   ------------------------------------------------
!     open(99,file=fich,form='unformatted')
!     call agrstr(99)
!     close(99)

      call clsgks
      stop
      end
