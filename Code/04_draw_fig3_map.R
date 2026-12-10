# Fig. 3 (map of the household sample), redrawn in R. Not run by run_all.R.
#
# The published map was laid out in QGIS (project datavis.qgz, layout "fullimage", 16 Nov 2021):
# household GPS points with a point-cluster renderer labelled by the number of households, the
# AtlasAI electrification raster as basemap, and the unsampled zones shaded dark grey. This
# script redraws it from enumeration-area locations instead of household GPS: each EA is placed
# at the centre of its H3 cell and moved by a random offset of up to 10 km, and EAs whose moved
# points fall within 30 km of each other are drawn as one labelled point. The published points
# were jittered by up to 10 km (caption); that jitter step is not in the archive.
# It does not reproduce the QGIS rendering pixel for pixel.
#
# Inputs, none of which are in the repository:
#   PSN_EA_KEY_RESTRICTED   authors' EA key with H3 ids (eaidgeokey_eas.csv): locates the EAs
#   Data/raw/sample_frame/atlasai/nigeria_Electrification_2019_12.tif   (licensed)
#   Data/raw/sample_frame/boundaries/gadm36_NGA.gpkg   (GADM 3.6, download step)
#   Data/raw/survey/peoplesun_hh_anon.csv   (households per EA; ships)
# Output: Data/processed/fig3_sample_map.png (kept out of the repository because the
#   basemap is AtlasAI data).

suppressPackageStartupMessages({
  library(dplyr); library(sf); library(terra); library(h3jsr); library(ggplot2)
})
sf::sf_use_s2(FALSE)

key_path <- Sys.getenv("PSN_EA_KEY_RESTRICTED")
elec_path <- file.path("Data", "raw", "sample_frame", "atlasai", "nigeria_Electrification_2019_12.tif")
states_path <- file.path("Data", "raw", "sample_frame", "boundaries", "gadm36_NGA.gpkg")
need <- c(key_path, elec_path, states_path)
if (!nzchar(key_path) || !all(file.exists(need))) {
  cat("Fig. 3 skipped: needs the restricted EA key (PSN_EA_KEY_RESTRICTED), the AtlasAI raster",
      "and the state boundaries.\n")
  quit(save = "no", status = 0)
}

states <- st_read(states_path, layer = "gadm36_NGA_1", quiet = TRUE) %>%
  select(state = NAME_1) %>%
  left_join(read.csv(file.path("Data", "raw", "state_hhsize_dhs2018.csv")), by = "state")
stopifnot(!anyNA(states$zone))
zones <- states %>% group_by(zone) %>% summarise(.groups = "drop")
sampled_zones <- c("North Central", "North West", "South South")

hh_per_ea <- read.csv(file.path("Data", "raw", "survey", "peoplesun_hh_anon.csv")) %>% count(eaid, name = "hh")
ea <- read.csv(key_path) %>% select(eaid, h3) %>% inner_join(hh_per_ea, by = "eaid")
stopifnot(nrow(ea) == 225, sum(ea$hh) == 3599)

set.seed(20211116)  # date of the QGIS layout
pts <- h3jsr::cell_to_point(ea$h3, simple = FALSE) %>%
  st_transform(32632) %>%
  mutate(eaid = ea$eaid, hh = ea$hh)
xy <- st_coordinates(pts)
r <- 10000 * sqrt(runif(nrow(xy))); a <- runif(nrow(xy), 0, 2 * pi)
pts <- st_as_sf(data.frame(eaid = pts$eaid, hh = pts$hh,
                           x = xy[, 1] + r * cos(a), y = xy[, 2] + r * sin(a)),
                coords = c("x", "y"), crs = 32632)

cl <- cutree(hclust(dist(st_coordinates(pts)), method = "single"), h = 30000)
clusters <- pts %>% mutate(cl = cl) %>% group_by(cl) %>%
  summarise(hh = sum(hh), .groups = "drop") %>% st_centroid() %>% st_transform(4326)

# The AtlasAI raster is in Web Mercator (about 1.9 km cells); drawn in WGS 84 like the boundaries.
elec <- project(rast(elec_path), "EPSG:4326", method = "near")
elec_df <- as.data.frame(elec, xy = TRUE)
names(elec_df)[3] <- "v"
elec_df <- filter(elec_df, round(v) == 2)

p <- ggplot() +
  geom_sf(data = zones, fill = "grey95", colour = "grey40", linewidth = 0.3) +
  geom_tile(data = elec_df, aes(x, y), fill = "yellow") +
  geom_sf(data = filter(zones, !zone %in% sampled_zones), fill = "grey30", colour = NA, alpha = 0.8) +
  geom_sf(data = states, fill = NA, colour = "grey60", linewidth = 0.15) +
  geom_sf(data = zones, fill = NA, colour = "grey20", linewidth = 0.4) +
  geom_sf(data = clusters, shape = 21, fill = "steelblue", colour = "white", size = 6) +
  geom_sf_text(data = clusters, aes(label = hh), size = 2.2, colour = "white") +
  theme_void()

out <- file.path("Data", "processed", "fig3_sample_map.png")
dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
ggsave(out, p, width = 8, height = 7, dpi = 300, bg = "white")
cat("Written:", out, " clusters:", nrow(clusters), " households:", sum(clusters$hh), "\n")
