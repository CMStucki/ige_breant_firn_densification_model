dens-heat-2016-breant.f est presque identique à DENS-HEAT-STEADY/dens-heat-2016-dust.f :
- en version paléo il n'y a pas de min/max sur la paramétrisation poussières
- en version paléo rho_surf est fixé à 0,35 (valeur moyenne) car inconnu
- une valeur du fichier résultat isot_inert.r a été modifiée par Anaïs Orsi
dens-heat-2016-goujon.f - idem (sans effet poussières)

./dens-heat-9sit-inp-2017-breant.sh 
permet de reproduire approximativement les résultats de la Figure S10 de Bréant et al. (version exacte du code et des fichiers d'entrée au LSCE)
résultats dans :
RESU-DUST
RESU-DUST-THRESH
RESU-GOUJON
RESU-NODUST

./plot-comp-7sites-testCa.sh trace les résultats de modèle équivalents à la
figure S10 de Bréant et al., 2017 (supplément)
Le dessin est dans PLOT/plot-comp-isot-inert-age-testCa.pdf

./plot-tac-edc.sh trace des diagnostics liés à la TAC
Le dessin des dans PLOT/plot-tac-edc.pdf

./plot-test-9sites.sh trace des diagnostics divers
Les dessins sont dans PLOT/plot-*-9sites.pdf

---------------------------------------------------
Avec paramétrisation de l'effet d'insolation sur la TAC (version initiale)
Voir Héloïse pour la version la plus récente avec paramétrisation ajustée etc.
dens-heat-2016-inso-v3.f
- changement de nom des fichiers output de fichier.r en fichier.txt
- ajout de variables pour faire passer les paramètres liés à l'insolation dans les sous programmes
- calcul des insolation min, max, moy temperature et accu moy du fichier input 
- choix de critères de piégeage pour le calcul de la TAC
- modification du critère COD dans dens_phys_param et calc_cbair (calcul TAC)

- dens-heat-9sit-inp-2017-inso.sh
calcul sur les 9 sites en version inso et AICC2012

- dens-heat-edc-inp-2025.sh
calcul EDC en version inso et AICC2023

- plot-tac-edc.sh -> PLOT/plot-tac-edc.pdf dessin test inso et TAC
