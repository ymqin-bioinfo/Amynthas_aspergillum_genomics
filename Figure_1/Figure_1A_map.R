library(data.table)
library(readxl)
library(tidyverse)
library(sf)
library(terra)
library(ggplot2)
library(ggspatial)
library(tidyterra)

options(bitmapType = "cairo")
rm(list = ls())

# Spatial layers
chn_sf <- st_read("../datasets/CHN_map/gadm41_CHN_2.json", quiet = TRUE) |>
  st_as_sf()
gx_sf <- subset(chn_sf, NAME_1 == "Guangxi")

river_l5 <- read_sf("../datasets/CHN_map/CHN_river.shp")
gx_sf_trans <- st_transform(gx_sf, st_crs(river_l5))
river_gx <- suppressWarnings(st_intersection(river_l5, gx_sf_trans))


samples_sf <- readRDS("../datasets/Fig1A_sample_sites.RDS")

# Figure 1A: Sampling sites in Guangxi
p_fig1a <- ggplot() +
  geom_sf(
    data = gx_sf,
    fill = "#f8f9fa",
    color = "#2c3e50",
    linewidth = 0.5
  ) +
  geom_sf(
    data = river_gx,
    color = "#8ecae6",
    linewidth = 0.35,
    alpha = 0.8,
    linetype = "solid"
  ) +
  geom_sf(
    data = samples_sf,
    color = "#e63946",
    size = 4.0,
    alpha = 0.25
  ) +
  geom_sf(
    data = samples_sf,
    fill = "#e63946",
    shape = 21,
    color = "#ffffff",
    stroke = 0.5,
    size = 2.5
  ) +
  annotation_scale(
    location = "bl",
    width_hint = 0.2,
    text_size = 7.5,
    style = "ticks",
    line_width = 0.5,
    text_col = "black"
  ) +
  annotation_north_arrow(
    location = "tl",
    which_north = "true",
    height = unit(0.7, "cm"),
    width = unit(0.7, "cm"),
    pad_x = unit(0.3, "cm"),
    pad_y = unit(0.3, "cm"),
    style = north_arrow_orienteering(
      fill = c("black", "white"),
      line_col = "black",
      text_col = "black",
      text_size = 7
    )
  ) +
  coord_sf(expand = FALSE) +
  theme_bw(base_size = 11) +
  theme(
    legend.position = "none",
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.8),
    panel.background = element_rect(fill = "#ffffff"),
    text = element_text(family = "sans", color = "black"),
    axis.title = element_text(size = 10, face = "bold", color = "black"),
    axis.text = element_text(size = 8, color = "black"),
    axis.ticks = element_line(color = "black", linewidth = 0.4),
    plot.title = element_text(size = 12, face = "bold", hjust = 0.5, color = "black", margin = margin(b = 8))
  ) +
  labs(
    x = "Longitude (°E)",
    y = "Latitude (°N)"
  )

ggsave("./Fig1A_sample_site_map.pdf", plot = p_fig1a, width = 7, height = 6)
