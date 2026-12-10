# Authors' sampling script, PeopleSuN project working folder (Survey/R/sampling/sampling.R,
# last modified 10 Aug 2021), copied unchanged except that the H3 cell ids of the 25 enumeration
# areas eHealth Africa could not visit are replaced by "[h3 id withheld]": an H3 id is a location.
# Kept as the record of the method; Code/01_build_sample_grid.R is the runnable version.

# Load Necessary Packages ------------------------------------------------------

library(pacman)

# Tidyverse 
p_load(ggplot2, dplyr, tidyr, readr, stringr, patchwork, forcats, ggrepel)

# Spatial
p_load(sf, mapview, terra, exactextractr, areal)

# Miscellaneous 
p_load(here, rdhs, units, pps)
# 
# if(!require(devtools)) install.packages("devtools")
# library(devtools)
# devtools::install_github("m-freitag/cjpowR")

# p_load(cjpowR) # conjoint experiment sizing package

#remotes::install_github("obrl-soil/h3jsr")

# p_load(h3jsr) # hierarchical spatial index

# custom function to enforce end-target when rounding proportions
round_preserve_sum <- function(x, digits = 0) {
  up <- 10 ^ digits
  x <- x * up
  y <- floor(x)
  indices <- tail(order(x-y), round(sum(x)) - sum(y))
  y[indices] <- y[indices] + 1
  y / up
}

# Load data --------------------------------------------------------------------

zones_states_sf <- st_read(here::here(
  "Data", "secondarydata", "spatial", "administrative_boundaries",
  "zones_states_sf.gpkg"))

# wpop_tif <- terra::rast(here(
#   "Data", "secondarydata", "spatial", "raster",
#   "spat_demography_worldpop_v1_2_gridded.tif"))
# 
# urca_tif <- terra::rast(here(
#   "Data", "secondarydata", "spatial", "raster", "urca",
#   "Urban-Rural Catchment Areas (URCA) Nigeria.tif"))
# 
# assets_tif <- terra::rast(here(
#   "Data", "secondarydata", "spatial", "atlasai",
#   "nigeria_AssetWealth2020.tif"))
# 
# elec_tif <- terra::rast(here(
#   "Data", "secondarydata", "spatial", "atlasai",
#   "nigeria_Electrification_2019_12.tif"))
# 
# pop_tif <- terra::rast(here(
#   "Data", "secondarydata", "spatial", "atlasai",
#   "nigeria_nga_ppp_2020_UNadj_constrained.tif"))


# # Calculate sample size for conjoint experiment --------------------------------
# cjpower_plot <- cjpowr_plotly(y = "power", x = "n", by = "amce",
#                               amce = c(0.03, 0.04, 0.05, 0.06, 0.07, 0.08, 0.09, 0.1),
#                               n = seq(from = 100, to = 30000, by = 5),
#                               alpha = 0.05,
#                               levels = 4,
#                               delta0=0.5) %>% 
#   ggplot()
# 
# cjpower_plot +
#   geom_line(aes(n/4, power, colour = factor(amce), group = factor(amce))) +
#   geom_hline(yintercept = 0.8, linetype = 2) +
#   geom_label_repel(data = cjpower_plot$data %>% group_by(amce) %>% 
#                      slice(which.min(abs(power - 0.8))), min.segment.length = unit(0.1, "cm"),
#                    aes(n/4, power, label = round(n/4)), inherit.aes = F) +
#   scale_y_continuous(breaks = seq(0,1,0.2)) +
#   labs(colour = "AMCE",
#        y = "Power",
#        x = "Households (2 options x 2 rounds)")
# 
# Create hierarchical spatial index used to extract values from all rasters ----

