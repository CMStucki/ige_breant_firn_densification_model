# WARNINGS: 
#  - use adjusted Ds and D0 values for D0=f(T) and D0=f(acc) plots
#    (and use Alley equation without exp(-Q/RT), change initial gamma)
#  - use Alley equation without exp(-Q/RT), change initial gamma for Q estim.
# move RESU/*_dens_final.r in RESU-GOUJON, RESU-NODUST or RESU-DUST for "article" plot

# Compilation
# -----------
#gfortran -Ofast dens-heat-2016-goujon.f herron-langway-subrou.f  pimienta-barnola-subrou.f  # run Goujon version of the model
gfortran -Ofast dens-heat-2016-dust.f herron-langway-subrou.f  pimienta-barnola-subrou.f # run Breant version of the model
#gfortran -Ofast dens-heat-2016-nodust.f herron-langway-subrou.f  pimienta-barnola-subrou.f # run Breant version of the model, no dust

gfortran -Ofast -o rmsd.out rmsd.f
rm -f RESU/rmsd_steady_test.r

# compile with intel fortran
#ifort -heap-arrays dens-heat-2016-goujon.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Goujon version of the model
#ifort -heap-arrays dens-heat-2016-dust.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Breant version of the model
#ifort -heap-arrays dens-heat-2016-nodust.f herron-langway-subrou.f pimienta-barnola-subrou.f  # run Breant version of the model, no dust

#ifort -o rmsd.out rmsd.f
#rm -f RESU/rmsd_steady_test.r

