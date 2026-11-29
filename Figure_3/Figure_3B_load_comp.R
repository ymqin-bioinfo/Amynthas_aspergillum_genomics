library(ggpubr)
library(tidyverse)

rm(list = ls())

my_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

plot_group_order <- c("Group1", "Group2", "Group3")

fig3b_data <- read_tsv("../datasets/Fig3B_genetic_load_data.txt", show_col_types = FALSE) %>%
  mutate(Group = factor(Group, levels = plot_group_order))

my_comparisons <- list(
  c("Group1", "Group2"),
  c("Group2", "Group3"),
  c("Group1", "Group3")
)

p <- ggplot(fig3b_data, aes(x = Group, y = ratio, fill = Group)) +
  geom_boxplot(outlier.shape = NA, width = 0.5, linewidth = 0.6, alpha = 0.8) +
  geom_jitter(width = 0.1, size = 1.2, alpha = 0.4) +
  scale_fill_manual(values = my_colors) +
  theme_classic(base_size = 14) +
  labs(subtitle = "D. Missense / Synonymous Ratio", x = NULL, y = "Ratio") +
  stat_compare_means(
    comparisons = my_comparisons,
    label = "p.signif",
    method = "wilcox.test",
    step.increase = 0.10,
    tip.length = 0.02
  ) +
  theme(plot.subtitle = element_text(face = "bold", size = 16))

ggsave("./Fig3B.pdf", plot = p, width = 6, height = 5)
