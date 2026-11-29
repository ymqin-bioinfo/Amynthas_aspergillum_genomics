#!/bin/bash
mkdir -p output
VCF_ORIGINAL="ew.final.asp_48_popgen.vcf.gz"
BCF_FILTERED="./output/Asp_noB28L14.bcf"
WORK_DIR="./output"

module load Omic_Analysis/bcftools-1.22
module load Omic_Analysis/plink-1.9.0

echo "[INFO] Excluding B28 and generating BCF..."
bcftools view -s ^B28,L14,Y13 $VCF_ORIGINAL --threads 80 -Ob -o $BCF_FILTERED

echo "[INFO] Running LD pruning..."
plink --bcf $BCF_FILTERED \
      --indep-pairwise 50 10 0.2 \
      --out $WORK_DIR/Asp_LD_temp \
      --threads 80 \
      --allow-extra-chr \
      --chr-set 95

echo "[INFO] Extracting unlinked variants and exporting VCF..."
plink --bcf $BCF_FILTERED \
      --extract $WORK_DIR/Asp_LD_temp.prune.in \
      --recode vcf-fid \
      --out $WORK_DIR/Asp_LD_final \
      --threads 80 \
      --allow-extra-chr \
      --chr-set 95

bgzip -c $WORK_DIR/Asp_LD_final.vcf > $WORK_DIR/Asp_LD_final.vcf.gz
tabix -p vcf $WORK_DIR/Asp_LD_final.vcf.gz

if [ ! -f $WORK_DIR/Asp_LD_temp.prune.in ]; then
    echo "[ERROR] LD pruning failed; check ./output/Asp_LD_temp.log"
    exit 1
fi

echo "[INFO] Generating final BED files (MAF/Geno filtering)..."
plink --bcf $BCF_FILTERED \
      --extract $WORK_DIR/Asp_LD_temp.prune.in \
      --make-bed \
      --maf 0.05 \
      --geno 0.05 \
      --out $WORK_DIR/Asp_ready_for_analysis \
      --threads 80 \
      --allow-extra-chr \
      --chr-set 95

echo "[INFO] Running PCA..."
plink --bfile $WORK_DIR/Asp_ready_for_analysis \
      --pca 10 \
      --out $WORK_DIR/Asp_PCA \
      --threads 80 \
      --allow-extra-chr \
      --chr-set 95

echo "[SUCCESS] PCA completed! Output is in $WORK_DIR/Asp_PCA.eigenvec"