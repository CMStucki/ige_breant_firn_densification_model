echo "Compilation"

#Compilation
# ----------
gfortran ../../dens-heat-2016-breant.f ../../herron-langway-subrou.f ../../pimienta-barnola-subrou.f #pour 3 énergies d'activation pour le firn selon la température, définies par Bréant + dust.

# Little Dome C
# ------
echo "Running the executable"
./a.out << END
'beldc_input.r'
802723.0  #798460.0  #807930.0  # Start date
355.0     # End date (must correspond to the input file 1st line)
-54.8     # Surface temperature
2800. # 2800. (real value) # 2735. (chung et al value)    # Ice thickness
5.        # Ice sheet shape factor
0.00      # Basal vertical velocity
-8.      # Basal temperature (re-calculated if > 0)
0.350     # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.03      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'../../depth_out_grid.r'  # Output depths for gas ages
END
mkdir -p output
mv input_diag.r output/
mv dens_ini.r output/
mv heat_param.r output/
mv temp_ice.r output/
mv dens_final.r output/
mv dens_thresh.r output/
mv cod_thresh.r output/
mv lid_thresh.r output/
mv isot_inert.r output/
mv isot_diag.r output/
mv inp_temp_test.r output/
mv dens_tempice_18000.r output/
mv log.r output/
mv multi_site.r output/

# Clean
# -----
rm a.out
echo "Done"
