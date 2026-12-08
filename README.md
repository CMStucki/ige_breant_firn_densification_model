# IGE - Bréant firn densification model

This is a numerical model for dry polar firn densification. It aims at simulating air trapping in the firn, and especially the lock-in-depth, $\Delta$ age, $\delta^{15}N$ of $N_2$ and similar proxies, in the perspective of ice core studies.

For a scientific description of the model, see following articles :
 - Arnaud, L., Barnola, J.-M., and Duval, P.: Physical modeling of the
   densification of snow/firn and ice in the upper part of polar ice
   sheets, In: The physics of ice core records, pp. 285–305, 2000.
 - Goujon, C., Barnola, J.-M., and Ritz, C.: Modeling the densification
   of firn including heat diffusion: application to close-off, Journal
   of Geophysical Research, 108, ACL10.1–ACL10.18, https://doi.org/10.1029/2002JD003319 , 2003.
 - Bréant, C., Martinerie, P., Orsi, A., Arnaud, L., and Landais, A.:
   Modelling firn thickness evolution during the last deglaciation: 
   constraints on sensitivity to temperature and impurities, Clim. Past,
   13, 833–853, https://doi.org/10.5194/cp-13-833-2017, 2017.

## Getting started

Here is a general user guide of the model, with installation instructions and first steps tips. Note that this repository contains two branches. The `main` branch contains the minimalistic setup to reproduce simulations performed in Stucki et al. Lock-in Depth Variability between Dome C and Little Dome C: Insights into Low-Accumulation Firn Physics in East Antarctica. The `history` branch contains all previous versions of the model, as well as a steady state version.

To reproduce the simulations of Stucki et al., follow the instructions in the "Recommended configuration" section and then go to the "Dome C - Little Dome C comparison" section.

### Recommended configuration

1. For windows users : we recommand you to install [WSL](https://learn.microsoft.com/en-us/windows/wsl/) that enables you to work with a linux terminal and hence follow the rest of this documentation that is written for linux users (ubuntu).

1. Working with [VSCodium](https://vscodium.com/) (or VSCode) is highly recommended but not mandatory. Useful extensions are :
    - Modern fortran
    - Python and/or jupyter to build your own plots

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

Navigate to the directory of the desired simulation, for instance paleo simulation (in the `main` branch, this is the only possible folder, but in the `history` one, there are several options)

```
cd DENS-HEAT-PALEO/
```

Then create or add your input data file with depth, ice age, temperature, accumulation and calcium concentration (detailed description in a further section). There is also a large amount of examples in the ` history` branch.

Use a shell script to run the model, for instance

```
sh dh_ldc.sh
```

to simulate firn at Little Dome C (Antarctica) or write your own one based on the examples ! This shell script compiles the fortran code, run the executable and provides all the required inputs (the input data file as well as the constants relative to the modelled site) and places output files in the specified folder.

The results will be saved in an output folder specified in the shell script. If this folder already contains the results of a previous simulation, they will be overwritten. To properly save your output files, move them to another directory, or change the name of the directory that contains them.


## Dome C - Little Dome C comparison

Instructions to reproduce simulations performed in Stucki et al. Lock-in Depth Variability between Dome C and Little Dome C: Insights into Low-Accumulation Firn Physics in East Antarctica.

0. It is recommended to use a dedicated python environment for the scripts used to download input and plot the outputs. The `zenodo_get`, `numpy` and `matplotlib` python library are required. They can be installed in a dedicated python environment, for instance using [mamba](https://mamba.readthedocs.io/en/latest/user_guide/mamba.html):

```
mamba create -n my_env python numpy zenodo_get matplotlib
mamba activate my_env
```

1. Go to the `DENS-HEAT-PALEO` folder

```
cd DENS-HEAT-PALEO/
```

1. Download and process the input files using

```
python download_input_files.py
```

2. Plot the input data to check everything is correct (this should reproduce Fig. A1 from Stucki et al. 2026)

```
python plot_inputs.py
```

3. Run the model for both sites (it might take a few minutes for each site, don't worry)
```
sh dh_edc.sh
sh dh_ldc.sh
```

4. Finally you can write your own python scripts to plot and analyse the model outputs !

## Description of the input and output files

Here is a description of the input and output files for paleo simulations.

### Inputs

Header of the input file for one site

```
Depth (meters)	Age (years BP)	Temperature difference to present day (°C)	Accumulation (meters ice eq/year)	Dust (ng/g)
```



### Ouptuts


#### dens_ini.r

2 columns
```
depth (m)	initial density (g/cm^3)
```
Saved after the steady state initialisation of the density profile.

#### dens_final.r

3 columns
```
depth (m)	density (g/cm^3)	depth derivative of the final density profile (g/cm^3/m ?)
```

Saved in the end of the simulation.

#### dens_tempice_18000.r

3 columns
```
depth (m), density (g/cm^3), temperature (K)
```

Saved at in the middle of the simulation, at 18000 years BP.


#### cod_thresh.r

6 columns
```
depth_out	depth_codo	dage_codo	temp_codo	air_conto	porvol_codo
```

Saved in the end of the program if some conditions are met. (needs to be further documented)

#### dens_thresh.r

9 columns
```
z_time (depth of the surface ?)	time	z_d0	z_d0_eps	z_drel_cyl	z_drel_spher	gamma*1.d-9	itest_drho_dz	iz_drho_dz
```
Saved line by line during the time loop. Time evolution of the different density thresholds of the model.

#### heat_param.r

4 columns
```
Depth (m)	w_mid (Vertical speed) (m/yr ?)	Conductivity (W/m/K)	Heat capacity (J/kg/K) (m)
```
Saved in the end of the simulation.

#### inp_temp_test.r

2 columns
```
depth (m)	temperature (°C)
```
Input temperature profile used for the simulation. Saved during initialization.

#### inp_diag.r

3 columns
```
depth (m)	density (g/cm^3)	vertical speed w_inp (m/yr ?)
```
Input diagnostics. Saved in the end of the simulation. rho computed from accu age and depth inputs. w_inp computed from age and depth inputs.

#### isot_diag.r

12 columns
```
depth_out	temp_conv	temp_lid	depth_conv	depth_lid	d15N_g	d14Ar_g	d15N_th	d40Ar_th	(d15N_g+d15N_th)-(d40Ar_g+d40Ar_th)/4	dage_lid	lidieo.
```

#### isot_inert.r

15 columns
```
depth_out	depth_lid-depth_conv	dage_lid-dage_conv	d15n_g+d15n_th	d40ar_g+d40ar_th	d15n_g	d40ar_g	d15n_th	d40ar_th	(d15n_g+d15n_th)-(d40ar_g+d40ar_th)/4	(d40ar_g+d40ar_th)/4	dage_lid	iceage_out	-(iceage_out+dage_lid+dage_convo)	log_rho
```

#### lid_thresh.r

5 columns
```
depth_out	depth_lid	dage_lid	temp_lid	depth_conv
```

#### temp_ice.r

2 columns
```
depth (m)	temperature at final time (°C)
```

Temperature profile at the end of the simulation.

#### multi_site.R

9 columns
```
temp_ice(iz_co)	1e3/temp_ice(iz_co)	surf_accu*1.d2	drel_d0	gamma	log(1.d0/gamma)	rho_surf/rho_ice(iz_co)	porvol_co(nt-1)	temp_ice(iz_co)
```
Only one line (per site ?). Saved in the end of the simulation. Ice properties ot close-off depth ?
I don't really understand the purpose of this file.



#### log.r

2 columns
```
depth (m)	log(rho/(rho_ice-rho))
```
Saved in the end of the simulation.
