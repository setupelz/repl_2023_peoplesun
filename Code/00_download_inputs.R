# Sample frame inputs: download the public rasters and check for the licensed ones.
# Usage, from the repository root: Rscript Code/00_download_inputs.R
# Writes to Data/raw/sample_frame/ (not in the repository). Only stage A of the sample frame
# (Code/01_build_sample_grid.R) needs these files; run_all.R does not.
#
#   WorldPop Nigeria bottom-up population v1.2 (Bondarenko et al. 2020), CC BY-SA 4.0
#     https://data.worldpop.org/repo/wopr/NGA/population/v1.2/
#   Urban-Rural Catchment Areas (Cattaneo, Nelson and McMenomy 2021), figshare
#     doi:10.6084/m9.figshare.12579572.v4 (global raster; stage A reads it in its own CRS)
#   AtlasAI asset wealth index 2020 and electrification (Dec 2019) rasters for Nigeria:
#     licensed from AtlasAI (https://www.atlasai.co); not downloadable. Place the two files
#     named below in Data/raw/sample_frame/atlasai/ if you hold a licence.
#   GADM 3.6 Nigeria, level 1 (37 states), https://gadm.org: non-commercial use only, no
#     redistribution. Identical to the authors' state polygons (zones_states_sf.gpkg, every
#     coordinate of all 37 states); zones and household sizes come from
#     Data/raw/state_hhsize_dhs2018.csv.

raw <- file.path("Data", "raw", "sample_frame")
for (d in c("worldpop", "urca", "atlasai", "boundaries")) {
  dir.create(file.path(raw, d), recursive = TRUE, showWarnings = FALSE)
}
options(timeout = 3600)

fetch <- function(url, dest, md5 = NULL) {
  if (!file.exists(dest)) {
    cat("Downloading", url, "\n")
    utils::download.file(url, dest, mode = "wb", quiet = TRUE)
  }
  if (!is.null(md5)) {
    got <- unname(tools::md5sum(dest))
    if (!identical(got, md5)) stop("md5 mismatch for ", dest, ": ", got, " (expected ", md5, ")")
  }
  cat("ok", dest, "\n")
}

# WorldPop: the zip holds NGA_population_v1_2_gridded.tif (100 m grid, people per cell).
wp_zip <- file.path(raw, "worldpop", "NGA_population_v1_2_gridded.zip")
fetch("https://data.worldpop.org/repo/wopr/NGA/population/v1.2/NGA_population_v1_2_gridded.zip",
      wp_zip, md5 = "af3421b73db04924bca7193569585ab8")
utils::unzip(wp_zip, exdir = file.path(raw, "worldpop"))
wp_tif <- file.path(raw, "worldpop", "NGA_population_v1_2_gridded", "NGA_population_v1_2_gridded.tif")
target <- file.path(raw, "worldpop", "NGA_population_v1_2_gridded.tif")
invisible(file.copy(wp_tif, target, overwrite = TRUE))
# Same file as the authors' 2021 copy (spat_demography_worldpop_v1_2_gridded.tif).
if (!identical(unname(tools::md5sum(target)), "d634067049a8579edfdc32af6191d201")) stop("WorldPop tif md5 mismatch")

# URCA global raster (figshare file 25809068).
fetch("https://ndownloader.figshare.com/files/25809068",
      file.path(raw, "urca", "URCA.tif"), md5 = "942ffae026b526a1044680e28ef58b89")

# GADM 3.6 Nigeria (GeoPackage; layer gadm36_NGA_1 holds the states).
gadm_zip <- file.path(raw, "boundaries", "gadm36_NGA_gpkg.zip")
fetch("https://geodata.ucdavis.edu/gadm/gadm3.6/gpkg/gadm36_NGA_gpkg.zip", gadm_zip,
      md5 = "abd97a1ea22d01b46fcf1658ea60e88f")
utils::unzip(gadm_zip, exdir = file.path(raw, "boundaries"))
if (!identical(unname(tools::md5sum(file.path(raw, "boundaries", "gadm36_NGA.gpkg"))),
               "534ea21926c4981c262ea0811fddf3aa")) stop("GADM gpkg md5 mismatch")

licensed <- c(file.path(raw, "atlasai", "nigeria_AssetWealth2020.tif"),
              file.path(raw, "atlasai", "nigeria_Electrification_2019_12.tif"))
have <- file.exists(licensed)
for (i in seq_along(licensed)) cat(if (have[i]) "ok" else "MISSING", licensed[i], "\n")
if (!all(have)) cat("Stage A (Code/01_build_sample_grid.R) cannot run without the files marked MISSING.\n",
                    "Stages B and C use the shipped household counts in Data/processed/ and do not need them.\n")
