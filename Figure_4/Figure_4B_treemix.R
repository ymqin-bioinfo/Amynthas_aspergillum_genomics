library(RColorBrewer)
library(R.utils)
rm(list=ls())
source("./src/plotting_funcs.R") 


pdf('./Fig4B_TreeMix_m_bt_5.pdf', width = 20, height = 6)
  
  # 1. 绘制树
  # 如果 plot_tree 导致重叠，可以尝试缩小标签字体 cex
  plot_tree('../datasets/Fig4B_TM_out/TM_out_m5')

  
  dev.off()