# # Create single shapefile for all Nigeria
# nigeria_sf <- st_union(zones_states_sf)
#
# # Extract h3 indices at resolution level 8 for all Nigeria
# nigeria_h3_sf <- h3jsr::polyfill(nigeria_sf, res = 8)
#
# nigeria_h3_res8 <- readRDS(here::here(
#   "Output", "spatial", "nigeria_h3_res8.rds"))
#
# # Convert h3 indices to corresponding polygons (batched due to memory constraints)
# nigeria_h3polyg_sf_a <- h3jsr::h3_to_polygon(nigeria_h3_res8[1:250000], simple = T) %>%
#   st_as_sf()
# nigeria_h3polyg_sf_b <- h3jsr::h3_to_polygon(nigeria_h3_res8[250001:500000], simple = T) %>%
#   st_as_sf()
# nigeria_h3polyg_sf_c <- h3jsr::h3_to_polygon(nigeria_h3_res8[500001:750000], simple = T) %>%
#   st_as_sf()
# nigeria_h3polyg_sf_d <- h3jsr::h3_to_polygon(nigeria_h3_res8[750001:1000000], simple = T) %>%
#   st_as_sf()
# nigeria_h3polyg_sf_e <- h3jsr::h3_to_polygon(nigeria_h3_res8[1000001:1334966], simple = T) %>%
#   st_as_sf()
#
# nigeria_h3polyg_sf <-
#   rbind(nigeria_h3polyg_sf_a, nigeria_h3polyg_sf_b) %>%
#   rbind(nigeria_h3polyg_sf_c) %>%
#   rbind(nigeria_h3polyg_sf_d) %>%
#   rbind(nigeria_h3polyg_sf_e)
#
# nigeria_h3polyg_sf$h3 <- nigeria_h3_res8
#
# # Convert h3 indices to corresponding points
# nigeria_h3point_sf <- h3jsr::h3_to_point(nigeria_h3_res8) %>%
#   st_as_sf() %>%
#   mutate(h3 = nigeria_h3_res8)
#
# # Assign points to zone/state
# nigeria_h3point_sf <- nigeria_h3point_sf %>%
#   st_join(zones_states_sf %>% dplyr::select(zone, state, hhsize))
#
# # Assign zone/state to polygon
# nigeria_h3polyg_sf <- nigeria_h3polyg_sf %>%
#   tibble() %>%
#   left_join(nigeria_h3point_sf %>% tibble() %>% dplyr::select(h3, zone, state, hhsize)) %>%
#   st_sf()
#
# # Write h3 polygons and points to output
# sf::st_write(nigeria_h3point_sf, here::here(
#   "Data", "secondarydata", "processed", "h3_points.gpkg"), delete_layer = T)
# sf::st_write(nigeria_h3polyg_sf, here::here(
#   "Data", "secondarydata", "spatial", "h3_polyg.gpkg"), delete_layer = T)

# Extract data -----------------------------------------------------------------

# # Load h3 polygons
# nigeria_h3polyg_sf <- sf::st_read(here::here(
#   "Data", "secondarydata", "spatial", "processed", "h3_polyg.gpkg"))
# 
# # WPOP
# wpop_tif <- raster::raster(wpop_tif)
# nigeria_h3polyg_sf$wpop <- exact_extract(wpop_tif, nigeria_h3polyg_sf, fun = "sum")
# 
# # URCA
# urca_tif <- raster::raster(urca_tif)
# nigeria_h3polyg_sf$urca <- exact_extract(urca_tif, nigeria_h3polyg_sf, fun = "mode")
# 
# # ASSET
# assets_tif <- raster::raster(assets_tif)
# nigeria_h3polyg_sf$asset <- exact_extract(assets_tif,
#                                          st_transform(nigeria_h3polyg_sf, crs = crs(assets_tif)),
#                                          fun = "mode")
# 
# # ELEC
# elec_tif <- raster::raster(elec_tif)
# nigeria_h3polyg_sf$elec <- exact_extract(elec_tif,
#                                           st_transform(nigeria_h3polyg_sf, crs = crs(assets_tif)),
#                                           fun = "mode")
# 
# nigeria_h3_polyg_out_sf <- nigeria_h3polyg_sf %>%
#   transmute(zone = zone,
#             state = state,
#             h3 = h3,
#             urca = round(urca),
#             elec = round(elec),
#             elec = ifelse(elec == 2, "Electrified", "Unelectrified"),
#             asset = round(asset),
#             hhsize = hhsize,
#             wpop = round(wpop),
#             hhs = round(wpop / hhsize)
# )
# 
# sf::write_sf(nigeria_h3_polyg_out_sf, here::here(
#   "Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_sf.gpkg"))

# Load in processed gridded dataset --------------------------------------------

