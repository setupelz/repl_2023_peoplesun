# Sample frame, stage B: household counts behind Fig. 2 and Table 4, summed over the H3 grid.
#
# Input: Data/processed/nigeria_h3polyg_sf.gpkg, written by 01_build_sample_grid.R
#   (set PSN_FRAME_GRID to use another copy, e.g. the authors' archived grid of 19 Nov 2021).
# Outputs (both ship; they are the only sample-frame inputs of 03_make_fig2_table4.R):
#   Data/processed/frame_fig2_households.csv    30 rows: zone x category, all households and
#     households in cells AtlasAI classes as electrified (Fig. 2 bars and percentages)
#   Data/processed/frame_table4_households.csv  12 rows: households in electrified cells
#     outside the urban core in the three sampled zones (Table 4 Households column)

suppressPackageStartupMessages({ library(dplyr); library(sf) })

grid_path <- Sys.getenv("PSN_FRAME_GRID",
                        file.path("Data", "processed", "nigeria_h3polyg_sf.gpkg"))
if (!file.exists(grid_path)) stop("Grid not found: ", grid_path, " (run Code/01_build_sample_grid.R)")
layer <- st_layers(grid_path)$name[1]

grid <- st_read(grid_path, quiet = TRUE,
                query = sprintf('SELECT zone, strata, elec, hhs FROM "%s"', layer))
grid <- as.data.frame(grid)[, c("zone", "strata", "elec", "hhs")]
stopifnot(!anyNA(grid$zone), !anyNA(grid$strata))

# Authors' Fig. 2 code (paper1.R): group_by(zone, strata), tothhs = sum(hhs),
# elechhs = sum(hhs * (elec == "Electrified")); cells without AtlasAI data count in tothhs only.
fig2 <- grid %>%
  group_by(zone, strata) %>%
  summarise(tothhs = sum(hhs, na.rm = TRUE),
            elechhs = sum(hhs * as.numeric(elec %in% "Electrified"), na.rm = TRUE),
            .groups = "drop") %>%
  arrange(zone, strata)

# Authors' sampling.R: electrified cells with households, urban core excluded, three zones.
table4 <- grid %>%
  filter(zone %in% c("North Central", "North West", "South South"),
         strata != "Urban core", elec %in% "Electrified", hhs > 0) %>%
  group_by(zone, strata) %>%
  summarise(hhs = sum(hhs), .groups = "drop") %>%
  arrange(zone, strata)

stopifnot(nrow(fig2) == 30, nrow(table4) == 12)
write.csv(fig2, file.path("Data", "processed", "frame_fig2_households.csv"), row.names = FALSE)
write.csv(table4, file.path("Data", "processed", "frame_table4_households.csv"), row.names = FALSE)
cat("Cells:", nrow(grid), " Households:", format(sum(grid$hhs, na.rm = TRUE), big.mark = ","), "\n")
cat("Written: Data/processed/frame_fig2_households.csv, frame_table4_households.csv\n")
