#!/bin/bash

### ew.final.asp_48_demography.vcf.gz is the unfiltered-MAF counterpart to ew.final.asp_48_popgen.vcf.gz
VCF="ew.final.asp_48_demography.vcf.gz"
MUT_RATE="1.18e-9" 

GENERATION="0.6"

OUT_DIR="./smcpp_results"
TE_BED="repeats.bed"
MASK_FILE="./TE.bed.gz"

mkdir -p $OUT_DIR

source smcpp_env/bin/activate

if [ ! -f "$MASK_FILE" ]; then
    echo "[INFO] Creating mask file..."
    gzip -c ${TE_BED} > ${MASK_FILE}
fi

if [ ! -f "${MASK_FILE}.tbi" ]; then
    sort -k1,1 -k2,2n ${TE_BED} | bgzip > ${MASK_FILE}
    tabix -p bed ${MASK_FILE}
fi

CONTIGS=$(bcftools view -h $VCF | grep "##contig=" | sed 's/.*ID=\([^,>]*\).*/\1/')

POPS=("Group1" "Group2" "Group3")

for POP in "${POPS[@]}"; do
    echo "[INFO] Processing Population: $POP"
    
    SAMPLES=$(grep -w "$POP" ../../Fine-scale-Structure/final_group/group_info.txt | cut -f1 | tr '\n' ',' | sed 's/,$//')
    
    for CHROM in $CONTIGS; do
        echo "[INFO] Converting $POP on $CHROM..."
        
        smc++ vcf2smc \
            --mask $MASK_FILE \
            --cores 60 \
            $VCF \
            $OUT_DIR/${POP}.${CHROM}.smc.gz \
            $CHROM \
            ${POP}:${SAMPLES}
    done
done

for POP in "${POPS[@]}"; do
    echo "[INFO] Estimating Ne for $POP..."
    smc++ estimate $MUT_RATE $OUT_DIR/${POP}.*.smc.gz \
        --base $POP \
        -o $OUT_DIR/estimate_$POP/
done

echo "[INFO] Plotting results..."
smc++ plot $OUT_DIR/Ne_history_combined.pdf $OUT_DIR/estimate_*/*.final.json -g $GENERATION -c
