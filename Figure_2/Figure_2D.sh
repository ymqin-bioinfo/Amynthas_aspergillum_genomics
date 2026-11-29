#!/bin/bash

module load Omic_Analysis/R4.5
## output plot located in <input_dir>/<input_filename>.pdf (e.g., ../datasets/Fig2D_Earthworm_Mig_maxL.par.pdf)
Rscript ./src/ParFileViewer.r  ../datasets/Fig2D_Earthworm_Mig_maxL.par

