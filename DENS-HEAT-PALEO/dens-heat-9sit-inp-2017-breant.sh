#Compilation
# -----------
#ifort -heap-arrays dens-heat-2016-goujon.f herron-langway-subrou.f pimienta-barnola-subrou.f
ifort -heap-arrays dens-heat-2016-breant.f herron-langway-subrou.f pimienta-barnola-subrou.f

# Vostok (H=3740, temper-vos)
# ------
./a.out << END
'INPUT-AICC-2012/vostok_AICC_2012_inso.r'
300000 #399540.0  # Start date
4527.0    # End date
-57.4     # Surface temperature
3740.     # Ice thickness
12.       # Ice sheet shape factor
0.001     # Basal vertical velocity
+10.      # Basal temperature (re-calculated if > 0)
0.3264    # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.632     # Atmospheric pressure (bar)
13.       # Convective zone depth
0         # Convective zone choice
0.01      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-TDENS/prof-gaz-vos-5m'  # Output depths for gas ages
END
mv input_diag.r RESU/vostok_input_diag.r
mv dens_ini.r RESU/vostok_dens_ini.r
mv heat_param.r RESU/vostok_heat_param.r
mv temp_ice.r RESU/vostok_temp_ice.r
mv dens_final.r RESU/vostok_dens_final.r
mv dens_thresh.r RESU/vostok_dens_thresh.r
mv cod_thresh.r RESU/vostok_cod_thresh.r
mv lid_thresh.r RESU/vostok_lid_thresh.r
mv isot_inert.r RESU/vostok_isot_inert.r
mv isot_diag.r RESU/vostok_isot_diag.r
mv inp_temp_test.r RESU/vostok_inp_temp_test.r
mv dens_tempice_18000.r RESU/vostok_dens_tempice_18000.r

# Dome C (H=3310, temper-edc)
# ------
./a.out << END
'INPUT-AICC-2012/dome_c_AICC_2012_inso.r'
300000 #798460.0  #807930.0  # Start date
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
mv input_diag.r RESU/dome_c_input_diag.r
mv dens_ini.r RESU/dome_c_dens_ini.r
mv heat_param.r RESU/dome_c_heat_param.r
mv temp_ice.r RESU/dome_c_temp_ice.r
mv dens_final.r RESU/dome_c_dens_final.r
mv dens_thresh.r RESU/dome_c_dens_thresh.r
mv cod_thresh.r RESU/dome_c_cod_thresh.r
mv lid_thresh.r RESU/dome_c_lid_thresh.r
mv isot_inert.r RESU/dome_c_isot_inert.r
mv isot_diag.r RESU/dome_c_isot_diag.r
mv inp_temp_test.r RESU/dome_c_inp_temp_test.r
mv dens_tempice_18000.r RESU/dome_c_dens_tempice_18000.r

# EPICA DML (H=2760, temper-edml)
# ---------
./a.out << END
'INPUT-AICC-2012/edml_AICC_2012_inso.r'
143690.0  #143680.0  # Start date
1214.0    #70.0     # End date
-44.2     # Surface temperature
2760.     # Ice thickness
5.        # Ice sheet shape factor
0.00      # Basal vertical velocity
+10.      # Basal temperature (re-calculated if > 0)
0.3117    # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.03      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-TDENS/prof-gaz-edml-1m'  # Output depths for gas ages
END
mv input_diag.r RESU/edml_input_diag.r
mv dens_ini.r RESU/edml_dens_ini.r
mv heat_param.r RESU/edml_heat_param.r
mv temp_ice.r RESU/edml_temp_ice.r
mv dens_final.r RESU/edml_dens_final.r
mv dens_thresh.r RESU/edml_dens_thresh.r
mv cod_thresh.r RESU/edml_cod_thresh.r
mv lid_thresh.r RESU/edml_lid_thresh.r
mv isot_inert.r RESU/edml_isot_inert.r
mv isot_diag.r RESU/edml_isot_diag.r
mv inp_temp_test.r RESU/edml_inp_temp_test.r
mv dens_tempice_18000.r RESU/edml_dens_tempice_18000.r

