# Check, not in run_all.R: the two South South EAs with no reported national grid connection
# (REPLICATION.md, item 1). Prints household and enterprise answers on grid and mini-grid supply.
# Reads Data/raw/survey/ through Code/05_make_submitted_manuscript_outputs.R; writes nothing new.
# Run from the repository root: Rscript Code/checks/check_south_south_minigrids.R
suppressPackageStartupMessages(library(dplyr))
# Loads the data as Code/05_make_submitted_manuscript_outputs.R reads them (this also rewrites its outputs in Manuscript/).
suppressMessages(source("Code/05_make_submitted_manuscript_outputs.R", echo = FALSE))
ng <- maindata_hh %>% filter(com_grid == 0) %>% distinct(zone, eaid, strata)
print(ng)
ss <- ng$eaid[ng$zone == "South South"]
x <- maindata_hh %>% filter(eaid %in% ss)
print(x %>% group_by(eaid) %>% summarise(n = n(), q301_na = sum(is.na(q301) | q301 == ""),
  grid_any = sum(q301__1 == 1, na.rm = TRUE), q302_tab = paste(sort(unique(q302)), collapse = ","),
  q303_tab = paste(sort(unique(q303)), collapse = ","), q307_3_nonNA = sum(!is.na(q307_3)),
  q301_vals = paste(head(sort(unique(q301)), 6), collapse = "|")))
e <- maindata_ent %>% filter(eaid %in% ss)
print(e %>% group_by(eaid) %>% summarise(n = n(), ent_grid = sum(q301__1 == 1, na.rm = TRUE),
  ent_q302 = paste(sort(unique(q302)), collapse = ",")))
# enterprise-inclusive definition, all zones
entgrid <- maindata_ent %>% group_by(eaid) %>% summarise(eg = any(q301__1 == 1 | q302 == 1 | q303 == 1, na.rm = TRUE))
ea <- maindata_hh %>% distinct(zone, eaid, com_grid) %>% left_join(entgrid, by = "eaid")
print(ea %>% group_by(zone) %>% summarise(not_grid_hh = sum(com_grid == 0), not_grid_hh_or_ent = sum(com_grid == 0 & !eg)))
print(table(choices <- NULL))
