#!/bin/bash
VCF="ew.final.asp_48_popgen.vcf.gz"

### VCFtools (0.1.18)
vcftools --gzvcf $VCF \
  --weir-fst-pop mito4.list \
  --weir-fst-pop group2_other.list \
  --fst-window-size 50000 \
  --fst-window-step 10000 \
  --out nuc_mito4_vs_other