# Dye 3 (4B)
# -----
# 65°11'N, 43°50'W, 2479 m alt, PSU dens from H. B. Clausen pers. com.
# Temp=-18, accu=50 from PSU file, ref G. de Q. Robin, 1983a (values OK)
# Press (extrapolated from Milcent)
./a.out << END
'INPUT-STEADY/dye3-steady'
1000.0    # Start date
00.0      # End date
-18.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.5440    # Basal vertical velocity
-18.0     # Basal temperature (re-calculated if > 0)
0.3157    # Surface density (g/cm3)
0.546 #0.566 # Critical density (relative to ice) OK v3
0.746     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/dye3_dens_ini.r
mv dens_final.r RESU/dye3_dens_final.r
mv lid_thresh.r RESU/dye3_lid_thresh.r
mv log.r RESU/dye3_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_dye3_fit.txt'
'RESU/dye3_dens_final.r'
0.d0
77.75d0
'-18.0  50.0   Dye 3'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# DE08
# ----
# 66°43'19"S, 113°11'58"E, 1250 m alt
# Density data de08_25cm.d, 25 cm average from DATA-NEW/de08.d
# Contains data from PSU file (112 data lines)
# Contains data from david_de08_dens_poro.d (373 lines) from Laurent (JMB data)
# Arnaud et al. 1998 & 2000 refer to Etheridge & Wookey, 1989
# Temp=-19 and accu=120cm from PSU file - OK with Etheridge and Wookey, 1989
# (Arnaud et al. use Temp=-19 and accu=110cm)
# Press (extrapolated from Law Dome AWS)
./a.out << END
'INPUT-STEADY/de08-steady'
500.0     # Start date
00.0      # End date
-19.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
1.3055    # Basal vertical velocity
-19.0     # Basal temperature (re-calculated if > 0)
0.3842    # Surface density (g/cm3)
0.588 #0.592 # Critical density (relative to ice) OK v3
0.830     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/de08_dens_ini.r
mv dens_final.r RESU/de08_dens_final.r
mv lid_thresh.r RESU/de08_lid_thresh.r
mv log.r RESU/de08_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_de08_fit.txt'
'RESU/de08_dens_final.r'
0.d0
86.75d0
'-19.0 120.0   DE08'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Siple (core C)
# -----
# 81°39.3'S, 148°47.66'W, 612 m alt
# Dens data from Laurent Arnaud, (T=-24 and accu=13.2 used initially)
# Press (extrapolated from DSS)
# Dens data: same as https://nsidc.org/data/waiscores/corec.html
# 0-91.5m depth range, collected 15-22 dec 1996
# density file header mentions: "the hole was used for gas sampling"
# Butler et al., Nature, 1999 T=-25.4, accu=15 cm ice eq / yr (13.8 w. eq.)
# Severinghaus et al., G3, 2001 (Table 2): 81°40'S, 148°46'W, T=-25.4
# Accu = 0.13m ice eq. /yr (11.95 cm w. eq. / yr),
# press=940, sampling dates Dec. 15-21, 1996
# 92 m deep core (the "C Core hole")
# No ref or method found for accumulation value
# Hamilton, 2002 accu - SINGLE YEAR DATA ONLY (stake) accu = 0.19 m w eq / yr
# Witrant et al., 2012 uses T=-25.3, accu=10cm w. eq. / yr
# Jones et al., Clim Past, 2014. C core 30m deep covering 1836-1995
# accu = 11.2 +-3.1 cm ice eq / yr (strati + isot layer count + density)
# (accu = 10.3 cm w. eq. /yr)
# Possible confusion between site C and site F (distance from the divide and
# Accu from Hamilton, 2002 in Table 3)
./a.out << END
'INPUT-STEADY/siple-steady-v2'  # 'INPUT-STEADY/siple-steady-v2b'  # MODIFIED
2000.0    # Start date
00.0      # End date
-25.4     # Surface temperature  MODIFIED
530.      # Ice thickness
10.       # Ice sheet shape factor
0.1087 # 0.1435    # Basal vertical velocity
-25.4     # Basal temperature (re-calculated if > 0)
0.3827    # Surface density (g/cm3)
0.547 #0.548 # Critical density (relative to ice)  OK v3
0.9236    # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/siple_dens_ini.r
mv dens_final.r RESU/siple_dens_final.r
mv lid_thresh.r RESU/siple_lid_thresh.r
mv log.r RESU/siple_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_siple_fit.txt'
'RESU/siple_dens_final.r'
0.d0
58.50d0
'-25.4  10.0   Siple'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Km 105
# ------
# 67"26'S, 93°23'E (Salamatin et al., 2009)
# Density data from Laurent Arnaud (not used in PhD, Arnaud et al., 1998 & 2000)
# Salamatin et al., 2009: T(10m)=-24.5 accu=34.1
# Laurent Arnaud values: T=-24, accu=36
# Data Martinerie et al., 1994: Ec=1302, Pc=818, Tc=-27., accu=29.3
# NEAR SURFACE DENSITY POORLY CONSTRAINED (wrong Ds fit)
# DISPERSED ACCULUMLATION VALUES (29-36) - Use Salamatin values
./a.out << END
'INPUT-STEADY/km105-steady-v2'  #'INPUT-STEADY/km105-steady' # MODIFIED (v2b)
1000.0    # Start date
00.0      # End date
-24.5     # Surface temperature  MODIFIED
530.      # Ice thickness
10.       # Ice sheet shape factor
0.3707 # 0.3914    # Basal vertical velocity
-24.5     # Basal temperature (re-calculated if > 0)
0.4605    # Surface density (g/cm3)
0.586 #0.587 # Critical density (relative to ice)  OK v3
0.825     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/km105_dens_ini.r
mv dens_final.r RESU/km105_dens_final.r
mv lid_thresh.r RESU/km105_lid_thresh.r
mv log.r RESU/km105_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_km105_fit.txt'
'RESU/km105_dens_final.r'
0.d0
68.75d0
'-24.5  34.1   km105'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Site 2
# ------
# 76°59'N, 56°04'W, 2000 m alt, PSU dens from C. C. Langway Jr., CRREL 
# Res Rep No77, 1967
# Temp and Accu from PSU file, ref to Robin 1983a OK
# Site used by Spencer et al., 2001
# Press (extrapolated from Camp Century)
# Refs to cite: PSU file, Spencer et al., 2001, Robin, 1983a
./a.out << END
'INPUT-STEADY/site2-steady'
1000.0    # Start date
00.0      # End date
-25.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.3913    # Basal vertical velocity
-25.0     # Basal temperature (re-calculated if > 0)
0.3501    # Surface density (g/cm3)
0.577 #0.578 # Critical density (relative to ice)  OK v3
0.804     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/site2_dens_ini.r
mv dens_final.r RESU/site2_dens_final.r
mv lid_thresh.r RESU/site2_lid_thresh.r
mv log.r RESU/site2_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_site_2_fit.txt'
'RESU/site2_dens_final.r'
0.d0
74.75d0
'-25.0  36.0   Site2'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# D-47
# ----
# 67°23'S, 138°43'E, LGGE dens from D. Verfaillie
# Temp, accu (Arnaud et al., 1998 & 2000)
# Arnaud et al., 1998 mentions "this study" for the density reference
# Press (Radok et al., Antarctic Science, 1996)
# Ref to cite Arnaud et al., 1998
./a.out << END
'INPUT-STEADY/d47-steady'
1000.0    # Start date
00.0      # End date
-25.4     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.2717    # Basal vertical velocity
-25.4     # Basal temperature (re-calculated if > 0)
0.3774    # Surface density (g/cm3)
0.584 #0.584 # Critical density (relative to ice)  OK v3
0.807     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/d47_dens_ini.r
mv dens_final.r RESU/d47_dens_final.r
mv lid_thresh.r RESU/d47_lid_thresh.r
mv log.r RESU/d47_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_d47_fit.txt'
'RESU/d47_dens_final.r'
0.d0
69.25d0
'-25.4  25.    D-47'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Byrd
# ----
# 80°S, 120°W, 1500 m alt, PSU dens from A. J. Gow, CRREL Res. Rep.197, 1968, 
# temp=-28 & accu=15.6 from PSU file
# Indications on methodo also in Gow, J Glaciol, 1968
# Robin 1983 T=-28, acc=13 ; Martinerie 1992: acc=16, Salamatin, 2009: acc=17.4
# Press (Martinerie, PhD, 1990)
# Refs to cite:  PSU file, Spencer et al., 2001, Gow, 1968 (2 refs)
./a.out << END
'INPUT-STEADY/byrd-steady'
1000.0    # Start date
00.0      # End date
-28.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.1695    # Basal vertical velocity
-28.0     # Basal temperature (re-calculated if > 0)
0.3471    # Surface density (g/cm3)
0.580 #0.575 # Critical density (relative to ice)  OK v3
0.807     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/byrd_dens_ini.r
mv dens_final.r RESU/byrd_dens_final.r
mv lid_thresh.r RESU/byrd_lid_thresh.r
mv log.r RESU/byrd_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_byrd_fit.txt'
'RESU/byrd_dens_final.r'
0.d0
65.25d0
'-28.0  15.6   Byrd'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# NEEM (H=2197)
# ----
# 77.45°N 51.06°W (Buizert et al., 2012)
# Density: mix of main core data shared within NEEM gas group (7.7-105m)
#          and NEEM S1 core from Steen-Larsen et al., 2011 (1.1-80m)
#          In file called SteenLarsen2011_NEEM_dens.xls
# Temp and accu from Buizert et al., ACP, 2012 (accu converted ice eq -> w eq)
# Refs to cite Buizert et al., ACP, 2012 ; Steen-Larsen et al., 2011
./a.out << END
'INPUT-STEADY/neem-steady'
1000.00   # Start date
0.00      # End date
-28.9     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.217     # Basal vertical velocity
-28.9     # Basal temperature (re-calculated if > 0)
0.3072    # Surface density (g/cm3)
0.560 #0.553 # Critical density (relative to ice)  v3 OK
0.745     # Atmospheric pressure (bar)
4.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/neem_dens_ini.r
mv dens_final.r RESU/neem_dens_final.r
mv lid_thresh.r RESU/neem_lid_thresh.r
mv log.r RESU/neem_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_neem_fit.txt'
'RESU/neem_dens_final.r'
0.d0
79.75d0
'-28.9  20.0   NEEM'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Crete (site A)
# -----
# 70°38'5.68"N, 324°10'48"E, 3092 m alt 
# PSU dens from H. B. Clausen et al., 1988 (warning: 2 papers in same Ann 
# Glaciol issue, use  Clausen et al., not Clausen and Hammer)
# T=29 and accu=28.2 from PSU file, OK Clausen et al. and Spencer et al., 2001
# Salamatin: 2 sites with close loc and characteristics
# Robin, 1983 - crete 71°07'N 37°19'W T=-30, accu=29
# See also Alley & Koci, Ann Glaciol 1988 - density data
# Press (extrapolated from Crete)
# Refs to use: PSU file, Spencer et al., 2001, Clausen et al., 1988
./a.out << END
'INPUT-STEADY/crete-steady'
1000.0    # Start date
00.0      # End date
-29.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.3063    # Basal vertical velocity
-29.0     # Basal temperature (re-calculated if > 0)
0.3217    # Surface density (g/cm3)
0.572 #0.569 # Critical density (relative to ice)  v3 OK
0.678     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/crete_dens_ini.r
mv dens_final.r RESU/crete_dens_final.r
mv lid_thresh.r RESU/crete_lid_thresh.r
mv log.r RESU/crete_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_siteA_crete_fit.txt'
'RESU/crete_dens_final.r'
0.d0
81.50d0
'-29.0  28.2   Crete'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Km 200
# ------
# Coord 68" 15'S, 94°05' from Salamatin et al., 2009
# Salamatin et al., 2009 uses T=-30.5 accu=28.7, quotes references in Russian:
# Lipenkov et al., 1998, 1999, and notes that the accumumation is corrected for
# the site movement and accumulation-rate changes along the icc flow line
# Temp & accu data from Arnaud, 1997 (PhD) quotes Martinerie et al., 1994
# In Martinerie et al., 1994 the data are plotted but numbers are not provided
# these numbers (provided by V. Lipenkov) are T=-30., accu=20.7
# I did not have a density profile
# Arnaud et al., 1998 gives: T=-30, accu=21, the density reference is 
# "this study", I did not see a method description
# Refs to cite: Arnaud et al., 1998 ; Salamatin et al., 2009 WHICH ACCU ?
./a.out << END
'INPUT-STEADY/km200-steady-v2' # 'INPUT-STEADY/km200-steady'  # MODIFIED (v2b)
1000.0    # Start date
00.0      # End date
-30.5     # Surface temperature  MODIFIED
530.      # Ice thickness
10.       # Ice sheet shape factor
0.3117 # 0.2248    # Basal vertical velocity
-30.5     # Basal temperature (re-calculated if > 0)
0.4544    # Surface density (g/cm3)
0.593 #0.591 # Critical density (relative to ice)  v3 OK
0.890     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/km200_dens_ini.r
mv dens_final.r RESU/km200_dens_final.r
mv lid_thresh.r RESU/km200_lid_thresh.r
mv log.r RESU/km200_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_km200_fit.txt'
'RESU/km200_dens_final.r'
0.d0
74.75d0
'-30.5  28.7   km200'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# WAIS DIVIDE
# -----------
# 79°28.0580 S, 112°05.1890 W; surface elevation 1766 m
# Ref: Fitzpatrick, JGlaciol, 2014
#    Density data on 1m core sections provided by Anais
#    Tsurf=–31+-1°C, accu=22 cm ice eq./yr = 20.25 cm water eq./yr
# Accumulation, see also multi-core & spatial in Banta et al., JGR, 2008
# Refs to cite: Fitzpatrick, JGlaciol, 2014
./a.out << END
'INPUT-STEADY/wais-steady'
1000.0    # Start date
00.0      # End date
-31.0     # Surface temperature
530.      # Ice thickness (http://www.waisdivide.unh.edu/about/site.shtml)
10.       # Ice sheet shape factor
0.2194 # 0.263     # Basal vertical velocity
-31.0     # Basal temperature (re-calculated if > 0)
0.3937    # Surface density (g/cm3)
0.582 #0.578 # Critical density (relative to ice)  OK v3
0.780     # Atmospheric pressure (bar)
3.5       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/wais_dens_ini.r
mv dens_final.r RESU/wais_dens_final.r
mv lid_thresh.r RESU/wais_lid_thresh.r
mv log.r RESU/wais_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_wais_fit.txt'
'RESU/wais_dens_final.r'
0.d0
81.25d0
'-31.0  20.2   WAIS divide'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# North GRIP (H=3085, temper-NGRIP)
# ----------
# 75°01′N, 42°32′W, alt. 2917 m, ice thickness 3085 m
# S4 core density data transmitted by Myriam Guillevic to Camille
# In file called SteenLarsen2011_NEEM_dens.xls
# Fairly good consistency with BADC database smoothed profile
# Camille: Temp=-31.26 and accu=16 from Landais, PhD, 2004
# PM check: Landais, PhD p60 Temp=-32 accu=19 cm ice eq /yr (source non citée)
# Witrant et al., 2012 uses T=-31.5, accu=17 (also Patm=691, Jean-Marc files...)
# NGRIP members, Nature, 2004: 75°10′N, 42°32′W, T=-31.5, Ac=19 cm ice eq /yr
# -> Ac=19*.920865=17.5 cm
# Refs to cite: NGRIP members, Nature, 2004 ; H. C. Steen-Larsen pers. com.
./a.out << END
'INPUT-STEADY/ngrip-steady-v2'  # MODIFIED
2000.0    # Start date
0.00      # End date
-31.5     # Surface temperature  MODIFIED
530.      # Ice thickness
10.       # Ice sheet shape factor
0.1900 # 0.1737    # Basal vertical velocity
-31.5     # Basal temperature (re-calculated if > 0)
0.2999    # Surface density (g/cm3)
0.565 #0.555 # Critical density (relative to ice)  OK v3
0.680     # Atmospheric pressure (bar)
4.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'   # Output depths for gas ages
END
mv dens_ini.r RESU/ngrip_dens_ini.r
mv dens_final.r RESU/ngrip_dens_final.r
mv lid_thresh.r RESU/ngrip_lid_thresh.r
mv log.r RESU/ngrip_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_ngrip_fit.txt'
'RESU/ngrip_dens_final.r'
0.d0
79.00d0
'-31.5  17.5   North GRIP'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# GRIP
# ----
# 72°34’N, 37°37’W, 3230 m alt, PSU dens from S. Johnsen 1994 pers. com.
# LGGE dens from J-M Barnola's files
# Temp=-31.5 and accu=20 from PSU file, ref to Bolzan and Strobel 1994 for accu
# Bolzan and Strobel 1994 ATTENTION - autour de GISP2, pas GRIP
# Schwander et al., 1997: T=-31.7, accu=23cm ice=23x0.9209=21cm w eq
# Witrant et al., 2012 T=-32, accu=21
# Press (Schwander et al., JGR, 1993)
# Refs to cite: PSU data, Schwander et al., 1997, check with Laurent
./a.out << END
'INPUT-STEADY/grip-steady-v2'
1000.0    # Start date
00.0      # End date
-31.7     # Surface temperature  MODIFIED
530.      # Ice thickness
10.       # Ice sheet shape factor
0.2280 # 0.2172    # Basal vertical velocity
-31.7     # Basal temperature (re-calculated if > 0)
0.3670    # Surface density (g/cm3)
0.567 #0.557 # Critical density (relative to ice)  OK v3
0.665     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/grip_dens_ini.r
mv dens_final.r RESU/grip_dens_final.r
mv lid_thresh.r RESU/grip_lid_thresh.r
mv log.r RESU/grip_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_grip_fit.txt'
'RESU/grip_dens_final.r'
0.d0
79.75d0
'-31.7  21.0   GRIP'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Summit (EUROCORE site, same as GRIP)  NOT USED
# ------
# Temp=-31, accu=21
#./a.out << END
#'INPUT-STEADY/summit-steady'
#1000.0    # Start date
#00.0      # End date
#-31.      # Surface temperature
#530.      # Ice thickness
#10.       # Ice sheet shape factor
#0.2281    # Basal vertical velocity
#-31.      # Basal temperature (re-calculated if > 0)
#0.3833    # Surface density (g/cm3)
#0.55      # Critical density (relative to ice)
#0.665     # Atmospheric pressure (bar)
#0.0       # Convective zone depth
#0         # Convective zone choice
#0.06      # eps for Alley/Artz boundary
#0.21      # Closed/total porosity at LID
#'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
#END
#mv dens_ini.r RESU/summit_dens_ini.r
#mv dens_final.r RESU/summit_dens_final.r
#mv log.r RESU/summit_log.r
#cat multi_site.r >> RESU/temp_accu_d0_gamma.r