# TALDICE (H=1795)
# -------
./a.out << END
'INPUT-AICC-2012/taldice_AICC_2012_inso.r'
148210.0  #392085.0  # Start date
3807.0    # End date
-41.0     # Surface temperature
1650.     # Ice thickness
1.41      # Ice sheet shape factor
0.00      # Basal vertical velocity
-18.      # Basal temperature (re-calculated if > 0)
0.36      # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.03      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-TDENS/prof_gaz_taldice.txt'  # Output depths for gas ages
END
mv input_diag.r RESU/talos_input_diag.r
mv dens_ini.r RESU/talos_dens_ini.r
mv heat_param.r RESU/talos_heat_param.r
mv temp_ice.r RESU/talos_temp_ice.r
mv dens_final.r RESU/talos_dens_final.r
mv dens_thresh.r RESU/talos_dens_thresh.r
mv cod_thresh.r RESU/talos_cod_thresh.r
mv lid_thresh.r RESU/talos_lid_thresh.r
mv isot_inert.r RESU/talos_isot_inert.r
mv isot_diag.r RESU/talos_isot_diag.r
mv inp_temp_test.r RESU/talos_inp_temp_test.r
mv dens_tempice_18000.r RESU/talos_dens_tempice_18000.r

# North GRIP (H=3085, temper-NGRIP)
# ----------
./a.out << END
'INPUT-AICC-2012/ngrip_AICC_2012_inso.r'
105200.0  #121813.   # Start date
-24.17    # End date
-31.26316 # Surface temperature
3085.0    # Ice thickness
10.0      # Ice sheet shape factor
0.003     # Basal vertical velocity
+10.0     # Basal temperature (re-calculated if > 0)
0.3387    # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.6       # Atmospheric pressure (bar)
4.0       # Convective zone depth
2         # Convective zone choice
0.01      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-TDENS/prof-gaz-NGRIP-2'  # Output depths for gas ages
END
mv input_diag.r RESU/ngr_input_diag.r
mv dens_ini.r RESU/ngr_dens_ini.r
mv heat_param.r RESU/ngr_heat_param.r
mv temp_ice.r RESU/ngr_temp_ice.r
mv dens_final.r RESU/ngr_dens_final.r
mv dens_thresh.r RESU/ngr_dens_thresh.r
mv cod_thresh.r RESU/ngr_cod_thresh.r
mv lid_thresh.r RESU/ngr_lid_thresh.r
mv isot_inert.r RESU/ngr_isot_inert.r
mv isot_diag.r RESU/ngr_isot_diag.r
mv inp_temp_test.r RESU/ngr_inp_temp_test.r
mv dens_tempice_18000.r RESU/ngr_dens_tempice_18000.r

# Berkner (H=948, temper-bkn)
# -------
./a.out << END
'INPUT-AICC-2012/berkner_6col_noinso.r'
94762.00  # Start date
353.0      # End date
-26.5     # Surface temperature
948.      # Ice thickness
5.        # Ice sheet shape factor
0.00      # Basal vertical velocity
+10.      # Basal temperature (re-calculated if > 0)
0.34      # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.01      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-TDENS/prof_gaz_BK.txt'  # Output depths for gas ages
END
mv input_diag.r RESU/bkn_input_diag.r
mv dens_ini.r RESU/bkn_dens_ini.r
mv heat_param.r RESU/bkn_heat_param.r
mv temp_ice.r RESU/bkn_temp_ice.r
mv dens_final.r RESU/bkn_dens_final.r
mv dens_thresh.r RESU/bkn_dens_thresh.r
mv cod_thresh.r RESU/bkn_cod_thresh.r
mv lid_thresh.r RESU/bkn_lid_thresh.r
mv isot_inert.r RESU/bkn_isot_inert.r
mv isot_diag.r RESU/bkn_isot_diag.r
mv inp_temp_test.r RESU/bkn_inp_temp_test.r
mv dens_tempice_18000.r RESU/bkn_dens_tempice_18000.r


