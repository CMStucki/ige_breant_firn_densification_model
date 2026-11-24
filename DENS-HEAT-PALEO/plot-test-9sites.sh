# Compilation
# -----------
ncargf90 -o colorgraph.out ../DESSIN/colorgraph.f
gfortran -Ofast -o concat-ps.out ../DESSIN/concat-ps-final.f90

# Plot results
# ------------
./colorgraph.out << END
1
'REPONSE/rep-temp-hole-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-temp-hole-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-vertic-speed-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-vertic-speed-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-dens-final-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-dens-final-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-aircont-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-aircont-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-tempaccu-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-tempaccu-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-dens-thresh-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-dens-thresh-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-isot-inert-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-isot-inert-9sites.pdf

./colorgraph.out << END
1
'REPONSE/rep-isot-inert-9sites-age'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-isot-inert-9sites-age.pdf

./colorgraph.out << END
1
'REPONSE/rep-isot-inert-data-9sites'
END
ctrans -d ps.color gmeta > file1.ps
./concat-ps.out << END
6
6
file1.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-isot-inert-data-9sites.pdf

# Clean
# -----
rm colorgraph.out concat-ps.out gmeta file*.ps fort.9* concat-ps.ps reponse
