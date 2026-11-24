ifort read-ca-fischer.f

./a.out << END
'EDC_chem_fluxes.tab'
19
END
mv read-ca-fischer.r EDC_chem_fluxes_ca.d

./a.out << END
'EDML_chem_fluxes.tab'
18
END
mv read-ca-fischer.r EDML_chem_fluxes_ca.d

rm a.out
