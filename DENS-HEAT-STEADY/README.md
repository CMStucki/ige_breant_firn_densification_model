# DENS-HEAT-STEADY

This repository allows to reproduce figure S6 of Bréant et al. 2017 supplement (https://doi.org/10.5194/cp-13-833-2017-supplement)
- `dens-heat-2016-goujon.f` : model in Goujon et al., JGR, 2003 configuration
- `dens-heat-2016-nodust.f` : model in Bréant et al., CP, 2017 configuration without the dust effect from Freitag et al., J Glaciol, 2013
- `dens-heat-2016-dust.f` : model in Bréant et al., CP, 2017 configuration with the dust effect from Freitag et al., J Glaciol, 2013

- `rmsd.f` is a short script used to compute root mean square difference between two signal. It is used in the main shell script described hereafter to compare difference between measured and modelled density profiles.


`dens-heat-2016-nodust.f` and `dens-heat-2016-dust.f` only differ by one line (line 165)

There is apparently a small incoherence between the "steady" and "paleo" results in Bréant et al. :
- the STEADY results are computed using the minimum/maximum condiitons on dust (line 166-169). It only changes the results for 4 sites (B32, WAISD, Dome C, Vostok) and the differences are small.
- the main PALEO results are computed without these min/max, the comparison between with and with these min/max is given in supplementary Figure S10.

Differences between `dens-heat-2016-goujon.f` and `dens-heat-2016-dust.f` are documented in Bréant et al., CP, 2017, except the use of the thermal conductivities in the firn from Calonne et al., GRL, 2011 that was forgotten (Ctrl+F "Calonne" in the code to know more about this)

`./dens-heat-steady.sh` (linux shell script) allows executing these codes (chose between the different versions at lines 9-11), for all the sites of the Figure S6 from Bréant et al. 2017. It writes the results in the RESU folder that needs to exist before the execution of the script. Re-executing the script will overwrite the results of the previous run unless you move or rename this folder (and do not forget to recreate a new RESU one if necessary before re-executing the script). It also computes the root mean square difference between measured and modeled density profile using `rmsd.f`.

INPUT-STEADY contains the input files for each site
- Column 1 : depth (in m)
- Column 2 : (ice) age (in yr)
- Column 3 : delta-temperature compared to the reference temperature (=present day temperature) (in °C) (=0 °C, the reference temperature is given directly in the .sh script)
- Colonne 4 : accumulation rate (in m ice eq. / yr)
- Colonne 5 : dust (-1 if no data, in ng/g)
- Colonne 6 : insolation (-1 if no data, in W/m²). The effect of insolation is not calculated in this version of the code.

The specificity of this "steady" version is that the climatic parameters remain constants (only 2 times the same line in the input files). The computation stops at 525m depth. The depth-temperature profile used is constant because for a large number of sites, we do not have necessary informations about basal condition for complete thermal computation.

- `./dens-heat-steady-plot.sh` plots Figure S6 of  Bréant et al. 2017 supplements using NCAR graphics. You will probably not want to use this software for your plots, since the fortran version used here is deprecated and painful to install.
- `REPONSE/rep-steady-dens-article-2020` contains answers to questions asked by the NCAR graphics plots software (might help to reproduce the plots with another software --> the current maintainers of this model highly recommend you the use of python/matplotlib). The plots are :
  - `plot-steady-dens-article.pdf` (similar to figure S6 of Bréant et al., 2017)
  - `plot-steady-dens-article-nothresh.pdf` (idem with dust results without the min/max thersholds in blue dashed line)

These scripts use :
- `../DATA-DENS` that contains density data
- `../DATA-DENS-FIT` that contains polynomial fits of the density data
- `../DESSIN` that contains plots programms with call to NCAR Graphics

P.Martinerie added 3 simulated sites since Bréant et al. 2017. In `dens-heat-steady-newsites.sh` allows simulating EGRIP, Lock-In and LDC.

`RESU-SAVE-IFORT` and `RESU-SAVE-GFORTRAN` contain savings of the outputs and plots obtained by compiling the codes with intel fortran (ifortran) and gfortran (results are almost identical).