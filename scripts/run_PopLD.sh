#!/bin/bash
#SBATCH --job-name=LD_5Pop
#SBATCH --partition=master
##SBATCH --nodelist=worker-cpu02
#SBATCH --array=0-4
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=40G
#SBATCH --time=24:00:00
#SBATCH --output=logs/ld_%A_%a.out
#SBATCH --error=logs/ld_%A_%a.err

module load Omic_Analysis/PopLDdecay-v3.43

VCF_INPUT="../PCA/output/Asp_LD_final.vcf.gz"
OUT_DIR="./LD_results"
mkdir -p $OUT_DIR logs

GROUP_INFO="group_info.txt"

# Extract per-group sample ID lists (excluding OutGroup)
tail -n +2 $GROUP_INFO | grep -v 'OutGroup' | awk '{print $1 > $2".list"}'

GROUP_FILES=($(ls *.list))
CURRENT_LIST=${GROUP_FILES[$SLURM_ARRAY_TASK_ID]}
GROUP_NAME=$(basename $CURRENT_LIST .list)

echo "Starting Task $SLURM_ARRAY_TASK_ID: Group [$GROUP_NAME]"

PopLDdecay -InVCF $VCF_INPUT \
           -OutStat ${OUT_DIR}/${GROUP_NAME}.stat.gz \
           -SubPop $CURRENT_LIST \
           -MaxDist 500 \
           -MAF 0.05 \
           -Miss 0.1

echo "Group $GROUP_NAME Calculation Finished."