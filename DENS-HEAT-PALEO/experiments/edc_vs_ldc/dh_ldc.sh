echo "Compilation"

#Compilation
# ----------
gfortran ../../dens-heat-2016-breant.f ../../herron-langway-subrou.f ../../pimienta-barnola-subrou.f #pour 3 énergies d'activation pour le firn selon la température, définies par Bréant + dust.

# Little Dome C
# ------
echo "Running the executable"
./a.out << END
'formatted_LDC_input.r'
802723.0  #798460.0  #807930.0  # Start date # ATTENTION A BIEN METTRE UN .0 A LA FIN 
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
mkdir -p output_ldc
mv input_diag.r output_ldc/
mv dens_ini.r output_ldc/
mv heat_param.r output_ldc/
mv temp_ice.r output_ldc/
mv dens_final.r output_ldc/
mv dens_thresh.r output_ldc/
mv cod_thresh.r output_ldc/
mv lid_thresh.r output_ldc/
mv isot_inert.r output_ldc/
mv isot_diag.r output_ldc/
mv inp_temp_test.r output_ldc/
mv dens_tempice_18000.r output_ldc/
mv log.r output_ldc/
mv multi_site.r output_ldc/

# Clean
# -----
rm a.out
echo "Done"