# nigeria_h3polyg_sf <- sf::st_read(here::here(
#   "Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_sf.gpkg"))
# 
# nigeria_h3polyg_sf <- nigeria_h3polyg_sf %>% 
#   mutate(
#     wealth = ifelse(asset <= 6, "Low Wealth", "High Wealth"),
#     urca_cat = case_when(
#       urca %in% c(7) ~ "Town (>0.02M)",
#       urca %in% c(8, 9) ~ "<1hr to large city",
#       urca %in% c(10, 11) ~ "<1hr to int. city",
#       urca %in% c(12, 13, 14) ~ "<1hr to small city/town",
#       urca %in% c(15:30) ~ "1-2hrs+ to cities/town"))

# Calculate total (un)-electrified and (urban)/rural households in each zone ---

# a <- nigeria_h3polyg_sf %>% 
#   tibble() %>% 
#   filter(zone %in% c("North West", "North Central", "South South")) %>% 
#   filter(!is.na(elec), !is.na(urca_cat)) %>% 
#   group_by(zone, urca_cat, elec) %>% 
#   summarise(hhs = sum(hhs)) %>% 
#   ggplot(aes(urca_cat, hhs, fill = elec)) +
#   geom_col(position = "stack") +
#   scale_fill_viridis_d(direction = -1) +
#   facet_wrap(~zone) +
#   labs(x = NULL, y = "Households", fill = NULL) +
#   theme(axis.text.x = element_text(angle = 60, vjust = 1, hjust = 1))
# 
# b <- nigeria_h3polyg_sf %>% 
#   tibble() %>% 
#   filter(zone %in% c("North West", "North Central", "South South")) %>% 
#   filter(!is.na(wealth), !is.na(urca_cat)) %>% 
#   group_by(zone, urca_cat, wealth) %>% 
#   summarise(hhs = sum(hhs)) %>% 
#   ggplot(aes(urca_cat, hhs, fill = wealth)) +
#   geom_col(position = "stack") +
#   scale_fill_viridis_d(direction = -1) +
#   facet_wrap(~zone) +
#   labs(x = NULL, y = "Households", fill = NULL) +
#   theme(axis.text.x = element_text(angle = 60, vjust = 1, hjust = 1))
# 
# a/b
# 
# ggsave(device = "png", height = 9, width = 7, filename = here::here(
#   "Output", "statistical", "figures", "allpopulation_assetrurality.png"
# ))

# Create grid-connected rural population subset --------------------------------

# nigeria_h3polyg_rural_elec_sf <- nigeria_h3polyg_sf %>% 
#   mutate(
#     strata = paste0(zone, " ", urca_cat)
#     ) %>% 
#     filter(!is.na(urca_cat), elec == "Electrified", hhs > 0)

# Determine sample size (primary) ----------------------------------------------

# # Calculate representative sample size within each zone for general national inference
# sampled_zones <- nigeria_h3polyg_rural_elec_sf %>%
#   tibble() %>% 
#   filter(zone %in% c("North West", "North Central", "South South"))
# 
# # Shuffle
# sampled_zones <- sampled_zones[sample(nrow(sampled_zones)),]
# 
# # set random seed by date of first computation
# set.seed(22032021)
# 
# # Select 80 PSUs in total (assuming 20 households per PSU)
# sampled_zones <- sampled_zones[pps::ppss(sampled_zones$hhs, 80),]
# 
# # Calculate proportion of households by zone for nationally representative sample
# samplesummary <- sampled_zones %>% 
#   dplyr::count(zone) %>% 
#   transmute(zone = zone, hhs_nat = n*20)
# 
# # Calculate representative sample size within each zone for zonal inference
# sampled_zones <- nigeria_h3polyg_rural_elec_sf %>%
#   tibble() %>% 
#   filter(zone %in% c("North West", "North Central", "South South"))
# 
# # Shuffle and arrange by zone
# sampled_zones <- sampled_zones[sample(nrow(sampled_zones)),] %>% 
#   arrange(zone)
# 
# # set random seed by date of first computation
# set.seed(22032021)
# 
# # Select 80 PSUs from each zone (assuming 20 households per PSU)
# sampled_zones <- sampled_zones[pps::ppssstrat(sampled_zones$hhs,
#                                               sampled_zones$zone,
#                                               rep(80,3)),]
# 
# samplesummary <- left_join(samplesummary, sampled_zones %>% 
#                              dplyr::count(zone) %>% 
#                              transmute(zone = zone, hhs_zone = n*20))
# 
# # Calculate minimum sample size for all three levels of analysis
# 
# samplesummary <- samplesummary %>% 
#   mutate(min_hh = pmax(hhs_nat, hhs_zone, na.rm = T))


