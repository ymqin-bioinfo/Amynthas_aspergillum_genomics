library(data.table)
library(dplyr)
library(ggplot2)
library(ggrepel)

options(bitmapType = "cairo")

plot_data_annotated <- fread("../datasets/Fig4E_data.txt", na.strings = "NA")
fdM_median_threshold <- unique(plot_data_annotated$fdM_threshold)[1]

ggplot(plot_data_annotated, aes(x = max_xpclr, y = real_max_fdM)) +
  geom_point(
    data = filter(
      plot_data_annotated,
      Category == "Double Significant (Fst+XP-CLR)"
    ),
    aes(size = max_fst),
    alpha = 0.2,
    color = "grey70"
  ) +
  geom_point(
    data = filter(
      plot_data_annotated,
      Category == "Triple Star Genes (Fst+XP-CLR+fdM)"
    ),
    aes(size = max_fst),
    alpha = 0.5,
    color = "#457b9d"
  ) +
  geom_point(
    data = filter(plot_data_annotated, label_type == "Adaptation"),
    aes(size = max_fst),
    color = "#e63946",
    alpha = 0.8,
    stroke = 0.8
  ) +
  geom_hline(
    yintercept = fdM_median_threshold,
    linetype = "dashed",
    color = "red",
    alpha = 0.5
  ) +
  theme_bw() +
  theme(
    panel.grid = element_blank(),
    text = element_text(color = "black", family = "sans"),
    axis.text = element_text(size = 10, face = "bold"),
    axis.title = element_text(size = 11, face = "bold"),
    plot.title = element_text(hjust = 0.5, face = "bold")
  ) +
  labs(
    x = "Selection Intensity (max XP-CLR)",
    y = "Introgression Intensity (max fdM)",
    size = "Differentiation (Fst)",
    title = "Adaptive Introgression & Functional Candidates"
  ) +
  geom_text_repel(
    data = filter(plot_data_annotated, label_type != "None"),
    aes(label = final_label),
    size = 3.2,
    fontface = "bold.italic",
    box.padding = 0.5,
    point.padding = 0.3,
    max.overlaps = 50,
    segment.color = "grey50",
    segment.size = 0.3,
    force = 3
  ) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.15)))

ggsave("./fig4E_selective_genes_noID.pdf", width = 8, height = 5.5)
