library(ggpubr)
library(data.table)
library(patchwork)
library(tidyverse)
rm(list=ls())

my_colors <- c(
  "OutGroup" = "#818080",
  "Group1"   = "#EFEA3C",
  "Group2"   = "#ED0000FF",
  "Group3"   = "#0099B4FF"
)

fig3c_data <- fread("../datasets/Fig3C_pi_cor.txt")
ggplot(fig3c_data, aes(x = mean_pi, y = mis_hom)) +
  geom_jitter(aes(color = Group), size = 3, alpha = 0.7, width = 0.00005) +
  geom_smooth(method = "lm", color = "black", linetype = "dashed", fill = "gray90") +
  stat_cor(method = "pearson", label.x.npc = "right") +
  scale_color_manual(values = my_colors) +
  labs(x = expression(Nucleotide~Diversity~(italic(pi))),
       y = "Number of Homozygous Missense Variants",
       title = "Genetic Diversity vs. Mutational Load") +
  theme_bw() +
  theme(panel.grid = element_blank())

ggsave("./Fig3C.pdf")
