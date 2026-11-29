#!/bin/bash
OUTGROUP_NAMES=$(paste -sd "," ../../sample_info/outgroup.list)

python vcf2phylip.py -i Asp_LD_final.vcf.gz -o ${OUTGROUP_NAMES}

module load Omic_Analysis/iqtree-2.2.0
iqtree -s Asp_Final.fasta -m GTR+G -fast -pre Asp_Tree_Fast -nt 64
