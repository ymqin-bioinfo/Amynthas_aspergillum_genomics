#!/bin/bash
#SBATCH --job-name=xpclr_array
#SBATCH --partition=master
#SBATCH --array=1-43
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --exclude=worker-gpu01
#SBATCH --output=logs/xpclr_%a.out

set -euo pipefail

eval "$(conda shell.bash hook)"
conda activate xpclr_env

vcf="./ew.final.asp_48_popgen.vcf.gz"
target="./mito4.list"
ref="./group2_other.list"
map_file="./ew_dummy.map"
final_out_dir="./xpclr_results"
chrs_file="./chrs.txt"

mkdir -p "$final_out_dir" ./logs

chrom=$(sed -n "${SLURM_ARRAY_TASK_ID}p" "$chrs_file")
local_work_dir="./xpclr_tmp_${SLURM_JOB_ID}/chr_${chrom}"
mkdir -p "$local_work_dir"

xpclr \
  --input "$vcf" \
  --samplesA "$target" \
  --samplesB "$ref" \
  --chr "$chrom" \
  --map "$map_file" \
  --out "${local_work_dir}/res_${chrom}" \
  --size 50000 \
  --step 10000 \
  --minsnps 10 \
  --maxsnps 600 \
  --ld 0.95 \
  --verbose 20

# Copy outputs back and clean up temporary files
if compgen -G "${local_work_dir}/res_${chrom}*" > /dev/null; then
    cp "${local_work_dir}/res_${chrom}"* "$final_out_dir/"
    rm -rf "$local_work_dir"
else
    echo "No output found for ${chrom}" >&2
    exit 1
fi
