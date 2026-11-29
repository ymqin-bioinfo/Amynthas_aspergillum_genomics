#!/bin/bash
# --- Load Environment ---
module load Omic_Analysis/Dsuite-0.5r58

# --- Define Variables ---
group_info="group_info.txt"
POP_FILE="pop.txt"
VCF="ew.final.asp_48_popgen.vcf.gz"
DSUITE_OUT="earthworm_res"
PARALLEL_SCRIPT="/mnt/software/Omic_Analysis/Dsuite/utils/DtriosParallel"

# Remove header and standardize outgroup name
sed 1d "${group_info}" > "${POP_FILE}"
sed -i 's/OutGroup/Outgroup/g' "${POP_FILE}"

# --- Run DtriosParallel ---
"$PARALLEL_SCRIPT" "$POP_FILE" "$VCF" --cores 50 -o "$DSUITE_OUT"

# --- Run Fbranch and Plotting ---
# Generate Newick tree file (ensure outgroup case matches POP_FILE)
echo "(OutGroup,(OldGroup,(Transition,(HG,Lowland))));" > pop_tree.nwk

DTRIOS_RESULT="DTparallel_pop_combined_BBAA.txt"
GROUP_TREE="pop_tree.nwk"
ln -sf "${DTRIOS_RESULT}" DTparallel_pop_combined_tree.txt

Dsuite Fbranch "$GROUP_TREE" DTparallel_pop_combined_tree.txt > f_branch_results.txt

