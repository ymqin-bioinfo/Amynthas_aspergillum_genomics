# Genomic Insights into Rapid Diversification and Adaptive Introgression in *Amynthas aspergillum*

This repository contains the scripts, analysis files, and figure-generation code associated with the study:

**Genomic insights into rapid diversification and adaptive introgression in the earthworm *Amynthas aspergillum*.**

The repository is organized to provide access to the analytical workflows and data files used to generate the main figures and support the results presented in the manuscript.

## Repository Structure

```text
Amynthas_aspergillum_genomics/
│
├── datasets/
│   ├── CHN_map/
│   ├── Fig1A_sample_sites.RDS
│   ├── Fig1B_PCA_output.txt
│   ├── Fig1C_Asp_ready_for_analysis.3.Q
│   ├── Fig1D_Asp_Tree_Fast.treefile
│   ├── Fig1E_group_pi.txt
│   ├── Fig1E_LD_Decay_Comparison.txt
│   ├── Fig2A_FigTree.tre
│   ├── Fig2B_Ne_history_combined.csv
│   ├── Fig2C_f_branch_results.txt
│   ├── Fig2D_Earthworm_Mig_maxL.par
│   ├── Fig3A_ROH_data.txt
│   ├── Fig3B_genetic_load_data.txt
│   ├── Fig3C_pi_cor.txt
│   ├── Fig3D_FROH_LoF.txt
│   ├── Fig4A_mt_tree.treefile
│   ├── Fig4B_TM_out/
│   ├── Fig4C_keyword_merged.txt
│   ├── Fig4D_data.txt
│   ├── Fig4E_data.txt
│   ├── group_info.txt
│   ├── asp_samples.list
│   └── Asp_ready_for_analysis.fam
│
├── Figure_1/
│   ├── Figure_1A_map.R
│   ├── Figure_1B_PCA.R
│   ├── Figure_1C_ADMIXTURE.R
│   ├── Figure_1D_phylogeny_tree.R
│   └── Figure_1E_pi_LD.R
│
├── Figure_2/
│   ├── Figure_2A_mcmctree.R
│   ├── Figure_2B_smc++.R
│   ├── Figure_2C.sh
│   ├── Figure_2D.sh
│   ├── pop_tree.nwk
│   ├── fbranch.png
│   ├── fbranch.svg
│   └── src/
│       └── ParFileViewer.r
│
├── Figure_3/
│   ├── Figure_3A_ROH_comp.R
│   ├── Figure_3B_load_comp.R
│   ├── Figure_3C_cor_pi.R
│   └── Figure_3D.R
│
├── Figure_4/
│   ├── Figure_4A_CytoNuclear.R
│   ├── Figure_4B_treemix.R
│   ├── Figure_4C_keyword_freq.R
│   ├── Figure_4D_highlight.R
│   ├── Figure_4E.R
│   └── src/
│       └── plotting_funcs.R
│
├── scripts/
│   ├── build_phylogeny_tree.sh
│   ├── calculate_load_final.py
│   ├── cal_genetic_load.sh
│   ├── cal_ROH.sh
│   ├── Earthworm_Mig.est
│   ├── Earthworm_Mig.tpl
│   ├── group_pi_comp.sh
│   ├── mcmctree.ctl
│   ├── pair_Fst_permutation.sh
│   ├── run_ADMIXTURE.sh
│   ├── run_Dsuite_Dinvestigate.sh
│   ├── run_Dsuite.sh
│   ├── run_fastsimcoal2.sh
│   ├── run_Fst.sh
│   ├── run_mcmctree.sh
│   ├── run_mtGenome_tree.sh
│   ├── run_PCA.sh
│   ├── run_PopLD.sh
│   ├── run_SMC++.sh
│   ├── run_TreeMix.sh
│   └── run_xpclr.sh
│
└── README.md
```

## Contents

### 1. Datasets

The `datasets/` directory contains the data files used by the figure-generation scripts and selected intermediate outputs from the genomic analyses.

- `CHN_map/`: Geographic reference data used for the sampling-site map, including administrative boundaries, river data, and elevation data.
- `Fig1*`–`Fig4*`: Figure-specific datasets and analysis outputs used to generate the corresponding panels.
- `Fig4B_TM_out/`: TreeMix output files used in the analysis and visualization of population relationships and migration patterns.
- `group_info.txt`: Sample-to-population group assignments.
- `asp_samples.list`: Sample information used in the analysis workflows.
- `Asp_ready_for_analysis.fam`: Sample information file associated with the genomic analysis dataset.

### 2. Figure-generation scripts

The `Figure_1/`–`Figure_4/` directories contain the R and shell scripts used to generate the corresponding main figures.

| Directory | Figure | Description |
|---|---|---|
| `Figure_1/` | Figure 1 | Geographic distribution, population structure, phylogenetic relationships, linkage disequilibrium, and nucleotide diversity |
| `Figure_2/` | Figure 2 | Divergence history, effective population size, f-statistics, and demographic modeling |
| `Figure_3/` | Figure 3 | Runs of homozygosity and genetic load analyses |
| `Figure_4/` | Figure 4 | Cytonuclear discordance, introgression, and functional characterization |

Some figure-generation scripts use auxiliary functions or configuration files stored in their respective `src/` directories.

### 3. Analysis scripts

The `scripts/` directory contains scripts and configuration files for the genomic analyses, including:

- Population structure analysis using ADMIXTURE.
- Principal component analysis (PCA).
- Nuclear and mitochondrial phylogenetic reconstruction.
- Linkage disequilibrium and nucleotide diversity analyses.
- Runs of homozygosity (ROH) and genetic load analyses.
- Population differentiation and F-statistics.
- D-statistics and f-branch analyses using Dsuite.
- Historical effective population size estimation using SMC++.
- Demographic modeling using MCMCTree and fastsimcoal2.
- TreeMix analysis.
- Selective sweep analysis using XP-CLR.

## Reproducibility

The scripts are provided to document the analytical procedures and facilitate reproduction of the results reported in the manuscript.

In general, the recommended workflow is:

1. Prepare the required input files and organize them according to the paths specified in the relevant scripts.
2. Run the corresponding analysis scripts in the `scripts/` directory when reproducing upstream genomic analyses.
3. Use the figure-specific scripts in `Figure_1/`–`Figure_4/` to generate the corresponding figures from the provided datasets and analysis outputs.


## Software and Parameters

The analyses were performed using multiple bioinformatics tools and R packages. Software versions, command-line options, and analysis parameters should be consulted in the corresponding scripts and the Methods section of the manuscript.

A consolidated software and parameter list will be provided with the final repository release.

## Data Availability

The whole-genome SNP dataset used in this study, including the compressed VCF file (`ew.final.asp_48_popgen.vcf.gz`) and its corresponding tabix index (`ew.final.asp_48_popgen.vcf.gz.tbi`), is publicly available on Zenodo:

**DOI:** [https://doi.org/10.5281/zenodo.24646161](https://doi.org/10.5281/zenodo.24646161)

The dataset comprises whole-genome variant information from 48 earthworm individuals, including 45 *Amynthas aspergillum* individuals and three individuals excluded from downstream population genomic analyses of this species.

Analysis scripts and figure-generation code are available in this GitHub repository.


## Contact

For questions about the scripts, datasets, or analytical procedures, please contact the corresponding author of the associated publication.
