library(MCMCtreeR)
library(data.table)
library(dplyr)

# Read divergence time tree with median ages and HPD intervals
phy <- readMCMCtree("../datasets/Fig2A_FigTree.tre", from.file=TRUE)


pdf("./Fig2A_mcmctree_refined.pdf", width = 10, height = 7)

# Scale ages from 100 Ma units to Ma and plot with geological timescale
MCMC.tree.plot(
  phy, 
  MCMC.chain = NULL,
  time.correction = 100,  
  plot.type = "phylogram", 
  
  cex.age = 0.6,
  cex.labels = 0.8,
  label.offset = 15,
  
  scale.res = c("Eon", "Period"),
  label.timescale.names = TRUE,
  time.grid = TRUE,
  
  col.tree = "black", 
  col.age = "#4169E190",
  
  tip.color = "black", 
  cex.tips = 0.8,
  
  no.margin = FALSE
)

title("Phylogenetic Divergence Times (Ma)")

dev.off()
