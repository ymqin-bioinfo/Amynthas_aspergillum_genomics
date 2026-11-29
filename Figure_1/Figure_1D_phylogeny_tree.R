library(ggtree)
library(ggplot2)
library(data.table)
library(dplyr)
library(ggnewscale)

# 1. Data preparation
tree <- read.tree("../datasets/Fig1D_Asp_Tree_Fast.treefile")
sample_info <- fread("../datasets/group_info.txt") %>% setNames(c("sample", "group"))

my_pca_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

# 2. Plotting: align tip points and labels to the outermost circle
max_x <- max(fortify(tree)$x)
point_pos <- max_x * 1.1
label_pos <- max_x * 1.15

p <- ggtree(tree, layout = "circular") %<+% sample_info +
  geom_tiplab(align = TRUE, linetype = "dotted", linesize = 0.3, size = 0, color = "grey") +
  geom_tippoint(aes(color = group, x = point_pos), size = 3) +
  geom_tiplab(aes(x = label_pos), align = FALSE, size = 3) +
  scale_color_manual(values = my_pca_colors) +
  theme(legend.position = "right") +
  xlim(0, max_x * 1.5)

ggsave("Fig1D_genome_SNP_circular_aligned.pdf", p, width = 10, height = 10)
