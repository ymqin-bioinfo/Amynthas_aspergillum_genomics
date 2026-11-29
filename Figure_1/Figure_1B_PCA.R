library(data.table)
library(tidyverse)
library(ggrepel)
library(ggforce)

pca_plot_df <- fread("../datasets/Fig1B_PCA_output.txt")

pc1_var <- pca_plot_df$PC1_var[1]
pc2_var <- pca_plot_df$PC2_var[1]

my_pca_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

ggplot(pca_plot_df, aes(x = PC1, y = PC2, fill = Group, shape = Group)) +
  geom_mark_ellipse(
    aes(fill = Group, color = Group),
    alpha = 0.15,
    expand = unit(4, "mm"),
    linewidth = 0.8,
    show.legend = FALSE
  ) +
  geom_point(size = 3.5, stroke = 0.5, color = "black") +
  scale_fill_manual(values = my_pca_colors) +
  scale_color_manual(values = my_pca_colors) +
  scale_shape_manual(values = c(
    "Group1" = 22,
    "Group2" = 23,
    "Group3" = 24,
    "OutGroup" = 25
  )) +
  guides(fill = guide_legend(override.aes = list(size = 4, stroke = 0.5))) +
  labs(
    x = paste0("PC1 (", pc1_var, "%)"),
    y = paste0("PC2 (", pc2_var, "%)"),
    title = "PCA with Population Clustering (ggforce scheme)"
  ) +
  theme_bw() +
  theme(
    panel.grid = element_blank(),
    text = element_text(color = "black"),
    axis.title = element_text(face = "bold", size = 12),
    axis.text = element_text(color = "black"),
    legend.title = element_text(face = "bold"),
    legend.text = element_text(size = 10),
    plot.title = element_text(hjust = 0.5, face = "bold", size = 14)
  )

ggsave("./Fig1B_PCA_ggforce_final.pdf", width = 8, height = 6.5)