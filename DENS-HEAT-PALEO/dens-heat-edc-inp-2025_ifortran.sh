#Compilation
# -----------
ifort -heap-arrays dens-heat-2016-inso-v3.f herron-langway-subrou.f pimienta-barnola-subrou.f

# Dome C (H=3310, temper-edc)
# ------
./a.out << END
'INPUT-AICC-2023/dome_c_AICC_2023_inso.r'
798460.00 # Start date
346.0     #-55.0     # End date
-54.8     # Surface temperature
3310.     # Ice thickness
5.        # Ice sheet shape factor
0.00      # Basal vertical velocity
+10.      # Basal temperature (re-calculated if > 0)
0.304     # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.03      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-TDENS/prof-gaz-edc-1m'  # Output depths for gas ages
END
mv input_diag.txt RESU/dome_c_input_diag.txt
mv dens_ini.txt RESU/dome_c_dens_ini.txt
mv heat_param.txt RESU/dome_c_heat_param.txt
mv temp_ice.txt RESU/dome_c_temp_ice.txt
mv dens_final.txt RESU/dome_c_dens_final.txt
mv dens_thresh.txt RESU/dome_c_dens_thresh.txt
mv cod_thresh.txt RESU/dome_c_cod_thresh.txt
mv lid_thresh.txt RESU/dome_c_lid_thresh.txt
mv isot_inert.txt RESU/dome_c_isot_inert.txt
mv isot_diag.txt RESU/dome_c_isot_diag.txt
mv inp_temp_test.txt RESU/dome_c_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/dome_c_dens_tempice_18000.txt

# Clean
# -----
rm a.out
