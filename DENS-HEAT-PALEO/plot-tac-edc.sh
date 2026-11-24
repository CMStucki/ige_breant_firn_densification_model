# Compilation
# -----------
ncargf90 -o colorgraph.out ../DESSIN/colorgraph-band.f
gfortran -Ofast -o concat-ps.out ../DESSIN/concat-ps-final-band.f90

./colorgraph.out << END
1
'REPONSE/rep-tac-edc'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
3
3
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-tac-edc.pdf

# Clean
# -----
rm colorgraph.out concat-ps.out gmeta file*.ps fort.9* concat-ps.ps reponse

