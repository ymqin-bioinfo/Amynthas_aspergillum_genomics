#!/bin/bash
source activate /mnt/main_home/bioinfo/genome/.conda/envs/treemix
# ===============================
# TreeMix v. 1.13
# ===============================
for m in {0..5}; do
    treemix -i $OUTDIR/treemix.input.gz \
            -m $m \
            -o $OUTDIR/TM_out_m${m} \
            -root Outgroup \
            -k 10000 -global -se -bootstrap
doneA
