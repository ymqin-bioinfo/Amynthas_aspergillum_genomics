library(phytools)
library(RColorBrewer)
library(data.table)
library(dplyr)

nuc_tree <- read.tree("../datasets/Fig1D_Asp_Tree_Fast.treefile")
mito_tree <- read.tree("../datasets/Fig4A_mt_tree.treefile")
asp_info <- fread("../datasets/group_info.txt") %>% 
  setNames(c("sample", "group"))

common_tips <- intersect(nuc_tree$tip.label, mito_tree$tip.label)
nuc_tree_pruned <- keep.tip(nuc_tree, common_tips)
mito_tree_pruned <- keep.tip(mito_tree, common_tips)

nuc_tree_ultra <- force.ultrametric(nuc_tree_pruned, method="extend")
mito_tree_ultra <- force.ultrametric(mito_tree_pruned, method="extend")

combined_obj <- cophylo(nuc_tree_ultra, mito_tree_ultra, rotate = TRUE)

my_tree_colors <- c(
  "Group1"   = "#EFEA3C", 
  "Group2"   = "#ED0000FF", 
  "Group3"   = "#0099B4FF"  
)

tip_group <- setNames(asp_info$group, asp_info$sample)
link_colors <- sapply(common_tips, function(x) {
  base_col <- my_tree_colors[tip_group[x]]
  return(make.transparent(base_col, 0.7))
})

pdf("./Fig4A.pdf", width = 8, height = 10)

left_tree_samples <- combined_obj$trees[[1]]$tip.label
right_tree_samples <- combined_obj$trees[[2]]$tip.label
cols_left <- my_tree_colors[tip_group[left_tree_samples]]
cols_right <- my_tree_colors[tip_group[right_tree_samples]]

plot(combined_obj, 
     link.type = "straight", 
     link.col = link_colors,
     link.lty = "solid",
     link.lwd = 1,
     ftype = "reg",
     fsize = 0.5,
     use.edge.length = FALSE, 
     ylim = c(0, 1),      
     mar = c(4, 1, 4, 1), 
     pts = FALSE,         
     col = "grey60", 
     main = "Nuclear vs Mitochondrial Genome Discordance")

tiplabels.cophylo(pch = 16, col = cols_left, which = "left", cex = 1.0)
tiplabels.cophylo(pch = 16, col = cols_right, which = "right", cex = 1.0)

legend("bottom", 
       legend = names(my_tree_colors), 
       fill = my_tree_colors, 
       horiz = TRUE, 
       cex = 0.7, 
       bty = "n", 
       inset = c(0, -0.02), 
       xpd = TRUE)

dev.off()
