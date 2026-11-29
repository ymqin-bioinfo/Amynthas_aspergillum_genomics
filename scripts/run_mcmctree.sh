#!/bin/bash
#SBATCH --job-name=mcmctree_v4.10.8
#SBATCH --partition=master
#SBATCH --nodelist=worker-cpu02
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --time=72:00:00             
#SBATCH --output=mcmctree.log.out
#SBATCH --error=mcmctree.log.err

module load Omic_Analysis/mcmctree-v4.10.8

# Configure working directories
SUBMIT_DIR=$(pwd)
LOCAL_WORK_DIR="/mnt/local_nvme/${USER}_mcmctree_${SLURM_JOB_ID}"

# Copy input files to local NVMe (dereferencing symlinks)
mkdir -p $LOCAL_WORK_DIR
echo "[INFO] Copying real data to local NVMe (following symlinks)..."
cp -L mcmctree.ctl seqfile.phy treefile.nwk $LOCAL_WORK_DIR/

# Run MCMCTREE on local NVMe
cd $LOCAL_WORK_DIR
echo "[INFO] Starting MCMCTREE calculation at $(date)"
mcmctree mcmctree.ctl

# Archive and transfer results back to submission directory
echo "[INFO] Compressing and copying results back to $SUBMIT_DIR"
tar -czf results_from_nvme.tar.gz *
cp results_from_nvme.tar.gz $SUBMIT_DIR/

# Clean up local NVMe directory
echo "[INFO] Cleaning up local directory: $LOCAL_WORK_DIR"
rm -rf $LOCAL_WORK_DIR

echo "[INFO] Job completed at $(date)"