# Calculate proportion of rurality within each zone (for stratification) -------

# rurality_prop <- nigeria_h3polyg_rural_elec_sf %>%
#   filter(zone %in% c("North West", "North Central", "South South")) %>% 
#   tibble() %>% 
#   group_by(zone, strata) %>% 
#   summarise(hhs = sum(hhs)) %>% 
#   group_by(zone) %>% 
#   mutate(prop = round(hhs / sum(hhs),2),
#          sample = round(80*prop)
#   ) %>% 
#   arrange(strata) 
# 
# write.table(rurality_prop, "clipboard", sep="\t", row.names=FALSE)

# State sampling ---------------------------------------------------------------
# sampled_states <- nigeria_h3polyg_rural_elec_sf %>%
#   filter(zone %in% c("North West", "North Central", "South South")) %>% 
#   tibble() %>% 
#   group_by(zone, state) %>% 
#   summarise(hhs = sum(hhs)) %>% 
#   arrange(zone) 
# 
# # set random seed by date of first computation
# set.seed(22032021)
# 
# # select 50% of states in each zone, with pps sampling by population
# sampled_states  <- sampled_states[pps::ppssstrat(sampled_states$hhs, 
#                                                  sampled_states$zone,
#                                                  c(4,4,4)),]
# 
# sampled_states_sf <- left_join(sampled_states, zones_states_sf %>% 
#                                  dplyr::select(zone, state, geom)) %>% 
#   st_sf()

# Enumeration area sampling ----------------------------------------------------

# sampled_ea_sf <- nigeria_h3polyg_rural_elec_sf %>% 
#   filter(state %in% sampled_states$state,
#          hhs >= 50) %>% 
#   arrange(strata)
# 
# # set random seed by date of first computation
# set.seed(22032021)
# 
# # Sample required number of EAs per zone/wealth group 
# # (adding 1 EA per rurality group for contingency)
# sampled_ea_sf  <- sampled_ea_sf[pps::ppssstrat(sampled_ea_sf$hhs, 
#                                                sampled_ea_sf$strata,
#                                                (rurality_prop$sample + 1)),]
# 
# # List of EAs not able to be visited by eHealth
# rejected_eas <- c("[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]", "[h3 id withheld]", "[h3 id withheld]", 
#                   "[h3 id withheld]")
# 
# 
# # Assign approved and rejected to each EA
# sampled_ea_sf <- sampled_ea_sf %>% 
#   mutate(approved = ifelse(h3 %in% rejected_eas, "No", "Yes"))
# 
# sf::st_write(sampled_ea_sf, here::here(
#   "Output", "spatial", "sampling", "sampled_ea_sf_working.gpkg"), delete_layer = T)

# Create additional sample to replace EAs --------------------------------------

# sampled_ea_sf <- sf::st_read(here::here(
#   "Output", "spatial", "sampling", "sampled_ea_sf_working.gpkg"))
# 
# replacement_needed <- sampled_ea_sf %>% 
#   tibble() %>% 
#   group_by(strata) %>% 
#   summarise(toreplace = n() - mean(approved == "Yes") * n())
# 
# write.table(replacement_needed, "clipboard", sep="\t", row.names=FALSE)
# 
# sampled_ea_sf_buffer <- nigeria_h3polyg_rural_elec_sf %>% 
#   filter(state %in% sampled_states$state,
#          hhs >= 50,
#          !h3 %in% rejected_eas) %>% 
#   arrange(strata)
# 
# # set random seed by date of first computation
# set.seed(22032021)
# 
# # Force sampling all strata to ensure ppssstrat functions correctly, this is corrected later
# replacement_needed <- replacement_needed %>% 
#   mutate(toreplace_fix = ifelse(toreplace == 0, 1, toreplace))
# 
# # Sample required additional EAs per zone/wealth group as additional replacement EAs
# sampled_ea_sf_buffer  <- sampled_ea_sf_buffer[pps::ppssstrat(sampled_ea_sf_buffer$hhs, 
#                                                sampled_ea_sf_buffer$strata,
#                                                (replacement_needed$toreplace_fix)),]
# 
# # Correct sampling of all strata to just those where replacement needed
# replacestrata <- replacement_needed %>% filter(toreplace > 0) %>% distinct(strata)
# sampled_ea_sf_buffer <- sampled_ea_sf_buffer %>% 
#   filter(strata %in% replacestrata$strata)
# 
# sf::st_write(sampled_ea_sf_buffer, here::here(
#   "Output", "spatial", "sampling", "sampled_ea_sf_replacement.gpkg"), delete_layer = T)

