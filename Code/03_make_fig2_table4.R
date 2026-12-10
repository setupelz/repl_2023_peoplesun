# Sample frame, stage C: Fig. 2 and Table 4 of the data descriptor, and a check of the
# survey weights, from the sample-frame household counts and the released survey data.
# Usage, from the repository root: Rscript Code/03_make_fig2_table4.R (run_all.R runs it).
#
# Inputs:
#   Data/processed/frame_fig2_households.csv, frame_table4_households.csv (household counts
#     from the sample frame; from 02_count_frame_households.R)
#   Data/raw/survey/peoplesun_hh_anon.csv, Data/raw/survey/eaidgeokey_eas_anon.csv (Dataverse v1.2)
#   Data/raw/published/table4_published.csv, fig2_published_labels.csv (values printed in the article)
# Outputs:
#   Manuscript/Figures/fig2_household_distribution.png        Fig. 2
#   Manuscript/Tables/table4_sample_design_{updated,as_published}.tex  Table 4, regenerated and as printed
#   Data/processed/table4_compared_with_published.csv     Table 4, cell by cell against the article
#   Data/processed/fig2_compared_with_published.csv       Fig. 2 bar labels against the article
#
# The plotting code is the authors' (Code/original/authors_fig2.R); the Table 4
# code is theirs (Code/original/authors_table4_weights.R), which wrote the
# table to the clipboard; the LaTeX layout here copies the published table.

suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2)
})
dir.create(file.path("Manuscript", "Figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("Manuscript", "Tables"), recursive = TRUE, showWarnings = FALSE)

frame_fig2 <- read.csv(file.path("Data", "processed", "frame_fig2_households.csv"))
frame_t4 <- read.csv(file.path("Data", "processed", "frame_table4_households.csv"))
hh <- read.csv(file.path("Data", "raw", "survey", "peoplesun_hh_anon.csv"))
key <- read.csv(file.path("Data", "raw", "survey", "eaidgeokey_eas_anon.csv"))

levels_fig <- c("Urban core", "Town", "<1hr to large city", "<1hr to int. city",
                "<1hr to small city/town+")

# Fig. 2 -------------------------------------------------------------------------------------
# Authors' code: h3polyg %>% group_by(zone, strata) %>% summarise(tothhs = sum(hhs),
# elechhs = sum(hhs * (elec == "Electrified"))); the sums are in frame_fig2_households.csv.
fig2_data <- frame_fig2 %>%
  mutate(strata = factor(strata, levels = levels_fig)) %>%
  arrange(zone, strata) %>%
  group_by(zone, strata) %>%
  mutate(elec_share = round(elechhs / tothhs, 2))

fig2 <- fig2_data %>%
  ggplot(aes(strata)) +
  geom_col(aes(y = tothhs / 10e5)) +
  geom_col(aes(y = elechhs / 10e5), fill = "yellow") +
  geom_text(aes(y = tothhs / 10e5 + 1, label = scales::percent(elec_share, accuracy = 1))) +
  facet_wrap(~zone) +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 60, hjust = 1)) +
  labs(x = NULL, y = "Households (Millions)",
       subtitle = "The overlayed yellow bars and percentages reflect the estimated electrification rate")

ggsave(filename = file.path("Manuscript", "Figures", "fig2_household_distribution.png"), plot = fig2,
       width = 8, height = 6)

fig2_pub <- read.csv(file.path("Data", "raw", "published", "fig2_published_labels.csv"),
                     check.names = FALSE)
fig2_cmp <- fig2_data %>% ungroup() %>%
  transmute(zone, strata = as.character(strata),
            label = scales::percent(elec_share, accuracy = 1)) %>%
  left_join(fig2_pub, by = c("zone", "strata")) %>%
  mutate(match = label == published_label)
write.csv(fig2_cmp, file.path("Data", "processed", "fig2_compared_with_published.csv"), row.names = FALSE)

# Table 4 ------------------------------------------------------------------------------------
# custom function to enforce end-target when rounding proportions (authors' function)
round_preserve_sum <- function(x, digits = 0) {
  up <- 10 ^ digits
  x <- x * up
  y <- floor(x)
  indices <- tail(order(x-y), round(sum(x)) - sum(y))
  y[indices] <- y[indices] + 1
  y / up
}

levels_tab <- c("Town", "<1hr to large city", "<1hr to int. city", "<1hr to small city/town+")

# Grid-connected households outside the urban core in the three sampled zones
# (sampling.R: elec == "Electrified", hhs > 0, urca_cat not missing), from
# frame_table4_households.csv.
stratapop <- frame_t4 %>%
  # Row order as in the authors' table; round_preserve_sum breaks ties by position.
  arrange(zone, factor(strata, levels = levels_tab)) %>%
  group_by(zone) %>%
  mutate(prop = round(hhs / sum(hhs), 2)) %>%
  mutate(desiredeas = round_preserve_sum(prop * 75)) %>%  # we desire 75 eas per zone
  ungroup()

