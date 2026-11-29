#!/bin/bash
#SBATCH --job-name=admix_sep_nvme
#SBATCH --partition=master
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=64
#SBATCH --mem=40G
#SBATCH --array=2-10
#SBATCH --output=logs/admix_%A_%a.out
#SBATCH --error=logs/admix_%A_%a.err

mkdir -p logs

FINAL_OUT="output"
mkdir -p "$FINAL_OUT"

# Input PLINK fileset prefix (without extension)
ORIGIN_PREFIX="../PCA/output/Asp_ready_for_analysis"
ORIGIN_BED="${ORIGIN_PREFIX}.bed"
ORIGIN_BIM="${ORIGIN_PREFIX}.bim"
ORIGIN_FAM="${ORIGIN_PREFIX}.fam"

# Isolate temporary work per array task on local NVMe
LOCAL_DIR="/mnt/local_nvme/work_K${SLURM_ARRAY_TASK_ID}_ID${SLURM_ARRAY_JOB_ID}"

module load Omic_Analysis/admixture-1.3.0

mkdir -p "$LOCAL_DIR"
cp "$ORIGIN_BED" "$ORIGIN_BIM" "$ORIGIN_FAM" "$LOCAL_DIR/"

cd "$LOCAL_DIR"
K=$SLURM_ARRAY_TASK_ID
THREADS=$SLURM_CPUS_PER_TASK

# Run 5-fold cross-validation
admixture --cv=5 "$(basename "$ORIGIN_BED")" "$K" -j"${THREADS}" | tee "admix.K${K}.log"

mv ./*.Q ./*.P ./*.log "$FINAL_OUT/"
grep "CV error" "$FINAL_OUT/admix.K${K}.log" >> "$FINAL_OUT/cv_summary.txt"

rm -rf "$LOCAL_DIR"