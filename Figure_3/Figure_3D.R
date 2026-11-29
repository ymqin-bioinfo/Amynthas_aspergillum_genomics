library(data.table)
library(ggpubr)
library(patchwork)
library(tidyverse)
rm(list=ls())


my_colors <- c(
  "OutGroup" = "#818080",
  "Group1"   = "#EFEA3C",
  "Group2"   = "#ED0000FF",
  "Group3"   = "#0099B4FF"
)

fig3d_data <- fread("../datasets/Fig3D_FROH_LoF.txt")

ggplot(fig3d_data, aes(x = F_ROH, y = lof_hom)) +
  geom_point(aes(color = Group), size = 3, alpha = 0.7) +
  geom_smooth(method = "lm", color = "black", linetype = "dashed") +
  stat_cor(method = "pearson") +
  scale_color_manual(values = my_colors) +
  labs(x = expression(Inbreeding~Coefficient~(italic(F)[ROH])),
       y = "Number of Homozygous LoF Variants") +
  theme_bw()
ggsave("./Fig3D.pdf")