# GISP2 (H=3054, Summit dens, temper-GISP2)
# -----
./a.out << END
'INPUT-AICC-2012/gisp2_6col_noinso.r'
34830.0   # Start date
39.00      # End date
-31.84261 # Surface temperature
3054.     # Ice thickness
10.       # Ice sheet shape factor
0.00      # Basal vertical velocity
-9.2      # Basal temperature (re-calculated if > 0)
0.35      # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.6       # Atmospheric pressure (bar)
0.0       # Convective zone depth
2         # Convective zone choice
0.01      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-TDENS/prof-gaz-GISP2'  # Output depths for gas ages
END
mv input_diag.r RESU/gisp2_input_diag.r
mv dens_ini.r RESU/gisp2_dens_ini.r
mv heat_param.r RESU/gisp2_heat_param.r
mv temp_ice.r RESU/gisp2_temp_ice.r
mv dens_final.r RESU/gisp2_dens_final.r
mv dens_thresh.r RESU/gisp2_dens_thresh.r
mv cod_thresh.r RESU/gisp2_cod_thresh.r
mv lid_thresh.r RESU/gisp2_lid_thresh.r
mv isot_inert.r RESU/gisp2_isot_inert.r
mv isot_diag.r RESU/gisp2_isot_diag.r
mv inp_temp_test.r RESU/gisp2_inp_temp_test.r
mv dens_tempice_18000.r RESU/gisp2_dens_tempice_18000.r

# WAIS divide
# -------
./a.out << END
'INPUT-AICC-2012/wais_6col_dust.r'
67625.0   # Start date
-55.0     # End date
-31.0     # Surface temperature
3275.     # Ice thickness
10.0      # Ice sheet shape factor
0.00      # Basal vertical velocity
-2.2      # Basal temperature (re-calculated if > 0)
0.42      # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.78      # Atmospheric pressure (bar)
3.5       # Convective zone depth
2         # Convective zone choice
0.009      # eps for Alley/Artz boundary
0.07      # Closed/total porosity at LID
'INPUT-TDENS/Profgas_WAIS_deep20.txt' # Output depths for gas ages
END
mv input_diag.r RESU/wais_input_diag.r
mv dens_ini.r RESU/wais_dens_ini.r
mv heat_param.r RESU/wais_heat_param.r
mv temp_ice.r RESU/wais_temp_ice.r
mv dens_final.r RESU/wais_dens_final.r
mv dens_thresh.r RESU/wais_dens_thresh.r
mv cod_thresh.r RESU/wais_cod_thresh.r
mv lid_thresh.r RESU/wais_lid_thresh.r
mv isot_inert.r RESU/wais_isot_inert.r
mv isot_diag.r RESU/wais_isot_diag.r
mv inp_temp_test.r RESU/wais_inp_temp_test.r


# NEEM (H=2197)
# ----
./a.out << END
'INPUT-AICC-2012/neem_6col_noinso.r'
107626.0  # Start date
0.00      # End date
-28.76141 # Surface temperature
2197.     # Ice thickness
10.       # Ice sheet shape factor
0.003     # Basal vertical velocity
+10.      # Basal temperature (re-calculated if > 0)
0.35      # Surface density (g/cm3)
0.56      # Critical density (relative to ice)
0.745     # Atmospheric pressure (bar)
4.0       # Convective zone depth
2         # Convective zone choice
0.01      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-TDENS/profgaz-neem'  # Output depths for gas ages
END
mv input_diag.r RESU/neem_input_diag.r
mv dens_ini.r RESU/neem_dens_ini.r
mv heat_param.r RESU/neem_heat_param.r
mv temp_ice.r RESU/neem_temp_ice.r
mv dens_final.r RESU/neem_dens_final.r
mv dens_thresh.r RESU/neem_dens_thresh.r
mv cod_thresh.r RESU/neem_cod_thresh.r
mv lid_thresh.r RESU/neem_lid_thresh.r
mv isot_inert.r RESU/neem_isot_inert.r
mv isot_diag.r RESU/neem_isot_diag.r
mv inp_temp_test.r RESU/neem_inp_temp_test.r
mv dens_tempice_18000.r RESU/neem_dens_tempice_18000.r

# Clean
# -----
rm a.out