# B29 (Greenland)
# ------
# 76°00' N, 43°29' E, Alt = 2874.0 m, T=-31.6, accu=15.3
# Original density data (gamma ray) PANGEA database
# Data from Freitag et al., J Glaciol, 2013
# Refs to cite: Horhold et al., 2011; Freitag et al., 2013
./a.out << END
'INPUT-STEADY/B29-steady'
2000.0    # Start date
00.0      # End date
-31.6     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.1661    # Basal vertical velocity
-31.6     # Basal temperature (re-calculated if > 0)
0.325     # Surface density (g/cm3)
0.561 #0.551 # Critical density (relative to ice)  OK v3
0.700     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.13      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/b29_dens_ini.r
mv dens_final.r RESU/b29_dens_final.r
mv lid_thresh.r RESU/b29_lid_thresh.r
mv log.r RESU/b29_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_b29_fit.txt'
'RESU/b29_dens_final.r'
0.d0
75.75d0
'-31.6  15.3   B29'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Mizuho
# ------
# 70°41'53"S, 44°19'54"E, 2230 m alt
# (location from Suzuki and Tazikawa, MNIPR, 1978 intro and Fig 1)
# Density from Laurent Arnaud (not in his PhD) site characteristics to check
# Temp Suzuki, 1978, Accu (Nishio et al., 1979)
# Temp and accu used from Laurent Arnaud
# may be from Martinerie et al., 1992 but different coord.
# Location, temp, accu also in Nishio et al., 1979
# Site data (coord, temp, accu, dens) roughly consistent with Salamatin 2009
# Press (extrapolated from Mizuho G15)
# Density data: likely part of the data from Narita and Maeno, MNIPR, 1978
# Mass and volume measurements on small samples (few centimeters)
# Density data used in Kameda et al., Ann Glaciol, 1994 (looks ~different)
# Kameda et al. use T=33.55 and accu=9cm
# The Kameda et al., 1994 parametric densification model fails to fit Mizuho
# Refs to cite Nishio et al., 1979 ; Narita and Maeno, 1978, check with Laurent
./a.out << END
'INPUT-STEADY/mizuho-steady'
5000.0    # Start date
00.0      # End date
-34.5     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0760    # Basal vertical velocity
-34.5     # Basal temperature (re-calculated if > 0)
0.38815   # Surface density (g/cm3)  v3 modified (full Narita & Maeno dataset)
0.597 #0.595 # Critical density (relative to ice)  OK v3
0.7454    # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/mizuho_dens_ini.r
mv dens_final.r RESU/mizuho_dens_final.r
mv lid_thresh.r RESU/mizuho_lid_thresh.r
mv log.r RESU/mizuho_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_mizuho_fit.txt'
'RESU/mizuho_dens_final.r'
0.d0
59.0d0
'-34.5   7.0   Mizuho'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# TALDICE (H=1795)
# -------
# 159°04'21"E ; 72°47'14"S ; 2318.5 m alt (www.taldice.org/project/site)
# Density profile from rough measurements (e.g. with plastic bags)
# www.taldice.org/data
# Temp: www.taldice.org/project/site T=-41
# Accu: Stenni et al., JGR, 2002: time changes mean long term -f 8 cm weq/yr
# Temp, accu : Buiron et al., CP, 2011: T=-41 acc=8cm
# Press: rough extrapolation from Mizuho
# Refs to cite coord, temp www.taldice.org/project/site, 
# density www.taldice.org/data (F Parrenin), accu Stenni et al., JGR, 2002
./a.out << END
'INPUT-STEADY/talos-steady-v2'  # MODIFIED
5000.0    # Start date
0.0       # End date
-41.0     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
00868 # 0.0922    # Basal vertical velocity
-41.0     # Basal temperature (re-calculated if > 0)
0.3153    # Surface density (g/cm3)
0.592 #0.585 # Critical density (relative to ice)  OK v3
0.750     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/talos_dens_ini.r
mv dens_final.r RESU/talos_dens_final.r
mv lid_thresh.r RESU/talos_lid_thresh.r
mv log.r RESU/talos_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_talos_fit.txt'
'RESU/talos_dens_final.r'
0.d0
74.50d0
'-41.0   8.    Talos'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# B32 (close to EDML)
# ----
# Location, density, temp, accu, Ca2+ Freitag et al., 2013
# Original density data (gamma ray) PANGEA database
# 75°00'S, 00°0'E  T=-44.1, accu=6.1cm/yr, [Ca++]=1.7
# Refs to cite: Horhold et al., 2011; Freitag et al., 2013
./a.out << END
'INPUT-STEADY/B32-steady'
5000.0    # Start date
0.00      # End date
-44.1     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0661    # Basal vertical velocity
-44.1     # Basal temperature (re-calculated if > 0)
0.3345    # Surface density (g/cm3)
0.571 #0.548 # Critical density (relative to ice)  OK v3
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/b32_dens_ini.r
mv dens_final.r RESU/b32_dens_final.r
mv lid_thresh.r RESU/b32_lid_thresh.r
mv log.r RESU/b32_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_b32_fit.txt'
'RESU/b32_dens_final.r'
0.d0
90.5d0
'-44.1   6.1   B32'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# EDML(H=2760)
# ----
# 75°00'S, 00°4'E, 2892 m alt (Kohnen)
# Density data from B35, B36 and B36 cores, AWI data transmitted by Francis Mani
# Publiées dans Kipfstuhl et al. 2009 (bulk measurements on whole ice cores)
# Temp & accu used in gas transport model from Mani, PhD, 2010 T=-44.6 acc=6.4
# Same values in Stenni et al., 2010
# Loulergue et al., Clim Past, 2007 use T=-44.5 acc=6.4
# Ca2+ Sommer et al., JGR, 2000 ; Fisher et al., EPSL, 2007
# Refs to cite: dens, accu Kipfstuhl et al., 2009 ; temp Freitag et al., 2013
# Ca2+ Fisher et al., EPSL, 2007 (Camille)
./a.out << END
'INPUT-STEADY/edml-steady'
5000.0    # Start date
0.00      # End date
-44.1     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0694    # Basal vertical velocity
-44.1     # Basal temperature (re-calculated if > 0)
0.3059    # Surface density (g/cm3)
0.573 #0.549 # Critical density (relative to ice)  OK v3
0.655     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.20      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/edml_dens_ini.r
mv dens_final.r RESU/edml_dens_final.r
mv lid_thresh.r RESU/edml_lid_thresh.r
mv log.r RESU/edml_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_edml_fit.txt'
'RESU/edml_dens_final.r'
0.d0
93.25d0
'-44.1   6.4   EDML'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# South Pole
# ----------
# 90°S, 2850 m alt, PSU dens from T. Sowers 1996 pers. com.
# Accu=6.37 E. Mosley-Thompson et al., 1995
# Battle et al., Nature, 1996: T=-49.4 ; accu=8cm ice eq./yr=8x0.9232=7.4cm w eq
# Press (Martinerie, PhD, 1990)
# Refs to cite: dens, temp, from PSU database accu Mosley-Thompson et al., 1995
# Ca2+: Ferris et al., JGRD, 2011 (valeur Camille)
./a.out << END
'INPUT-STEADY/pole-sud-steady'
5000.0    # Start date
00.0      # End date
-49.      # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0690    # Basal vertical velocity
-49.      # Basal temperature (re-calculated if > 0)
0.3944    # Surface density (g/cm3)
0.522 #0.484 # Critical density (relative to ice)
0.681     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/pole_sud_dens_ini.r
mv dens_final.r RESU/pole_sud_dens_final.r
mv lid_thresh.r RESU/pole_sud_lid_thresh.r
mv log.r RESU/pole_sud_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_pole_sud_fit.txt'
'RESU/pole_sud_dens_final.r'
0.d0
121.5d0
'-49.0   6.37  SP'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Dome C
# ------
# 75°S, 123°E, 3233 m alt, LGGE dens from D. Verfaillie
# Temp -55°C from Leduc-Leballeur et al., IEEE trans., 2014
# Accu 2.5 cm/yr Gauthier CP 2016, see also Verfaillie, TC, 2012 & ref incl.
# see also Urbini, Glo. Pla. Cha., 2008, see also Loulergue et al., CP, 2007
# Density: mesures Bipol (2 profils dc05 et dc03 jusqu'à 80m) Laurent Arnaud 
# + FIRETRACC: DATA-DENS-DEBO/debo_dc1999_dens.d ; error in Sarah's mixed 
# file: fit to dc1999 data used instead of the data (-> Ds corrected)
# Press (Radok et al., Antarctic Science, 1996)
# Ca2+ tot: Lambert et al., 2012 (1.8)
# Refs to cite: Gauthier CP 2016 (location, accu)
#               Verfaillie et al. 2012 for density ? Check with Laurent
#               Arnaud et al., 2000 for temp ? (different site coord, check)
#               Ca2+: Lambert et al., 2012 Not in manuscript ref. list
./a.out << END
'INPUT-STEADY/dome-c-steady'
10000.0   # Start date
00.0      # End date
-55.      # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0271 # 0.023096  # Basal vertical velocity
-55.      # Basal temperature (re-calculated if > 0)
0.3092    # Surface density (g/cm3)
0.554 #0.551 # Critical density (relative to ice)  OK v3
0.644     # Atmospheric pressure (bar)
0.0       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/dome_c_dens_ini.r
mv dens_final.r RESU/dome_c_dens_final.r
mv lid_thresh.r RESU/dome_c_lid_thresh.r
mv log.r RESU/dome_c_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_dome_c_fit.txt'
'RESU/dome_c_dens_final.r'
0.d0
104.d0
'-55.0   2.5   DC'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Vostok
# ------
# 78°28’S, 106°48’E, 3502 m alt, PSU dens: T. Sowers 1996 pers. com. not used
# Density data from Laurent Arnaud
# Temp, accu=2.2 G. de Q. Robin 1983b, Press: Martinerie, PhD, 1990
# Arnaud et al., 1998 & 2000 T=-57 accu=2.2 ref to Barkov, 1973 (in russian)
# Salamatin et al., 2009 - T=-57.5, acc=2.15 (unité incertaine)
# Ca2+ tot de Angelis et al., JGR, 1997 Table 2 (Holocene)
# Refs to cite: Arnaud et al., 2000 (dens, T, acc); de Angelis et al., 1997 (Ca)
# Density descrip. PSU data + J-M Barnola unpublished (small machined samples)
./a.out << END
'INPUT-STEADY/vostok-steady'
10000.0   # Start date
0.00      # End date
-57.      # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0238    # Basal vertical velocity
-57.      # Basal temperature (re-calculated if > 0)
0.3265    # Surface density (g/cm3)
0.538 #0.550 # Critical density (relative to ice)  OK v3
0.625     # Atmospheric pressure (bar)
13.       # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/vostok_dens_ini.r
mv dens_final.r RESU/vostok_dens_final.r
mv lid_thresh.r RESU/vostok_lid_thresh.r
mv log.r RESU/vostok_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_vostok_fit.txt'
'RESU/vostok_dens_final.r'
0.d0
98.25d0
'-57.0   2.2   Vos'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Dome A (Breant et al., CPD, 2016 Reviewer request)
# ------
# Surface density of fit with near surface measurements EXCLUDED
./a.out << END
'INPUT-STEADY/domea-steady'
10000.0   # Start date
0.00      # End date
-58.3     # Surface temperature
530.      # Ice thickness
10.       # Ice sheet shape factor
0.0249    # Basal vertical velocity
-58.3     # Basal temperature (re-calculated if > 0)
0.3740    # Surface density (g/cm3)
0.560     # Critical density (relative to ice)  NOT ADJUSTED
0.585     # Atmospheric pressure (bar)
0.        # Convective zone depth
0         # Convective zone choice
0.06      # eps for Alley/Artz boundary
0.21      # Closed/total porosity at LID
'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
END
mv dens_ini.r RESU/domea-cut_dens_ini.r
mv dens_final.r RESU/domea-cut_dens_final.r
mv lid_thresh.r RESU/domea-cut_lid_thresh.r
mv log.r RESU/domea-cut_log.r
# cat multi_site.r >> RESU/temp_accu_d0_gamma.r
./rmsd.out << END
'../DATA-DENS-FIT/dens_dome_a_fit.txt'
'RESU/domea-cut_dens_final.r'
0.d0
100.75d0
'-58.3   2.3   Dome A cut'
END
cat rmsd.r >> RESU/rmsd_steady_test.r

