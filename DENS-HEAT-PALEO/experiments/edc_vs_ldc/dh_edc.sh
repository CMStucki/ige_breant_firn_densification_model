echo "Compilation"

#Compilation
# ----------
gfortran ../../dens-heat-2016-breant.f ../../herron-langway-subrou.f ../../pimienta-barnola-subrou.f #pour 3 énergies d'activation pour le firn selon la température, définies par Bréant + dust.

# Dome C
# ------
echo "Running the executable"
./a.out << END
'formatted_EDC_input.r' # 'input_edc/dome_c_AICC2023.r'
802723.0  #798460.0  #807930.0  # Start date # ATTENTION A BIEN METTRE UN .0 A LA FIN 
355.0     # End date (must correspond to the input file 1st line)
-54.8     # Surface temperature
3273. # 3273. (real value) # 3310. (breant value)    # Ice thickness
5.        # Ice sheet shape factor
0.0006      # Basal vertical velocity
10.      # Basal temperature (re-calculated if > 0)
0.350     # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.03      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'../../depth_out_grid.r'  # Output depths for gas ages
END
mkdir -p output_edc/
mv input_diag.r output_edc/
mv dens_ini.r output_edc/
mv heat_param.r output_edc/
mv temp_ice.r output_edc/
mv dens_final.r output_edc/
mv dens_thresh.r output_edc/
mv cod_thresh.r output_edc/
mv lid_thresh.r output_edc/
mv isot_inert.r output_edc/
mv isot_diag.r output_edc/
mv inp_temp_test.r output_edc/
mv dens_tempice_18000.r output_edc/
mv log.r output_edc/
mv multi_site.r output_edc/

# Clean
# -----
rm a.out
echo "Done"