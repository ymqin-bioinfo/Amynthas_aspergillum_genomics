library(ggplot2)
library(dplyr)
library(scales)

# Group color palette
my_colors <- c(
  "Group1" = "#EFEA3C",
  "Group2"         = "#ED0000FF",
  "Group3"    = "#0099B4FF"
)

# Load combined SMC++ effective population size history
ne_data <- read.csv("../datasets/Fig2B_Ne_history_combined.csv")
p_ne <- ggplot(ne_data, aes(x = x, y = y, color = label)) +
  geom_step(linewidth = 1) +
  
  scale_x_log10(
    breaks = trans_breaks("log10", function(x) 10^x),
    labels = trans_format("log10", math_format(10^.x))
  ) +
  scale_y_log10(
    breaks = trans_breaks("log10", function(x) 10^x),
    labels = trans_format("log10", math_format(10^.x))
  ) +
  
  scale_color_manual(values = my_colors) +
  
  coord_cartesian(xlim = c(5e3, 1e6)) + 
  
  annotation_logticks() + 
  theme_classic() +
  labs(
    x = "Years Before Present (u = 2.1e-9)",
    y = expression(Effective~Population~Size~(N[e])),
    title = "Demographic History (SMC++)",
    color = "Group"
  ) +
  theme(
    legend.position = "right",
    panel.border = element_rect(color = "black", fill = NA, linewidth = 1),
    axis.title = element_text(face = "bold"),
    plot.title = element_text(hjust = 0.5, face = "bold", size = 14)
  )

ggsave("./Fig2B_SMCC_results.pdf")
