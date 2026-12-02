#Compilation
# -----------
ifort -heap-arrays dens-heat-2016-inso-v3.f herron-langway-subrou.f pimienta-barnola-subrou.f

# Vostok (H=3740, temper-vos)
# ------
./a.out << END
'INPUT-AICC-2012/vostok_AICC_2012_inso.r'
399540.0  # Start date
4527.3    # End date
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
mv input_diag.txt RESU/vostok_input_diag.txt
mv dens_ini.txt RESU/vostok_dens_ini.txt
mv heat_param.txt RESU/vostok_heat_param.txt
mv temp_ice.txt RESU/vostok_temp_ice.txt
mv dens_final.txt RESU/vostok_dens_final.txt
mv dens_thresh.txt RESU/vostok_dens_thresh.txt
mv cod_thresh.txt RESU/vostok_cod_thresh.txt
mv lid_thresh.txt RESU/vostok_lid_thresh.txt
mv isot_inert.txt RESU/vostok_isot_inert.txt
mv isot_diag.txt RESU/vostok_isot_diag.txt
mv inp_temp_test.txt RESU/vostok_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/vostok_dens_tempice_18000.txt

# Dome C (H=3310, temper-edc)
# ------
./a.out << END
'INPUT-AICC-2012/dome_c_AICC_2012_inso.r'
798460.0  # Start date
346.0     # End date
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

# EPICA DML (H=2760, temper-edml)
# ---------
./a.out << END
'INPUT-AICC-2012/edml_AICC_2012_inso.r'
143690.0  # Start date
1214.6    # End date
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
mv input_diag.txt RESU/edml_input_diag.txt
mv dens_ini.txt RESU/edml_dens_ini.txt
mv heat_param.txt RESU/edml_heat_param.txt
mv temp_ice.txt RESU/edml_temp_ice.txt
mv dens_final.txt RESU/edml_dens_final.txt
mv dens_thresh.txt RESU/edml_dens_thresh.txt
mv cod_thresh.txt RESU/edml_cod_thresh.txt
mv lid_thresh.txt RESU/edml_lid_thresh.txt
mv isot_inert.txt RESU/edml_isot_inert.txt
mv isot_diag.txt RESU/edml_isot_diag.txt
mv inp_temp_test.txt RESU/edml_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/edml_dens_tempice_18000.txt

# TALDICE (H=1795)
# -------
./a.out << END
'INPUT-AICC-2012/taldice_AICC_2012_inso.r'
149370.0  # Start date
3807.2    # End date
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
mv input_diag.txt RESU/talos_input_diag.txt
mv dens_ini.txt RESU/talos_dens_ini.txt
mv heat_param.txt RESU/talos_heat_param.txt
mv temp_ice.txt RESU/talos_temp_ice.txt
mv dens_final.txt RESU/talos_dens_final.txt
mv dens_thresh.txt RESU/talos_dens_thresh.txt
mv cod_thresh.txt RESU/talos_cod_thresh.txt
mv lid_thresh.txt RESU/talos_lid_thresh.txt
mv isot_inert.txt RESU/talos_isot_inert.txt
mv isot_diag.txt RESU/talos_isot_diag.txt
mv inp_temp_test.txt RESU/talos_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/talos_dens_tempice_18000.txt

# North GRIP (H=3085, temper-NGRIP)
# ----------
./a.out << END
'INPUT-AICC-2012/ngrip_AICC_2012_inso.r'
105200.0  # Start date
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
mv input_diag.txt RESU/ngr_input_diag.txt
mv dens_ini.txt RESU/ngr_dens_ini.txt
mv heat_param.txt RESU/ngr_heat_param.txt
mv temp_ice.txt RESU/ngr_temp_ice.txt
mv dens_final.txt RESU/ngr_dens_final.txt
mv dens_thresh.txt RESU/ngr_dens_thresh.txt
mv cod_thresh.txt RESU/ngr_cod_thresh.txt
mv lid_thresh.txt RESU/ngr_lid_thresh.txt
mv isot_inert.txt RESU/ngr_isot_inert.txt
mv isot_diag.txt RESU/ngr_isot_diag.txt
mv inp_temp_test.txt RESU/ngr_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/ngr_dens_tempice_18000.txt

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
mv input_diag.txt RESU/bkn_input_diag.txt
mv dens_ini.txt RESU/bkn_dens_ini.txt
mv heat_param.txt RESU/bkn_heat_param.txt
mv temp_ice.txt RESU/bkn_temp_ice.txt
mv dens_final.txt RESU/bkn_dens_final.txt
mv dens_thresh.txt RESU/bkn_dens_thresh.txt
mv cod_thresh.txt RESU/bkn_cod_thresh.txt
mv lid_thresh.txt RESU/bkn_lid_thresh.txt
mv isot_inert.txt RESU/bkn_isot_inert.txt
mv isot_diag.txt RESU/bkn_isot_diag.txt
mv inp_temp_test.txt RESU/bkn_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/bkn_dens_tempice_18000.txt

# GISP2 (H=3054, Summit dens, temper-GISP2)
# -----
./a.out << END
'INPUT-AICC-2012/gisp2_6col_noinso.r'
34832.0   # Start date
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
mv input_diag.txt RESU/gisp2_input_diag.txt
mv dens_ini.txt RESU/gisp2_dens_ini.txt
mv heat_param.txt RESU/gisp2_heat_param.txt
mv temp_ice.txt RESU/gisp2_temp_ice.txt
mv dens_final.txt RESU/gisp2_dens_final.txt
mv dens_thresh.txt RESU/gisp2_dens_thresh.txt
mv cod_thresh.txt RESU/gisp2_cod_thresh.txt
mv lid_thresh.txt RESU/gisp2_lid_thresh.txt
mv isot_inert.txt RESU/gisp2_isot_inert.txt
mv isot_diag.txt RESU/gisp2_isot_diag.txt
mv inp_temp_test.txt RESU/gisp2_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/gisp2_dens_tempice_18000.txt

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
mv input_diag.txt RESU/wais_input_diag.txt
mv dens_ini.txt RESU/wais_dens_ini.txt
mv heat_param.txt RESU/wais_heat_param.txt
mv temp_ice.txt RESU/wais_temp_ice.txt
mv dens_final.txt RESU/wais_dens_final.txt
mv dens_thresh.txt RESU/wais_dens_thresh.txt
mv cod_thresh.txt RESU/wais_cod_thresh.txt
mv lid_thresh.txt RESU/wais_lid_thresh.txt
mv isot_inert.txt RESU/wais_isot_inert.txt
mv isot_diag.txt RESU/wais_isot_diag.txt
mv inp_temp_test.txt RESU/wais_inp_temp_test.txt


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
mv input_diag.txt RESU/neem_input_diag.txt
mv dens_ini.txt RESU/neem_dens_ini.txt
mv heat_param.txt RESU/neem_heat_param.txt
mv temp_ice.txt RESU/neem_temp_ice.txt
mv dens_final.txt RESU/neem_dens_final.txt
mv dens_thresh.txt RESU/neem_dens_thresh.txt
mv cod_thresh.txt RESU/neem_cod_thresh.txt
mv lid_thresh.txt RESU/neem_lid_thresh.txt
mv isot_inert.txt RESU/neem_isot_inert.txt
mv isot_diag.txt RESU/neem_isot_diag.txt
mv inp_temp_test.txt RESU/neem_inp_temp_test.txt
mv dens_tempice_18000.txt RESU/neem_dens_tempice_18000.txt

# Clean
# -----
rm a.out