# Sampled and grid-connected EAs from the released data. An EA is grid-connected when any
# household reports the national grid or a mini-grid as a source (authors' com_gridmg).
ea <- hh %>%
  group_by(zone, eaid) %>%
  summarise(com_gridmg = as.numeric(sum(q301__1 == 1, na.rm = T) > 0 |
                                      sum(q301__2 == 1, na.rm = T) > 0 |
                                      sum(q302 == 1, na.rm = T) > 0 |
                                      sum(q302 == 2, na.rm = T) > 0 |
                                      sum(q303 == 1, na.rm = T) > 0 |
                                      sum(q303 == 2, na.rm = T) > 0),
            .groups = "drop") %>%
  left_join(key %>% select(eaid, strata = urca_cat), by = "eaid")
stopifnot(!anyNA(ea$strata), nrow(ea) == 225)

table4 <- ea %>%
  group_by(zone, strata) %>%
  summarise(sampled = n(), com_grid = sum(com_gridmg), .groups = "drop") %>%
  right_join(stratapop, by = c("zone", "strata")) %>%
  mutate(strata = factor(strata, levels = levels_tab)) %>%
  arrange(zone, strata) %>%
  select(zone, strata, hhs, prop, desiredeas, sampled, com_grid)

# LaTeX in the layout of the published table (the published category labels lost the
# "<" and ">" signs in typesetting; they are kept here as printed).
label_tex <- c("Town" = "Town (0.02M)", "<1hr to large city" = "1hr to large city",
               "<1hr to int. city" = "1hr to int. city",
               "<1hr to small city/town+" = "1hr to small city/town+")
table4_tex <- function(d) {
  rows <- with(d, sprintf("%s & %s & %d & %s & %d & %d & %d \\\\",
                          zone, label_tex[as.character(strata)], as.integer(hhs),
                          as.character(prop), as.integer(desiredeas), as.integer(sampled),
                          as.integer(com_grid)))
  c("\\begin{tabular}{llrrrrr}",
    "\\hline \\hline",
    paste("\\textbf{Zone} & \\textbf{URCA PeopleSuN category} & \\textbf{Households} &",
          "\\textbf{Share} & \\textbf{Desired EAs} & \\textbf{Sampled EAs} &",
          "\\textbf{Grid-connected} \\\\ \\hline"),
    rows, "\\hline", "\\end{tabular}")
}
# Table 4 differs from the article in one cell (South South, <1hr to int. city, Desired EAs:
# 16 here, 17 printed; README). Both versions are written: _updated from the regenerated values,
# _as_published from the printed values in Data/raw/published/table4_published.csv.
writeLines(table4_tex(table4), file.path("Manuscript", "Tables", "table4_sample_design_updated.tex"))

pub <- read.csv(file.path("Data", "raw", "published", "table4_published.csv"), check.names = FALSE)
writeLines(table4_tex(pub), file.path("Manuscript", "Tables", "table4_sample_design_as_published.tex"))
cmp <- table4 %>% mutate(strata = as.character(strata)) %>%
  pivot_longer(c(hhs, prop, desiredeas, sampled, com_grid), names_to = "column",
               values_to = "regenerated") %>%
  left_join(pub %>% pivot_longer(c(hhs, prop, desiredeas, sampled, com_grid),
                                 names_to = "column", values_to = "published"),
            by = c("zone", "strata", "column")) %>%
  mutate(match = abs(regenerated - published) < 1e-9)
write.csv(cmp, file.path("Data", "processed", "table4_compared_with_published.csv"), row.names = FALSE)

# Survey weights -----------------------------------------------------------------------------
# kobotodataset_finalhh.r: natweight = grid-connected households in the zone and category over
# all grid-connected households outside the urban core in the three zones.
w <- stratapop %>% mutate(natweight = hhs / sum(hhs)) %>% select(zone, urca_cat = strata, natweight)
w_released <- hh %>% distinct(zone, urca_cat, natweight)
w_cmp <- left_join(w_released, w, by = c("zone", "urca_cat"), suffix = c("_released", "_frame"))
w_ok <- nrow(w_released) == 12 && all(abs(w_cmp$natweight_released - w_cmp$natweight_frame) < 1e-8)

cat("Fig. 2 bar labels matching the article:", sum(fig2_cmp$match), "of", nrow(fig2_cmp), "\n")
cat("Table 4 cells matching the article:", sum(cmp$match), "of", nrow(cmp), "\n")
if (any(!cmp$match)) print(as.data.frame(filter(cmp, !match)))
cat("natweight in the released data equals the frame weights (12 cells):", w_ok, "\n")

# Stop unless the results are the documented ones: all Fig. 2 labels and weights match, and the
# only Table 4 difference is South South, <1hr to int. city, Desired EAs (16 by the authors'
# rounding code, 17 in the article; see README).
known <- cmp %>% filter(!match)
ok <- all(fig2_cmp$match) && w_ok && nrow(known) == 1 &&
  known$zone == "South South" && known$strata == "<1hr to int. city" &&
  known$column == "desiredeas" && known$regenerated == 16 && known$published == 17
if (!ok) stop("Fig. 2, Table 4 or the weights differ from the documented comparison with the article")
