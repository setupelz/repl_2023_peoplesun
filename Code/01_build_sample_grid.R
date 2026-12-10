# Sample frame, stage A: build the H3 grid of Nigeria with population, rurality,
# electrification and asset values for every cell.
#
# Reconstructed from the authors' sampling script (Code/original/authors_sampling.R,
# sections "Create hierarchical spatial index" and "Extract data", which were run once in
# April to May 2021 and then commented out) and the November 2021 grouping of URCA classes
# into the categories used in the paper (Table 3, Fig. 2, Table 4).
#
# This stage needs licensed AtlasAI rasters and is not run by run_all.R unless they are present.
# Inputs (Data/raw/sample_frame/, not in the repository; see Code/00_download_inputs.R):
#   worldpop/NGA_population_v1_2_gridded.tif      WorldPop bottom-up v1.2 (download step)
#   urca/URCA.tif                                 Urban-Rural Catchment Areas (download step)
#   atlasai/nigeria_AssetWealth2020.tif           AtlasAI asset wealth index 2020 (licensed)
#   atlasai/nigeria_Electrification_2019_12.tif   AtlasAI electrification, Dec 2019 (licensed)
#   boundaries/gadm36_NGA.gpkg                    GADM 3.6 states, layer gadm36_NGA_1 (download step)
# Zone and household size by state: Data/raw/state_hhsize_dhs2018.csv (ships). GADM 3.6
# with these zones is identical to the authors' zones_states_sf.gpkg.
# Output: Data/processed/nigeria_h3polyg_sf.gpkg (not in the repository: it holds
# every H3 cell of Nigeria with AtlasAI values).
#
# Set PSN_FRAME_STATES="Kogi,Rivers" to build only those states (used to check this script
# against the authors' archived grid; see README).

suppressPackageStartupMessages({
  library(dplyr); library(sf); library(terra); library(exactextractr); library(h3jsr)
})
sf::sf_use_s2(FALSE)

raw <- file.path("Data", "raw", "sample_frame")
out_dir <- file.path("Data", "processed")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

paths <- c(
  wpop   = file.path(raw, "worldpop", "NGA_population_v1_2_gridded.tif"),
  urca   = file.path(raw, "urca", "URCA.tif"),
  asset  = file.path(raw, "atlasai", "nigeria_AssetWealth2020.tif"),
  elec   = file.path(raw, "atlasai", "nigeria_Electrification_2019_12.tif"),
  states = file.path(raw, "boundaries", "gadm36_NGA.gpkg")
)
missing <- paths[!file.exists(paths)]
if (length(missing)) stop("Missing inputs:\n  ", paste(missing, collapse = "\n  "))

hhsize <- read.csv(file.path("Data", "raw", "state_hhsize_dhs2018.csv"))
zones_states_sf <- st_read(paths[["states"]], layer = "gadm36_NGA_1", quiet = TRUE) %>%
  select(state = NAME_1) %>%
  left_join(hhsize %>% select(zone, state, hhsize), by = "state")
if (anyNA(zones_states_sf$hhsize)) stop("State without zone or household size: ",
  paste(zones_states_sf$state[is.na(zones_states_sf$hhsize)], collapse = ", "))

only <- Sys.getenv("PSN_FRAME_STATES")
area_sf <- if (nzchar(only)) {
  filter(zones_states_sf, state %in% strsplit(only, ",")[[1]])
} else zones_states_sf

# Raster values per cell are extracted state by state: one call over all 1.3 million cells
# needs more memory than a laptop has. The cells are the same as from one polyfill of Nigeria.
wpop  <- rast(paths[["wpop"]]);  urca <- rast(paths[["urca"]])
asset <- rast(paths[["asset"]]); elec <- rast(paths[["elec"]])

build_state <- function(st, done) {
  # H3 cells at resolution 8 (about 0.74 km2) whose centres fall inside the state.
  # Original: h3jsr::polyfill(st_union(zones_states_sf), res = 8), 1,334,966 cells.
  h3 <- unique(unlist(h3jsr::polygon_to_cells(filter(zones_states_sf, state == st), res = 8,
                                               simple = TRUE)))
  h3 <- setdiff(h3, done)
  if (!length(h3)) return(NULL)
  # Polygons and centre points; zone, state and household size come from the state that holds
  # the cell's centre point, as in the original.
  polyg <- h3jsr::cell_to_polygon(h3, simple = FALSE)
  names(polyg)[names(polyg) == "h3_address"] <- "h3"
  pts <- h3jsr::cell_to_point(h3, simple = FALSE)
  names(pts)[names(pts) == "h3_address"] <- "h3"
  pts <- st_join(pts, zones_states_sf %>% select(zone, state, hhsize))
  polyg <- polyg %>% left_join(st_drop_geometry(pts) %>% select(h3, zone, state, hhsize), by = "h3")
  # exactextractr, with the summary functions of the original.
  polyg$wpop  <- exact_extract(wpop, polyg, fun = "sum", progress = FALSE)
  polyg$urca  <- exact_extract(urca, st_transform(polyg, crs(urca)), fun = "mode", progress = FALSE)
  polyg$asset <- exact_extract(asset, st_transform(polyg, crs(asset)), fun = "mode", progress = FALSE)
  polyg$elec  <- exact_extract(elec, st_transform(polyg, crs(elec)), fun = "mode", progress = FALSE)
  polyg
}

parts <- list(); done <- character()
for (st in area_sf$state) {
  part <- build_state(st, done)
  if (is.null(part)) next
  done <- c(done, part$h3); parts[[st]] <- part
  cat(st, nrow(part), "cells\n")
}
polyg <- bind_rows(parts)
cat("H3 cells:", nrow(polyg), "\n")

grid <- polyg %>%
  transmute(
    zone, state, h3,
    urca = round(urca),
    elec = round(elec),
    elec = ifelse(elec == 2, "Electrified", "Unelectrified"),
    asset = round(asset),
    wpop = round(wpop),
    hhs = round(wpop / hhsize),
    # Grouping of URCA classes used in the paper (Table 3): 1 to 6 are cities of every size,
    # 7 towns of 20,000 to 50,000 people, then travel time to the nearest city or town.
    # Cells without a URCA value (576, about 4,300 households, all in coastal states)
    # are "Urban core" in the authors' grid; the rule that put them there is not in the archive.
    strata = case_when(
      is.na(urca)     ~ "Urban core",
      urca %in% 1:6   ~ "Urban core",
      urca == 7       ~ "Town",
      urca %in% 8:9   ~ "<1hr to large city",
      urca %in% 10:11 ~ "<1hr to int. city",
      urca %in% 12:30 ~ "<1hr to small city/town+"
    )
  )

out <- file.path(out_dir, if (nzchar(only)) "nigeria_h3polyg_subset.gpkg" else "nigeria_h3polyg_sf.gpkg")
st_write(grid, out, delete_dsn = TRUE, quiet = TRUE)
cat("Written:", out, "\n")
