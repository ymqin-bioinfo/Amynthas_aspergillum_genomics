#!/bin/bash
#SBATCH --job-name=GeneticLoad
#SBATCH --partition=master
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=40G
#SBATCH --output=snpeff.out
#SBATCH --error=snpeff.err

# Path definitions
bin_dir="path/to/snpEff"
VCF="ew.no_star.vcf.gz"
G_INFO="group_info.txt"
VCF_IN="ew.final.asp_48_popgen.vcf.gz"

module load Omic_Analysis/bcftools-1.22

# Filter out spanning deletion alleles ('*') and index VCF
bcftools view -e 'ALT == "*"' "$VCF_IN" -Oz -o "$VCF"
tabix -p vcf "$VCF"

# Step 1: Run snpEff annotation with pre-built local database
echo "Step 1: Running snpEff Annotation..."
java -Xmx32g -jar "${bin_dir}/snpEff.jar" \
    -c ./local_snpEff.config \
    -v Earthworm \
    "$VCF" | bgzip -c > ew.annotated.vcf.gz

# Step 2: Index annotated VCF
tabix -p vcf ew.annotated.vcf.gz

# Step 3: Extract variant annotations and sample genotypes
echo "Step 2: Extracting data with bcftools..."
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%INFO/ANN[\t%GT]\n' ew.annotated.vcf.gz > genotype_ann_table.txt

# Step 4: Calculate genetic load
echo "Step 3: Calculating Genetic Load..."
python3 calculate_load_final.py "$G_INFO" genotype_ann_table.txt
