#!/bin/bash
#SBATCH --job-name=iqtree_nvme
#SBATCH --partition=master
#SBATCH --exclude=worker-gpu01
#SBATCH --cpus-per-task=16
#SBATCH --mem=40G
#SBATCH --output=./logs/iqtree_%j.out
#SBATCH --error=./logs/iqtree_%j.err

module load Omic_Analysis/iqtree-2.2.0

work_dir="$(pwd)"
input_fasta="${work_dir}/all_samples_clean.fasta"
final_out_dir="${work_dir}"
local_nvme="./iqtree_tmp_${SLURM_JOB_ID}"

mkdir -p ./logs "$final_out_dir" "$local_nvme"

# Stage input files to fast local scratch
cp "$input_fasta" "$local_nvme/"
cd "$local_nvme"

OUTGROUPS="A.robustus"
iqtree2 -s "$(basename "$input_fasta")" \
        -m MFP \
        -B 1000 \
        -T "$SLURM_CPUS_PER_TASK" \
        -o "${OUTGROUPS}" \
        --prefix mt_tree \
        --redo

# Stage outputs back and clean up temporary directory
cp mt_tree* "$final_out_dir/"
cd "$work_dir"
rm -rf "$local_nvme"
