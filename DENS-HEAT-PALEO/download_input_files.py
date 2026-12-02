# download_input_files.py

from zenodo_get import download
import numpy as np


download(
    record_or_doi="https://doi.org/10.5281/zenodo.23373244",
    file_glob="*_model_input.csv",
)

# format input files

EDC_inp = np.loadtxt("EDC_model_input.csv", delimiter=',')
np.savetxt("formatted_EDC_input.r", EDC_inp, delimiter='\t', fmt='%f')

EDC_inp = np.loadtxt("LDC_model_input.csv", delimiter=',')
np.savetxt("formatted_LDC_input.r", EDC_inp, delimiter='\t', fmt='%f')