# Load in final sample (minus 5EAs due to security issues) ---------------------

# sampled_ea_ehealth <- sf::st_read(here::here(
#   "Output", "spatial", "sampling", "ea_final_ehealth.gpkg"))
# 
# sampled_ea_ehealth <- sampled_ea_ehealth %>% 
#   filter(approve != "No") %>% 
#   pull(h3)
# 
# sampled_ea <- sf::st_read(here::here(
#   "Output", "spatial", "sampling", "sampled_ea_sf_working.gpkg"))
# 
# sampled_ea_replacement <- sf::st_read(here::here(
#   "Output", "spatial", "sampling", "sampled_ea_sf_replacement.gpkg")) %>% 
#   mutate(approved = "Unknown")
# 
# sampled_ea_all <- rbind(sampled_ea, sampled_ea_replacement) %>% 
#   dplyr::distinct(h3, .keep_all = T)
# 
# sampled_ea_all <- sampled_ea_all %>% 
#   filter(h3 %in% sampled_ea_ehealth) %>% 
#   mutate(approved = "Yes")
# 
# sampled_ea_all %>% sf::st_write(here::here(
#   "Output", "spatial", "sampling", "final", "sampled_ea_final.gpkg"), delete_layer = T)
# 
# sampled_ea_all %>% sf::st_write(here::here(
#   "Output", "spatial", "sampling", "final", "sampled_ea_final.kml"), delete_layer = T)

# Compare sampled population with un-sampled -----------------------------------

# # Load data
# nigeria_h3polyg_sf <- sf::st_read(here::here(
#   "Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_sf.gpkg"))
# 
# nigeria_h3polyg_sf <- nigeria_h3polyg_sf %>% 
#   mutate(
#     wealth = ifelse(asset <= 6, "Low Wealth", "High Wealth"),
#     urca_cat = case_when(
#       urca %in% c(7) ~ "Town (>0.02M)",
#       urca %in% c(8, 9) ~ "<1hr to large city",
#       urca %in% c(10, 11) ~ "<1hr to int. city",
#       urca %in% c(12, 13, 14) ~ "<1hr to small city/town",
#       urca %in% c(15:30) ~ "1-2hrs+ to cities/town"),
#     urca_cat = factor(
#       urca_cat,
#       levels = c(
#         "Town (>0.02M)","<1hr to large city","<1hr to int. city",
#         "<1hr to small city/town","1-2hrs+ to cities/town"))
#   )
# 
sampled_ea_final <- sf::st_read(here::here(
  "Output", "spatial", "sampling", "final", "sampled_ea_final.gpkg"))
# 
# # Assign sampled status to main list of gridded points 
# nigeria_h3polyg_sf <- nigeria_h3polyg_sf %>% 
#   mutate(sampled = as.numeric(h3 %in% (sampled_ea_final %>%
#                                          pull(h3))))
# 
# # Restrict to relevant households (non-urban)
# nigeria_h3polyg_rural <- nigeria_h3polyg_sf %>% 
#   filter(!is.na(urca_cat))
# 
# # Write to file
# nigeria_h3polyg_rural %>%
#   sf::st_write(here::here(
#   "Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_rural.gpkg"), 
#   delete_layer = T)

nigeria_h3polyg_rural <- sf::st_read(
  here("Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_rural.gpkg"))

# Differences in asset-indices -------------------------------------------------

