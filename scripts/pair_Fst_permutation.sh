#!/bin/bash

set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: bash $0 <Group1> <Group2>" >&2
    exit 1
fi

g1="$1"
g2="$2"
pair_name="${g1}_vs_${g2}"

base_dir="./perm_test"
work_dir="${base_dir}/work_${pair_name}"
task_dir="${work_dir}/task_files"
mkdir -p "$task_dir"

vcf="./ew.final.asp_48_popgen.vcf.gz"
group_file="./group_info.txt"
summary_file="${base_dir}/Result_${pair_name}_1000.txt"

bcftools_bin="bcftools"
vcftools_bin="vcftools"

window_size=50000
step_size=10000
n_perm=1000
parallel_jobs=64

awk -v g="$g1" '$2 == g {print $1}' "$group_file" > "${task_dir}/${g1}.list"
awk -v g="$g2" '$2 == g {print $1}' "$group_file" > "${task_dir}/${g2}.list"
cat "${task_dir}/${g1}.list" "${task_dir}/${g2}.list" > "${task_dir}/combined.list"

n1=$(wc -l < "${task_dir}/${g1}.list")
n2=$(wc -l < "${task_dir}/${g2}.list")

if [ "$n1" -eq 0 ] || [ "$n2" -eq 0 ]; then
    echo "Empty sample list for ${g1} or ${g2}" >&2
    exit 1
fi

# Extract compressed subset VCF for faster repeated reading
sub_vcf="${task_dir}/sub_${pair_name}.vcf.gz"
if [ ! -f "$sub_vcf" ]; then
    "$bcftools_bin" view -S "${task_dir}/combined.list" "$vcf" -O z -o "$sub_vcf"
fi

"$vcftools_bin" --gzvcf "$sub_vcf" \
    --weir-fst-pop "${task_dir}/${g1}.list" \
    --weir-fst-pop "${task_dir}/${g2}.list" \
    --fst-window-size "$window_size" \
    --fst-window-step "$step_size" \
    --out "${task_dir}/obs" > /dev/null 2>&1

obs_fst=$(awk '
    NR > 1 && $5 != "nan" && $5 != "-nan" {
        val = ($5 < 0 ? 0 : $5)
        sum += val
        count++
    }
    END { if (count > 0) printf "%.8f\n", sum/count; else print "NA" }
' "${task_dir}/obs.windowed.weir.fst")

run_single_perm() {
    local idx="$1"
    local out_prefix="${task_dir}/job_${idx}"

    shuf "${task_dir}/combined.list" > "${out_prefix}.shuf"
    head -n "$n1" "${out_prefix}.shuf" > "${out_prefix}_g1.list"
    tail -n "$n2" "${out_prefix}.shuf" > "${out_prefix}_g2.list"

    "$vcftools_bin" --gzvcf "$sub_vcf" \
        --weir-fst-pop "${out_prefix}_g1.list" \
        --weir-fst-pop "${out_prefix}_g2.list" \
        --fst-window-size "$window_size" \
        --fst-window-step "$step_size" \
        --out "$out_prefix" > /dev/null 2>&1

    local p_fst
    p_fst=$(awk '
        NR > 1 && $5 != "nan" && $5 != "-nan" {
            val = ($5 < 0 ? 0 : $5)
            sum += val
            count++
        }
        END { if (count > 0) printf "%.8f\n", sum/count; else print "NA" }
    ' "${out_prefix}.windowed.weir.fst" 2>/dev/null)

    printf "%s\n" "${p_fst:-NA}" > "${out_prefix}.fst"
    rm -f "${out_prefix}.shuf" "${out_prefix}_g1.list" "${out_prefix}_g2.list" "${out_prefix}.windowed.weir.fst" "${out_prefix}.log"
}

export -f run_single_perm
export vcftools_bin sub_vcf task_dir n1 n2 window_size step_size

rm -f "${task_dir}"/job_*.fst

if command -v parallel >/dev/null 2>&1; then
    parallel -j "$parallel_jobs" run_single_perm ::: $(seq 1 "$n_perm")
else
    seq 1 "$n_perm" | xargs -I {} -P "$parallel_jobs" bash -c 'run_single_perm "$@"' _ {}
fi

cat "${task_dir}"/job_*.fst > "${task_dir}/all_perm_fst.txt"
rm -f "${task_dir}"/job_*.fst

Rscript -e '
    args <- commandArgs(trailingOnly = TRUE)
    pair_name <- args[1]
    obs <- as.numeric(args[2])
    perm_file <- args[3]
    out_file <- args[4]

    raw_perms <- suppressWarnings(as.numeric(readLines(perm_file)))
    perms <- raw_perms[is.finite(raw_perms)]

    n_valid <- length(perms)
    n_gte <- sum(perms >= obs)
    p_val <- (n_gte + 1) / (n_valid + 1)

    line <- sprintf("%s\t%.6f\t%d\t%d\t%.4e", pair_name, obs, n_valid, n_gte, p_val)
    writeLines(line, con = out_file)
' "$pair_name" "$obs_fst" "${task_dir}/all_perm_fst.txt" "$summary_file"
