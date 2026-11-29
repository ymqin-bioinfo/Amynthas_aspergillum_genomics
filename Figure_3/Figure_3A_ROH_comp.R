library(ggpubr)
library(tidyverse)

rm(list = ls())

my_pca_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

plot_group_order <- c("Group1", "Group2", "Group3")

fig3a_data <- read_tsv("../datasets/Fig3A_ROH_data.txt", show_col_types = FALSE) %>%
  mutate(Group = factor(Group, levels = plot_group_order))

my_comparisons <- combn(levels(fig3a_data$Group), 2, simplify = FALSE)

p <- ggplot(fig3a_data, aes(x = Group, y = F_ROH, fill = Group)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.8, width = 0.6) +
  geom_jitter(width = 0.2, alpha = 0.4, size = 1.5) +
  scale_fill_manual(values = my_pca_colors) +
  stat_compare_means(
    comparisons = my_comparisons,
    label = "p.format",
    method = "wilcox.test",
    step.increase = 0.1
  ) +
  labs(
    y = expression(Inbreeding~Coefficient~(italic(F)[ROH])),
    x = NULL
  ) +
  theme_bw() +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_text(angle = 45, hjust = 1, color = "black"),
    legend.position = "none"
  )

ggsave("./Fig3A.pdf", plot = p, width = 6, height = 5)
