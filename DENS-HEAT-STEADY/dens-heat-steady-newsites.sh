# Compilation
# -----------
#gfortran -Ofast dens-heat-2016-goujon.f herron-langway-subrou.f  pimienta-barnola-subrou.f  # run Goujon version of the model
gfortran -Ofast dens-heat-2016-dust.f herron-langway-subrou.f  pimienta-barnola-subrou.f # run Breant version of the model
#gfortran -Ofast dens-heat-2016-nodust.f herron-langway-subrou.f  pimienta-barnola-subrou.f # run Breant version of the model, no dust

# compile with intel fortran
#ifort -heap-arrays dens-heat-2016-goujon.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Goujon version of the model
#ifort -heap-arrays dens-heat-2016-dust.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Breant version of the model
#ifort -heap-arrays dens-heat-2016-nodust.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Breant version of the model, no dust

# LOCK-IN
# Fit : meilleur estimation avec données terrain + pycnométrie + AWI
#       (nom original dens_lockin_awi_pycno_conv.d)
# Reference for site characteristics: Fourteau, K. et al. Multi-tracer study
# of gas trapping in an East Antarctic ice core, The Cryosphere, 13, 3383–3403, 
# https://doi.org/10.5194/tc-13-3383-2019, 2019. 
./a.out << END
'INPUT-STEADY/lockin-steady'
10000.0   # Start date
00.0      # End date
-53.15    # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0390    # Basal vertical velocity
-53.15    # Basal temperature (re-calculated if > 0)
0.3876    # Surface density (g/cm3)
0.56      # Critical density (relative to ice) NOT ADJUSTED
0.645     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/lockin_dens_ini.r
mv dens_final.r RESU/lockin_dens_final.r
mv lid_thresh.r RESU/lockin_lid_thresh.r
mv log.r RESU/lockin_log.r

# EGRIP (2020, added)
# Données et fit probablement pas à jour, voir :
# https://doi.pangaea.de/10.1594/PANGAEA.962758
# Le fit des données tracé est le fit officiel de Sune Rasmussen (2020)
# Reference for site characteristics :
# Westhoff, et al. Combining traditional and novel techniques to increase our 
# understanding of the lock-in depth of atmospheric gases in polar ice cores – 
# results from the EastGRIP region, The Cryosphere, 18, 4379–4397, 
# https://doi.org/10.5194/tc-18-4379-2024, 2024
./a.out << END
'INPUT-STEADY/egrip-steady'
10000.0   # Start date
0.00      # End date
-32.3     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.1086    # Basal vertical velocity
-32.3     # Basal temperature (re-calculated if > 0)
0.3266    # Surface density (g/cm3)
0.560     # Critical density (relative to ice)  NOT ADJUSTED
0.720     # Atmospheric pressure (bar)
0.        # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/egrip_dens_ini.r
mv dens_final.r RESU/egrip_dens_final.r
mv lid_thresh.r RESU/egrip_lid_thresh.r
mv log.r RESU/egrip_log.r

# LDC (Little Dome C)
# -------------------
# Les données densité sont celles de la carotte LDC-ICORDA (mesures terrain)
./a.out << END
'INPUT-STEADY/ldc-steady'
10000.0   # Start date
00.0      # End date
-55.      # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0244    # Basal vertical velocity
-55.      # Basal temperature (re-calculated if > 0)
0.3075    # Surface density (g/cm3)
0.56      # Critical density (relative to ice) NOT ADJUSTED
0.645     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/ldc_dens_ini.r
mv dens_final.r RESU/ldc_dens_final.r
mv lid_thresh.r RESU/ldc_lid_thresh.r
mv log.r RESU/ldc_log.r

# Clean
# -----
rm -f *.out
rm -f cod_thresh.r dens_thresh.r heat_param.r inp_temp_test.r input_diag.r
rm -f isot_diag.r isot_inert.r lid_thresh.r temp_ice.r multi_site.r log.r