# Dome A (Breant et al., CPD, 2016 Reviewer request)
# ------
# Surface density of fit with near surface measurements INCLUDED
#./a.out << END
#'INPUT-STEADY/domea-steady'
#10000.0   # Start date
#0.00      # End date
#-58.3     # Surface temperature
#530.      # Ice thickness
#10.       # Ice sheet shape factor
#0.0249    # Basal vertical velocity
#-58.3     # Basal temperature (re-calculated if > 0)
#0.3978    # Surface density (g/cm3)
#0.560     # Critical density (relative to ice)  NOT ADJUSTED
#0.585     # Atmospheric pressure (bar)
#0.        # Convective zone depth
#0         # Convective zone choice
#0.06      # eps for Alley/Artz boundary
#0.21      # Closed/total porosity at LID
#'INPUT-STEADY/prof-gaz'  # Output depths for gas ages
#END
#mv dens_ini.r RESU/domea_dens_ini.r
#mv dens_final.r RESU/domea_dens_final.r
#mv lid_thresh.r RESU/domea_lid_thresh.r
#mv log.r RESU/domea_log.r
## cat multi_site.r >> RESU/temp_accu_d0_gamma.r
#./rmsd.out << END
#'../DATA-DENS-FIT/dens_dome_a_fit.txt'
#'RESU/domea_dens_final.r'
#0.d0
#100.75d0
#'-58.3   2.3   Dome A all'
#END
#cat rmsd.r >> RESU/rmsd_steady_test.r

# Linear regression: log(1/gamma) = f(1000/T)
# -----------------
#gfortran -o reglin-multicol.out reglin-multicol.f

#./reglin-multicol.out << END
#'RESU/temp_accu_d0_gamma.r'           # Input file name
#8                                     # Number of columns in file
#2                                     # Column number for abscissa
#6                                     # Column number for ordinate
#21                                    # Number of data lines to use
#END
#mv reglin-multicol.r RESU/reglin_gamma_temp.r

#./reglin-multicol.out << END
#'RESU/temp_accu_d0_gamma.r'           # Input file name
#9                                     # Number of columns in file
#9                                     # Column number for abscissa
#8                                     # Column number for ordinate
#21                                    # Number of data lines to use
#END
#mv reglin-multicol.r RESU/reglin_vc_temp.r

# Clean
# -----
rm -f *.out
rm -f cod_thresh.r dens_thresh.r heat_param.r inp_temp_test.r input_diag.r
rm -f isot_diag.r isot_inert.r lid_thresh.r temp_ice.r multi_site.r log.r
rm -f rmsd.r
