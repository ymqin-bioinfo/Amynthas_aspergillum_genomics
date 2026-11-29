#!/bin/bash

set -euo pipefail

module load Omic_Analysis/plink-1.9.0
module load Omic_Analysis/bcftools-1.22

vcf="./ew.no_star.vcf.gz"
work_dir="."

VCF_IN="ew.final.asp_48_popgen.vcf.gz"

bcftools view -e 'ALT == "*"' $VCF_IN -Oz -o $vcf

tabix -p vcf $vcf

prefix="ew_ROH"
threads=80
chr_set=95

# Convert VCF to BED without LD pruning to retain SNP density for ROH detection
plink --vcf "$vcf" \
      --make-bed \
      --maf 0.05 \
      --geno 0.05 \
      --out "${work_dir}/${prefix}" \
      --threads "$threads" \
      --allow-extra-chr \
      --chr-set "$chr_set" \
      --vcf-half-call m

if [ ! -f "${work_dir}/${prefix}.bed" ]; then
    echo "Failed to generate BED file" >&2
    exit 1
fi

plink --bfile "${work_dir}/${prefix}" \
      --homozyg \
      --homozyg-window-snp 50 \
      --homozyg-snp 100 \
      --homozyg-kb 300 \
      --homozyg-gap 1000 \
      --homozyg-density 50 \
      --homozyg-window-het 1 \
      --out "${work_dir}/${prefix}_roh_results" \
      --threads "$threads" \
      --allow-extra-chr \
      --chr-set "$chr_set"

