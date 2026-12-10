# Check, not in run_all.R: recounts the data-derived columns of Table 4 (Sampled EAs,
# Grid-connected) and the sample counts in the text (3,599 households, 1,122 enterprises, 225 EAs).
# Reads Data/raw/survey/ through Code/05_make_submitted_manuscript_outputs.R; prints to the console.
# Run from the repository root: Rscript Code/checks/check_table4_counts.R
suppressPackageStartupMessages({library(dplyr); library(tidyr)})
# Loads the data as Code/05_make_submitted_manuscript_outputs.R reads them (this also rewrites its outputs in Manuscript/).
suppressMessages(source("Code/05_make_submitted_manuscript_outputs.R", echo = FALSE))
cat("Households:", nrow(maindata_hh), " Enterprises:", nrow(maindata_ent), "\n")
cat("EAs (hh):", n_distinct(maindata_hh$eaid), " EAs (ent):", n_distinct(maindata_ent$eaid),
    " EAs (key):", nrow(strata), "\n")
cat("EAs by zone (key):\n"); print(table(strata$zone))
hhper <- count(maindata_hh, eaid); cat("EAs with != 16 households:\n"); print(filter(hhper, n != 16))
entper <- count(maindata_ent, eaid); cat("Enterprise count per EA:\n"); print(table(entper$n))
cat("EAs with no enterprise:", setdiff(strata$eaid, entper$eaid), "\n")
ea <- maindata_hh %>% distinct(zone, eaid, strata, com_grid)
cat("EAs with conflicting com_grid:", sum(duplicated(ea$eaid)), "\n")
tab4 <- ea %>% group_by(zone, strata) %>%
  summarise(sampled_EAs = n(), grid_connected = sum(com_grid), .groups = "drop")
print(as.data.frame(tab4))
cat("Not grid-connected EAs by zone:\n"); print(ea %>% group_by(zone) %>% summarise(not_grid = sum(com_grid == 0)))
# alternative grid definitions for sensitivity
alt <- maindata_hh %>% group_by(zone, eaid) %>%
  summarise(any_hh_grid = any(q301__1 == 1, na.rm = TRUE), .groups = "drop") %>%
  group_by(zone) %>% summarise(not_grid_hhonly = sum(!any_hh_grid))
print(alt)
# key vs survey: strata label consistency
cat("urca_cat in key:\n"); print(table(strata$zone, strata$urca_cat))
# weights
w <- maindata_hh %>% distinct(zone, eaid, natweight)
cat("natweight unique per EA:", nrow(w) == n_distinct(w$eaid), "\n")
print(maindata_hh %>% group_by(zone) %>% summarise(n = n(), sum_w = sum(natweight), min_w = min(natweight), max_w = max(natweight)))
print(maindata_ent %>% group_by(zone) %>% summarise(n = n(), na_w = sum(is.na(natweight))))
