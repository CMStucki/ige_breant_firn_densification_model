# Plot results
# ------------
ncargf90 -o colorgraph.out ../DESSIN/colorgraph.f
ifort -o concat-ps.out ../DESSIN/concat-ps-final.f90

./colorgraph.out << END
1
'REPONSE/rep-steady-dens-article-2020'
END
ctrans -d ps.color gmeta > file.ps
./concat-ps.out << END
6
6
file.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-steady-dens-article.pdf

./colorgraph.out << END
1
'REPONSE/rep-steady-dens-article-nothresh'
END
ctrans -d ps.color gmeta > file.ps
./concat-ps.out << END
6
6
file.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-steady-dens-article-nothresh.pdf

./colorgraph.out << END
1
'REPONSE/rep-steady-dens-newsites'
END
ctrans -d ps.color gmeta > file.ps
./concat-ps.out << END
6
6
file.ps
0
END
ps2pdf concat-ps.ps PLOT/plot-steady-dens-newsites.pdf

# Clean
# -----
rm colorgraph.out concat-ps.out reponse gmeta file*.ps fort.9* concat-ps.ps
