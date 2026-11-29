#!/bin/bash
#SBATCH --job-name=Dsuite
#SBATCH --partition=master
#SBATCH --nodelist=worker-cpu02
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=100G
#SBATCH --time=12:00:00
#SBATCH --output=dsuite.out
#SBATCH --error=dsuite.err

set -euo pipefail

module load Omic_Analysis/Dsuite-0.5r58

vcf="./ew.final.asp_48_popgen.vcf.gz"
pop_file="./pop_specific.txt"

# Prevent stack overflow on large variant sets
ulimit -s unlimited

printf "Group2_other\tGroup2_mito4\tOutgroup\n" > trios.txt

# Window size: 50 informative SNPs; step size: 25 SNPs
Dsuite Dinvestigate -w 50,25 -n mito4_OG_scan \
    "$vcf" \
    "$pop_file" \
    trios.txt
