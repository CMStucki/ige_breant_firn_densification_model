# IGE - Bréant firn densification model

This is a numerical model for dry polar firn densification. It aims at simulating air trapping in the firn, and especially the lock-in-depth, $\Delta$age, $\delta^{15}N$ of $N_2$ and similar proxies.

For scientific description of the model, see following papers
[...]

## Getting started

### Recommended configuration

1. For windows users : we recommand you to install [WSL](https://learn.microsoft.com/en-us/windows/wsl/) that enables you to work with a linux terminal and hence follow the rest of this documentation that is written for linux users (ubuntu).

1. Working with [VSCodium](https://vscodium.com/) (or VSCode) is highly recommended but not mandatory. Useful extensions are :
    - Modern fortran
    - Rainbow csv (easier visualisation of the data files)
    - vs-code pdf (for figures and technical notes)
    - (python or jupyter to build your own plots)

1. A fortran compiler is required to run the model :

We recommand the use of [gfortran](https://fortran-lang.org/learn/os_setup/install_gfortran/). To install it:

```
sudo apt install gfortran
```



### First steps with the model

Cloning the repository on your computer

```
git clone https://github.com/CMStucki/ige_breant_firn_densification_model.git
```

### Execute the model

Navigate to the directory of the desired simulaiton, for instance paleo simulation

```
cd DENS-HEAT-PALEO/
```

Run the choosen executable, for instance

```
sh dens-heat-edc-inp-2025.sh
```

or write your own one based on the examples !

The results will be saved in the `RESU` folder. If this folder already contains the results of a previous simulation, they will be overwritten. To properly save your output files, move them to another directory.

### Look at your results

This repository contain scriptsto make diagnostics plots using NCAR-graphics which is a deprecated software. We do not recommend to use it, but rather to use your favorite tool (for instance, the matplotlib library of python).

The input and output files have no header to identify the different columns. A description of the different files is provided in the next section.

## Description of the input and output files

Here is a description of the inputs and output files for paleo simulations. For steady state simulations, everything should be checked carefully, but it is very likely mostly the same structures.

### Inputs

Header of the input file for one site

```
Depth (meters)	Age (years BP)	Temperature difference to present day (°C)	Accumulation (meters ice eq/year)	Dust (ng/g)	Insolation (W/m2)
```



### Ouptuts


#### dens_ini.r

2 columns: depth (m), initial density (g/cm^3 ?)

Saved after the steady state initialisation of the density profile.

#### dens_final.r

3 columns: depth (m), density (g/cm^3 ?), depth derivative of the final density profile (g/cm^4 ?)

Saved in the end of the simulation.

#### dens_tempice_18000.r

3 columns: depth (m), density (g/cm^3 ?), temperature (K)

Saved at in the middle of the simulation, at 18000 years BP.


#### cod_thresh.r

6 columns: depth_out, depth_codo, dage_codo, temp_codo, air_conto, porvol_codo.

Saved in the end of the program if some conditions are met. (needs to be further documented)

#### dens_thresh.r

9 columns: z_time (depth of the surface ?), time, z_d0, z_d0_eps, z_drel_cyl, z_drel_spher, gamma*1.d-9, itest_drho_dz, iz_drho_dz

Saved line by line during the time loop. Time evolution of the different density thresholds of the model.

#### heat_param.r

4 columns : Depth (m), w_mid (Vertical speed) (m/yr ?), Conductivity (W/m/K), Heat capacity (J/kg/K) (m)

Saved in the end of the simulation.

#### inp_temp_test.r

2 columns: depth (m), temperature (°C)

Input temperature profile used for the simulation. Saved during initialization.

#### inp_diag.r

3 columns: depth (m), density (g/cm^3 ?), vertical speed w_inp (m/yr ?)

Input diagnostics. Saved in the end of the simulation. rho computed from accu age and depth inputs. w_inp computed from age and depth inputs.

#### isot_diag.r

12 columns : depth_out, temp_conv, temp_lid, depth_conv, depth_lid, d15N_g, d14Ar_g, d15N_th, d40Ar_th, $(d15N_g + d15N_{th}) - (d40Ar_g + d40Ar_{th}) / 4$, dage_lid, lidieo.

#### isot_inert.r

15 columns : depth_out, depth_lid - depth_conv, dage_lid - dage_conv, d15n_g + d15n_th, d40ar_g + d40ar_th, d15n_g, d40ar_g, d15n_th, d40ar_th, (d15n_g + d15n_th) - (d40ar_g + d40ar_th)/4, (d40ar_g + d40ar_th)/4, dage_lid, iceage_out, -(iceage_out + dage_lid + dage_convo), log_rho


#### lid_thresh.r

5 columns : depth_out, depth_lid, dage_lid, temp_lid, depth_conv


#### temp_ice.r

2 columns: depth (m), temperature at finalt time (°C)

Temperature profile at the end of the simulation.

#### multi_site.R

9 columns: temp_ice(iz_co), 1e3/temp_ice(iz_co), surf_accu*1.d2, drel_d0, gamma, log(1.d0/gamma), rho_surf/rho_ice(iz_co), porvol_co(nt-1), temp_ice(iz_co)

Only one line (per site ?). Saved in the end of the simulation. Ice properties ot close-off depth ?
I don't really understand the purpose of this file.



#### log.r

2 columns : depth (m), log(rho/(rho_ice-rho))

Saved in the end of the simulation.

## General documentation
written by P. Martinerie

- DOCUMENTS contains technical documents concerning the Bréant et al. (2017) version

- DENS-HEAT-STEADY contains the version of the code allowing to reproduce figure S6 of Bréant et al. (2017)

See DENS-HEAT-STEADY/README.md for details

- DATA-DENS contains density data used in Bréant et al. (2017) plus a few recent data (lock-in, EGRIP and LDC)

- DATA-DENS-FIT contains the same density data, but smoothed with a polynomial fit

- DENS-HEAT-PALEO contains a version close to the version used for paleo simulations in Bréant et al. 2017 (original version is at LSCE and in CM laptop --> I will merge them as soon as possible). See DENS-HEAT-PALEO/README.md for details.

Note that the DENS-HEAT-STEADY and DENS-HEAT-PALEO codes are almost identical

- HISTORIQUE contains the mono-site versions of the code collected by Patricia Martinerie and used to build the current (almost) multi-sites version.

- DESSIN contains Patricia Martinerie's NCAR-graphics programme. Usage is not especially recommended, but the shell scripts allow to find precisely which data are used and how :
    - DENS-HEAT-STEADY/dens-heat-steady-plot.sh
    - DENS-HEAT-PALEO/plot-*.sh

In these scripts, the REPONSE/* files contain the answers to the questions asked by the drawing program and hence the name of the files used.