import sys
import pandas as pd
import subprocess

# 参数输入
group_file = sys.argv[1]
table_file = sys.argv[2]

# 1. 加载分组并自动识别外群
print("Loading group information...")
g_df = pd.read_csv(group_file, sep='\s+') # 支持空格或制表符
# 提取外群 ID 列表 (Group 为 OutGroup 的行)
outgroup_samples = g_df[g_df.iloc[:, 1] == "OutGroup"].iloc[:, 0].tolist()
# 提取目标样本 ID 列表 (非 OutGroup 的行)
target_samples = g_df[g_df.iloc[:, 1] != "OutGroup"].iloc[:, 0].tolist()
sample_to_group = dict(zip(g_df.iloc[:, 0], g_df.iloc[:, 1]))

print(f"Detected OutGroups: {outgroup_samples}")
print(f"Targeting {len(target_samples)} samples for genetic load analysis.")

# 2. 定义变异分类 (增强版 LoF 列表)
lof_set = {
    'stop_gained', 'stop_lost', 'start_lost', 'frameshift_variant', 
    'splice_acceptor_variant', 'splice_donor_variant'
}
mis_set = {'missense_variant', 'inframe_insertion', 'inframe_deletion'}
syn_set = {'synonymous_variant'}

# 初始化统计字典
stats = {s: {'syn_hom':0, 'syn_het':0, 'mis_hom':0, 'mis_het':0, 'lof_hom':0, 'lof_het':0} for s in target_samples}

# 3. 获取 VCF 中的列顺序
print("Mapping VCF sample columns...")
# 注意：这里请确保你的 VCF 文件名正确，或者作为参数传入
vcf_samples = subprocess.check_output(f"bcftools query -l ew.annotated.vcf.gz", shell=True).decode().split()
sample_col_idx = {s: i + 5 for i, s in enumerate(vcf_samples)}

# 检查所有外群和目标样本是否都在 VCF 中
for s in outgroup_samples + target_samples:
    if s not in sample_col_idx:
        print(f"Warning: Sample {s} not found in VCF columns!")

# 4. 遍历处理数据
print("Processing variants and polarizing with outgroups...")
with open(table_file, 'r') as f:
    for line in f:
        cols = line.strip().split('\t')
        if len(cols) < 5: continue

        # 提取 SnpEff 注释 (ANN 字段)
        ann_parts = cols[4].split('|')
        if len(ann_parts) < 2: continue
        effect = ann_parts[1]

        # --- A. 确定共识祖先态 (Polarization) ---
        try:
            # 提取所有外群样本的基因型
            og_gts = [cols[sample_col_idx[og]].split(':')[0] for og in outgroup_samples]
            
            # 核心逻辑：只有外群一致且纯合时，才确定方向
            if all(gt == '0/0' for gt in og_gts):
                der = '1'  # 祖先是 0，衍生是 1
            elif all(gt == '1/1' for gt in og_gts):
                der = '0'  # 祖先是 1，衍生是 0
            else:
                # 外群之间有冲突或杂合/缺失，跳过此位点
                continue 
        except KeyError:
            continue

        # --- B. 分类 ---
        cat = None
        if effect in lof_set: cat = 'lof'
        elif effect in mis_set: cat = 'mis'
        elif effect in syn_set: cat = 'syn'
        if not cat: continue

        # --- C. 统计目标样本的衍生态数量 ---
        for s in target_samples:
            idx = sample_col_idx[s]
            gt = cols[idx].split(':')[0]
            if './.' in gt: continue

            # 统计样本中衍生态 (der) 的数量
            der_count = gt.replace('|', '/').split('/').count(der)
            
            if der_count == 2:
                stats[s][f'{cat}_hom'] += 1
            elif der_count == 1:
                stats[s][f'{cat}_het'] += 1

# 5. 整合结果并保存
print("Saving results...")
res_df = pd.DataFrame.from_dict(stats, orient='index')
res_df['Group'] = res_df.index.map(sample_to_group)
res_df.to_csv("genetic_load_results.csv")
print("Analysis complete. Output: genetic_load_results.csv")
