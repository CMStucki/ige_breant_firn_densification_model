`dens-heat-2016-breant.f` is almost identical to `DENS-HEAT-STEADY/dens-heat-2016-dust.f` :
- in paleo versio, there is no min/max threshold on dust parametrisation
- in paleo version, the surface density rho_surf is fixed to a cosntant value of 035 g/cm³ (average value) because unknown
- one value of the output file `isot-inert.r` was changed by A.Orsi

Idem for `dens-heat-2016-goujon.f` without dust effect.

`./dens-heat-9sit-inp-2017-breant.sh` allows approximative reproduction of Figure S10 from Bréant et al. (exact version stored at LSCE --> CMStucki very likely has it and will try to merge all this together). Results are saved in
- `RESU-DUST`
- `RESU-DUST-THRESH`
- `RESU-GOUJON`
- `RESU-NODUST`

`./plot-comp-7sites-testCa.sh` plots the model outputs equivalents to Figure S10 of Bréant et al. 2017 (supplement). The figure is in`PLOT/plot-comp-isot-inert-age-testCa.pdf`

`./plot-tac-edc.sh` plots the diagnostics related to TAC (total air content). The figure is in `PLOT/plot-tac-edc.pdf`

`./plot-test-9sites.sh` plots various diagnostics. Figures are in`PLOT/plot-*-9sites.pdf`

## Insolation and TAC tests (H. Guilluy PhD)

`dens-heat-2016-inso-v3.f` : with a parametrisation of the insolation effect on TAC (initial version)

See Héloïse Guilluy for most recent version with adjusted parametrisation etc.

- change of the outputs filenames from .r to .txt
- new variables to include insolation related parameters in subroutines
- computation of max, min and avg insolation, avg temperature and avg accumulation from the input file
- choice of trapping threshold for TAC computation
- changing COD threshold in `dens_phys_param` and `calc_cbair` (TAC computation)

`dens-heat-9sit-inp-2017-inso.sh` computes on 9 sites with inso and AICC2012 version

`dens-heat-edc-inp-2025.sh` computation for EDC in inso and AICC2023 version

`plot-tac-edc.sh` -> `PLOT/plot-tac-edc.pdf` plot test insolation and TAC