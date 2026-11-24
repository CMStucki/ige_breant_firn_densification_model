Ce répertoire permet de re-tracer la figure S6 du supplément de Bréant et al. 2017 (https://doi.org/10.5194/cp-13-833-2017-supplement)
- dens-heat-2016-goujon.f : modèle en configuration Goujon et al., JGR, 2003
- dens-heat-2016-nodust.f : modèle en configuration Bréant et al., CP, 2017
  sans effet poussières de Freitag et al., J Glaciol, 2013
- dens-heat-2016-dust.f : modèle en configuration Bréant et al., CP, 2017
  avec effet poussières de Freitag et al., J Glaciol, 2013

dens-heat-2016-nodust.f et dens-heat-2016-dust.f ne diffèrent que d'une ligne :
la ligne 165
J'ai repéré au passage une petite incohérence entre résultats "steady" et "paléo" dans Bréant et al. :
- Les résultats STEADY sont calculés avec les conditions minimum/maximum sur les poussières des lignes 166-169. Ca ne modifie les résultats que pour 4 sites (B32, WAISD, Dome C et Vostok) et les différences sont faibles
- Les résultats PALEO principaux sont calculés sans ces conditions minimum/maximum, la comparaison avec/sans est fournie dans le supplément (Figure S10)

Les differences entre dens-heat-2016-goujon.f et dens-heat-2016-dust.f sont documentées dans Bréant et al., CP, 2017 sauf l'utilisation de conductivités thermiques du névé de Calonne et al., GRL, 2011 qui a été oubliée
(rechercher "Calonne" dans le code)

./dens-heat-steady.sh (script linux)
permet d'exécuter ces codes (à choisir aux lignes 12 à 14) pour tous les sites de la figure S6 du supplément de Bréant et al. 2017
Il écrit les résultats dans RESU, déplacer ce répertoire pour le sauvegarder (sans oublier de re-créer un répertoire RESU ensuite)

INPUT-STEADY contient les fichiers d'entrée pour chaque site
Colonne 1 : profondeur
Colonne 2 : age
Colonne 3 : delta-temperature par rapport à la référence (0)
Colonne 4 : accumulation
Colonne 5 : dust (-1 si pas de données)
Colonne 6 : insolation (-1 si pas de données)
L'effet d'insolation n'est pas calculé dans cette version du code

La spécificité de cette version "steady" est que les paramètres climatiques restent constants (seulement deux lignes dans les fichiers de INPUT-STEADY) 
Le calcul s'arrête à 525m de profondeur et est fait avec un profil température - profondeur constant (car pour beaucoup de sites on n'a pas les infos nécéssaires du les conditions au socle pour le calcul thermique)

./dens-heat-steady-plot.sh trace figure S6 du supplément de Bréant et al. 2017 avec NCAR graphics
Vous ne souhaiterez probablement pas faire vos dessins avec NCAR graphics (dont la version fortran utilisée ici est obsolète et pénible à installer)
REPONSE/rep-steady-dens-article-2020 contient les réponses aux questions que pose mon programme de dessin NCAR Graphics (ça peut aider à changer de software graphique)
Les dessins sont:
plot-steady-dens-article.pdf (similaire à la figure S6 de Bréant et al., 2017)
plot-steady-dens-article-nothresh.pdf (idem avec résultats poussières sans limite min/max en pointillés bleus)

Ces scripts utilisent :
../DATA-DENS qui contient les données de densité
../DATA-DENS-FIT qui contient les fits polynomiaux des données de densité
../DESSIN qui contient les programmes de dessin (avec appels à NCAR graphics)

J'ai ajouté 3 sites simulés depuis Breant et al., 2017:
Dans dens-heat-steady-newsites.sh il y a EGRIP, Lock-In et LDC

J'ai sauvegardé dans RESU-SAVE-IFORT et RESU-SAVE-GFORTRAN
les résultats et dessins obtenus en compilant les codes avec intel fortran (ifort) ou gfortran (les résultats son quasi identiques)
