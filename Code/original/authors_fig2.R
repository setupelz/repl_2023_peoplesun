# Excerpt from the authors' paper1.R (PeopleSuNPaper1 folder, R/paper1.R, last modified
# 2 Feb 2022), lines 1495-1576, unchanged. This block, commented out in that file, made
# Fig. 2 (saved there as household_distribution_hh.png; published as household_distribution.png).
# Code/03_make_fig2_table4.R runs the same plotting code on the shipped aggregate.

# Describe electrification across Nigeria by rurality (for appendices) ---------

# Memory intensive section - this does not need to be run for the rest of code

# # Load in full population sample (convert to tibble)
# h3polyg <- read_sf(here(
#   "Data", "Spatial", "nigeria_h3polyg_sf.gpkg"
# )) %>% tibble()
# 
# # Load in non-urban population sample (convert to tibble)
# h3polyg_rural <- read_sf(here(
#   "Data", "Spatial", "nigeria_h3polyg_rural.gpkg"
# )) %>% tibble()
# 
# # Visualise household distribution
# h3polyg %>% 
#   mutate(strata = factor(strata, levels = c("Urban core", "Town", "<1hr to large city",
#                                             "<1hr to int. city", "<1hr to small city/town+"))
#   ) %>% 
#   group_by(zone, strata) %>% 
#   summarise(tothhs = sum(hhs, na.rm = T),
#             elechhs = sum(hhs * as.numeric(elec == "Electrified"), na.rm = T)) %>% 
#   mutate(elec_share = round(elechhs / tothhs,2)) %>% 
#   ggplot(aes(strata)) +
#   geom_col(aes(y = tothhs / 10e5)) +
#   geom_col(aes(y = elechhs / 10e5), fill = "yellow") +
#   geom_text(aes(y = tothhs / 10e5 + 1, label = scales::percent(elec_share, accuracy = 1))) +
#   facet_wrap(~zone) +
#   theme_bw() +
#   theme(axis.text.x = element_text(angle = 60, hjust = 1)) +
#   labs(x = NULL, y = "Households (Millions)",
#        subtitle = "The overlayed yellow bars and percentages reflect the estimated electrification rate")
# 
# ggsave(filename = here("Manuscript", "Figures", "household_distribution_hh.png"),
#        width = 8, height = 6)
# 
# # Visualise non-urban electrified households
# a <- h3polyg_rural %>% 
#   mutate(strata = factor(strata, levels = c("Urban core", "Town", "<1hr to large city",
#                                             "<1hr to int. city", "<1hr to small city/town+"))
#   ) %>% 
#   filter(zone %in% c("North West", "North Central", "South South"),
#          elec == "Electrified") %>% 
#   group_by(zone, strata) %>% 
#   summarise(tothhs = sum(hhs, na.rm = T)) %>% 
#   ggplot(aes(strata)) +
#   geom_col(aes(y = tothhs / 10e5)) +
#   facet_wrap(~zone) +
#   theme_bw() +
#   theme(axis.text.x = element_text(angle = 60, hjust = 1)) +
#   labs(x = NULL, y = "Households (Millions)",
#        subtitle = "Estimated non-urban electrified households")
# 
# b <- h3polyg_rural %>% 
#   filter(zone %in% c("North West", "North Central", "South South"),
#          elec == "Electrified") %>%
#   group_by(zone, strata) %>% 
#   summarise(tothhs = sum(hhs, na.rm = T)) %>% 
#   mutate(sharetothhs = tothhs / sum(tothhs)) %>% 
#   left_join(maindata_hh %>% 
#               dplyr::count(zone, strata) %>% 
#               group_by(zone) %>% 
#               mutate(sharesample = n / sum(n)) %>% 
#               select(-n, strata = strata)) %>% 
#   select(zone, strata, TotalHousehholds = sharetothhs, SampledHouseholds = sharesample) %>% 
#   pivot_longer(-c(zone, strata)) %>% 
#   mutate(strata = factor(strata, levels = c("Urban core", "Town", "<1hr to large city",
#                                             "<1hr to int. city", "<1hr to small city/town+"))
#   ) %>% 
#   ggplot(aes(strata, value, fill = name)) +
#   geom_col(position = "dodge", alpha = 0.4) +
#   facet_wrap(~zone) +
#   theme(axis.text.x = element_text(angle = 60, hjust = 1),
#         legend.position = "top") +
#   labs(x = NULL,
#        y = "Share of total",
#        fill = "Group")
# 
# a/b
# 
# ggsave(filename = here("Manuscript", "Figures", "sample_distribution_hh.png"),
#        width = 8, height = 8)
