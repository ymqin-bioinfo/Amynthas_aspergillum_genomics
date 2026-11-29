#!/bin/bash

# Input files and window parameters
VCF="ew.final.asp_48_popgen.vcf.gz"
GROUP_FILE="group_info.txt"
WINDOW=50000
STEP=10000
THREADS=10

# Extract unique group names from column 2
groups=$(awk '{print $2}' $GROUP_FILE | sort | uniq)
echo "[INFO] Detected groups: $groups"

# Generate sample ID list per group
echo "[INFO] Generating sample ID lists..."
for g in $groups; do
    awk -v group="$g" '$2 == group {print $1}' $GROUP_FILE > "${g}.list"
done

# Compute within-group windowed nucleotide diversity (Pi) in parallel
echo "[INFO] Running windowed Pi calculations..."
for g in $groups; do
    echo "Processing Pi for: $g"
    vcftools --gzvcf $VCF --keep "${g}.list" \
             --window-pi $WINDOW --window-pi-step $STEP \
             --out "${g}_pi" & 
done
wait

# Compute pairwise windowed Weir and Cockerham Fst across all group pairs
echo "[INFO] Running pairwise windowed Fst calculations..."
group_array=($groups)
len=${#group_array[@]}

for ((i=0; i<$len; i++)); do
    for ((j=i+1; j<$len; j++)); do
        pop1=${group_array[$i]}
        pop2=${group_array[$j]}
        echo "Calculating Fst: $pop1 vs $pop2"
        
        vcftools --gzvcf $VCF \
                 --weir-fst-pop "${pop1}.list" \
                 --weir-fst-pop "${pop2}.list" \
                 --fst-window-size $WINDOW \
                 --fst-window-step $STEP \
                 --out "${pop1}_vs_${pop2}"
    done
done

echo "[SUCCESS] All analyses completed."
