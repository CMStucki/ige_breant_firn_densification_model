# Plot results
# ------------
ncargf90 -o colorgraph.out ../../DESSIN/colorgraph.f
ifort -o concat-ps.out ../../DESSIN/concat-ps-final.f90

./colorgraph.out << END
1
'REPONSE/rep-data-calcium-holo'
END
ctrans -d ps.color gmeta > file.ps
./concat-ps.out << END
6
6
file.ps
0
END
ps2epsi concat-ps.ps PLOT/plot-data-calcium-holo.eps

./colorgraph.out << END
1
'REPONSE/rep-data-calcium'
END
ctrans -d ps.color gmeta > file.ps
./concat-ps.out << END
6
6
file.ps
0
END
ps2epsi concat-ps.ps PLOT/plot-data-calcium.eps

# Clean
# -----
rm *.out reponse gmeta file*.ps fort.9* concat-ps.ps

