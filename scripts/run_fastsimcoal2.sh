#!/bin/bash
#SBATCH --job-name=fsc_earthworm
#SBATCH --partition=master
#SBATCH --array=1-100%50
#SBATCH --cpus-per-task=12
#SBATCH --mem=16G
#SBATCH --exclude=worker-gpu01
#SBATCH --output=logs/fsc_%a.out
#SBATCH --error=logs/fsc_%a.err

PREFIX="Earthworm_Mig"

module load Omic_Analysis/fastsimcoal2-v2.8
mkdir -p logs

RUN_DIR="run_${SLURM_ARRAY_TASK_ID}"
mkdir -p $RUN_DIR

cp ${PREFIX}.tpl ${PREFIX}.est $RUN_DIR/
cp ${PREFIX}_jointMAFpop*.obs $RUN_DIR/

cd $RUN_DIR

fsc28 -t ${PREFIX}.tpl -e ${PREFIX}.est -m -0 -C 10 -n 10000 -L 40 -s 0 -M -c ${SLURM_CPUS_PER_TASK} -q

echo "Task ${SLURM_ARRAY_TASK_ID} completed at $(date)"
