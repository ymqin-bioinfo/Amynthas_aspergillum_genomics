# 1. Load packages
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse)

# 2. Read data
q_matrix <- read.table("../datasets/Fig1C_Asp_ready_for_analysis.3.Q", header = FALSE)
sample_names <- read.table("../datasets/Asp_ready_for_analysis.fam", header = FALSE)$V2
q_matrix$SampleID <- sample_names

# 3. Specify sample order
sample_order <- c(
  "E22A", "E21A", "E23A", "E41A", "E42A", "E43A", "I32A", 
  "I31A", "I33A", "F31A", "G11A", "G12A", "G13A", "D22A", "D23A", "D13A", "D11A", 
  "cc3", "Z14", "b2", "X31", "C22A", "C23A", "G22A", "G21A", "G23A", "I11A", 
  "I13A", "I12A", "I41A", "I42A", "I43A", "E31A", "J12A", "F21A", "H21A", "H22A", 
  "J22A", "J21A", "H13A", "H11A", "H12A", "H32A", "H31A", "H33A"
)

# 4. Reshape to long format & lock stacking order of SampleID and Variable (color components)
df_long <- q_matrix %>%
  filter(SampleID %in% sample_order) %>%
  pivot_longer(cols = starts_with("V"), names_to = "variable", values_to = "value") %>%
  mutate(
    # Lock top-to-bottom order of samples along the y-axis
    SampleID = factor(SampleID, levels = rev(sample_order)),
    # Key modification: lock color stacking order within each sample (bottom: V2 red -> middle: V3 yellow -> top: V1 blue)
    variable = factor(variable, levels = c("V1", "V3", "V2"))
  )

# 5. Color palette (keep mapping consistent)
my_strong_colors <- c(
  "V1" = "#0099B4FF",  # Blue
  "V2" = "#ED0000FF",  # Red
  "V3" = "#EFEA3C"   # Yellow
)

# 6. Plot standalone Admixture bar chart
p_admixture <- ggplot(df_long, aes(x = SampleID, y = value, fill = variable)) +
  geom_bar(stat = "identity", width = 1) +
  scale_fill_manual(values = my_strong_colors) +
  scale_y_continuous(expand = c(0, 0)) + 
  coord_flip() + 
  labs(x = NULL, y = "Admixture Proportion") +
  theme_minimal() +
  theme(
    axis.text.y = element_text(size = 8, face = "bold", color = "black"), # Display sample names
    panel.grid = element_blank(),
    legend.position = "none"
  )

# 7. Save plot

ggsave("Fig1C_Asp_K3_Only_Admixture.pdf", p_admixture, width = 6, height = 10)
