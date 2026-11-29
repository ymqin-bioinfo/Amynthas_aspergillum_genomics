library(ggplot2)
library(dplyr)
library(data.table)
library(gridExtra)

my_pca_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

pi_summary <- fread("../datasets/Fig1E_group_pi.txt")

p1 <- ggplot(pi_summary, aes(x = reorder(Group, -mean_pi), y = mean_pi, fill = Group)) +
  geom_bar(stat = "identity", width = 0.6, color = "black", linewidth = 0.3) +
  geom_errorbar(aes(ymin = mean_pi - se_pi, ymax = mean_pi + se_pi), width = 0.2) +
  scale_fill_manual(values = my_pca_colors) +
  labs(
    title = "Nucleotide Diversity (theta_pi)",
    y = expression(paste("Nucleotide Diversity (", theta[pi], ")")),
    x = ""
  ) +
  theme_classic() +
  theme(
    legend.position = "none",
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

ld_plot_df <- fread("../datasets/Fig1E_LD_Decay_Comparison.txt")
ld_plot_df[, Group := factor(Group, levels = c("Group1", "Group2", "Group3"))]

ld_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2" = "#ED0000FF",
  "Group3" = "#0099B4FF"
)

p2 <- ggplot(ld_plot_df, aes(x = Dist_kb, y = r2, color = Group)) +
  geom_line(linewidth = 0.9) +
  scale_color_manual(values = ld_colors, name = NULL) +
  coord_cartesian(xlim = c(0, 500), ylim = c(0, 0.516901024899519), expand = FALSE) +
  labs(
    title = "LD decay",
    x = "Distance(Kb)",
    y = expression(r^{2})
  ) +
  theme_classic(base_size = 12) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 14, color = "black"),
    axis.title = element_text(face = "bold", size = 12, color = "black"),
    axis.text = element_text(color = "black"),
    legend.position = c(0.88, 0.85),
    legend.background = element_blank(),
    legend.key = element_blank(),
    legend.text = element_text(size = 10)
  )

p <- arrangeGrob(p2, p1, ncol = 2)
grid.arrange(p2, p1, ncol = 2)

ggsave(filename = "./Fig1E_pi_LD_comp.pdf", plot = p, width = 10, height = 5)