a <- nigeria_h3polyg_rural %>% 
  tibble() %>% 
  select(-geom) %>% 
  filter(zone %in% c("North West", "North Central", "South South")) %>% 
  mutate(sampled = ifelse(sampled == 1, "Sampled", "Not Sampled"),
         hhs = ifelse(sampled == "Sampled", 20, hhs)) %>% # Change population to sampled pop for balance calculation 
  filter(!is.na(wealth)) %>% 
  group_by(elec, sampled, asset) %>% 
  summarise(totalhh = sum(hhs)) %>% 
  group_by(elec, sampled) %>% 
  mutate(prop = totalhh / sum(totalhh)) %>% 
  ggplot(aes(asset, prop, fill = factor(sampled))) +
  geom_col(position = "identity", alpha = 0.5) +
  facet_grid(~elec) +
  theme_bw() +
  labs(subtitle = "National")

c <- nigeria_h3polyg_rural %>% 
  tibble() %>% 
  select(-geom) %>% 
  filter(zone %in% c("North West", "North Central", "South South")) %>% 
  mutate(sampled = ifelse(sampled == 1, "Sampled", "Not Sampled"),
         hhs = ifelse(sampled == "Sampled", 20, hhs)) %>% # Change population to sampled pop for balance calculation
  filter(!is.na(wealth)) %>% 
  group_by(zone, elec, sampled, asset) %>% 
  summarise(totalhh = sum(hhs)) %>% 
  group_by(zone, elec, sampled) %>% 
  mutate(prop = totalhh / sum(totalhh)) %>% 
  ggplot(aes(asset, prop, fill = factor(sampled))) +
  geom_col(position = "identity", alpha = 0.5) +
  facet_grid(zone~elec) +
  theme_bw() +
  labs(subtitle = "By Zone")

a / c + plot_layout(guides = "collect", heights = c(0.6,1)) & 
  theme(legend.position = "bottom") &
  labs(x = "Asset-Index", y = "Share of Households", fill = "Population") &
  scale_y_continuous(labels = scales::percent_format(accuracy = 1))

ggsave(device = "png", height = 9, width = 7, filename = here::here(
  "Output", "statistical", "figures", "sample_generalisability_asset.png"
))

# Differences in urca ----------------------------------------------------------

a <- nigeria_h3polyg_rural %>% 
  tibble() %>% 
  select(-geom) %>% 
  filter(zone %in% c("North West", "North Central", "South South")) %>% 
  mutate(sampled = ifelse(sampled == 1, "Sampled", "Not Sampled"),
         hhs = ifelse(sampled == "Sampled", 20, hhs)) %>% # Change population to sampled pop for balance calculation 
  filter(!is.na(wealth)) %>% 
  group_by(elec, sampled, urca_cat) %>% 
  summarise(totalhh = sum(hhs)) %>% 
  group_by(elec, sampled) %>% 
  mutate(prop = totalhh / sum(totalhh)) %>% 
  ggplot(aes(urca_cat, prop, fill = factor(sampled))) +
  geom_col(position = "identity", alpha = 0.5) +
  facet_grid(~elec) +
  theme_bw() +
  labs(subtitle = "National")

c <- nigeria_h3polyg_rural %>% 
  tibble() %>% 
  select(-geom) %>% 
  filter(zone %in% c("North West", "North Central", "South South")) %>% 
  mutate(sampled = ifelse(sampled == 1, "Sampled", "Not Sampled"),
         hhs = ifelse(sampled == "Sampled", 20, hhs)) %>% # Change population to sampled pop for balance calculation  
  filter(!is.na(wealth)) %>% 
  group_by(zone, elec, sampled, urca_cat) %>% 
  summarise(totalhh = sum(hhs)) %>% 
  group_by(zone, elec, sampled) %>% 
  mutate(prop = totalhh / sum(totalhh)) %>% 
  ggplot(aes(urca_cat, prop, fill = factor(sampled))) +
  geom_col(position = "identity", alpha = 0.5) +
  facet_grid(zone~elec) +
  theme_bw() +
  labs(subtitle = "By Zone")

a / c + plot_layout(guides = "collect", heights = c(0.6,1)) & 
  theme(legend.position = "bottom", 
        axis.text.x = element_text(angle = 60, vjust = 1, hjust = 1)) &
  labs(x = "Rurality", y = "Share of Households", fill = "Population") &
  scale_y_continuous(labels = scales::percent_format(accuracy = 1))

ggsave(device = "png", height = 9, width = 7, filename = here::here(
  "Output", "statistical", "figures", "sample_generalisability_urca.png"
))
