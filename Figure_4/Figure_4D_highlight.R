library(data.table)
library(dplyr)
library(ggplot2)
library(ggrepel)
library(patchwork)

plot_focus_data<-fread("../datasets/Fig4D_data.txt")
top_xpclr_ids <- plot_focus_data %>% 
  filter(Is_Target == "Metabolic/Mito") %>% 
  slice_head(n = 2) %>% pull(GeneID_short)

top_fdm_ids <- plot_focus_data %>% 
  filter(Is_Target == "Metabolic/Mito") %>% 
  arrange(desc(real_max_fdM)) %>% 
  slice_head(n = 2) %>% pull(GeneID_short)

label_targets <- unique(c(top_xpclr_ids, top_fdm_ids, "Pas40G001060"))

p_main <- ggplot(plot_focus_data, aes(x = Rank, y = max_xpclr)) +
  geom_area(fill = "grey92", alpha = 0.5) +
  geom_line(color = "grey75", linewidth = 0.5) +
  
  annotate("rect", xmin = 0, xmax = 50, ymin = 0, ymax = Inf, 
           fill = "#edf6f9", alpha = 0.4) +
  
  geom_point(data = filter(plot_focus_data, Is_Target == "Metabolic/Mito"),
             aes(size = max_fst, fill = real_max_fdM), 
             shape = 21, color = "black", stroke = 0.3) +
  
  geom_text_repel(data = filter(plot_focus_data, GeneID_short %in% label_targets),
                  aes(label = Combined_Label), 
                  size = 3.2, 
                  fontface = "bold", 
                  family = "Arial",
                  box.padding = 1.2,    
                  point.padding = 0.5,
                  segment.color = "grey30", 
                  segment.linewidth = 0.4,
                  max.overlaps = Inf,      
                  force = 10,             
                  arrow = arrow(length = unit(0.01, "npc")), 
                  nudge_y = 2) +         
  
  scale_fill_distiller(palette = "RdYlBu", name = expression(bold(Introgression~(italic(f)[dM])))) +
  scale_size_continuous(range = c(3, 9), 
                        name = expression(bold(Differentiation~(italic(F)[ST])))) +
  theme_classic() +
  labs(title = "Selection Peaks and Introgression Hotspots",
       subtitle = "Labeled: Top 2 XP-CLR, Top 2 fdm, and Key Mitonuclear Candidates",
       y = "Selection Intensity (max XP-CLR)", x = NULL) +
  theme(
    axis.text.x = element_blank(), 
    axis.ticks.x = element_blank(),
    plot.title = element_text(size = 14, face = "bold", family = "Arial"),
    legend.text = element_text(family = "Arial"),
    legend.title = element_text(family = "Arial")
  )


ggsave("./Fig4D_Target_Highlights.pdf", plot = p_main, device = cairo_pdf, width = 10, height = 7.5)
