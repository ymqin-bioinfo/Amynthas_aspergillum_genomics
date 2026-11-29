library(ggplot2)
library(dplyr)
library(patchwork)
library(data.table)

# 1. 读入合并后的表
fig4c_merged_data <- fread("../datasets/Fig4C_keyword_merged.txt")

# 2. 提取唯一的关键词统计表（供柱状图层使用，防止重复叠加）
summary_df <- fig4c_merged_data %>%
  distinct(word, n, median_fdm, percentage) %>%
  arrange(n, word) %>%
  mutate(word = factor(word, levels = unique(word)))

# 3. 将相同的 factor 顺序应用到明细表（供箱线图层使用）
raw_df <- fig4c_merged_data %>%
  mutate(word = factor(word, levels = levels(summary_df$word)))

# 4. 左图：功能富集频率
p_freq <- ggplot(summary_df, aes(x = word, y = n, fill = n)) +
  geom_col(color = "black", linewidth = 0.4, width = 0.75) +
  coord_flip() +
  scale_fill_gradientn(
    colors = c("#fee090", "#fdae61", "#f46d43", "#d73027"),
    name = "Gene Count"
  ) +
  theme_bw() +
  theme(
    panel.grid = element_blank(),
    axis.text.y = element_text(size = 10, face = "bold", color = "black"),
    axis.title = element_text(size = 11, face = "bold"),
    legend.position = "none"
  ) +
  labs(x = "Biological Keywords", y = "Number of Genes") +
  geom_text(
    aes(label = paste0(n, " (", round(percentage, 1), "%)")),
    hjust = -0.1, size = 3, fontface = "bold"
  ) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.25)))

# 5. 右图：fdM 分布（底层中位数柱状图 + 上层箱线图）
p_fdm <- ggplot() +
  geom_col(
    data = summary_df,
    aes(x = word, y = median_fdm, fill = median_fdm),
    color = "black", linewidth = 0.4, width = 0.75, alpha = 0.8
  ) +
  geom_boxplot(
    data = raw_df,
    aes(x = word, y = real_max_fdM),
    width = 0.25, outlier.size = 0.5, color = "black", fill = "white", alpha = 0.6
  ) +
  coord_flip() +
  scale_fill_distiller(
    palette = "Blues",
    direction = 1,
    name = expression(bold(italic(f)[dM]))
  ) +
  theme_bw() +
  theme(
    panel.grid = element_blank(),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),
    axis.title.y = element_blank(),
    axis.title.x = element_text(size = 11, face = "bold")
  ) +
  labs(y = expression(bold(Introgression~Intensity~(italic(f)[dM]))))

# 6. 拼接并保存
final_fig4D <- p_freq + p_fdm +
  plot_layout(widths = c(2, 1)) +
  plot_annotation(
    theme = theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5))
  )

print(final_fig4D)
ggsave("./Fig4C.keyword.freq.pdf", plot = final_fig4D, width = 11, height = 6.5)
