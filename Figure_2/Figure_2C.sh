# --- Load Environment ---
module load Omic_Analysis/Dsuite-0.5r58

GROUP_TREE="pop_tree.nwk"
echo "(OutGroup,(Group1,(Group2,Group3)));" > $GROUP_TREE

/mnt/software/Omic_Analysis/Dsuite/utils/dtools.py ../datasets/Fig2C_f_branch_results.txt "$GROUP_TREE" \
  --outgroup OutGroup \
  --use_distances \
  --dpi 1200 \
  --tree-label-size 5
