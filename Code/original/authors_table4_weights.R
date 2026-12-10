# Excerpts from the authors' survey preparation script (Survey/R/survey/kobotodataset_finalhh.r,
# dated 2021/10/11), unchanged: the rounding function (lines 19-27), the Table 4 block (lines 86-201),
# which wrote the table to the clipboard, and the survey weights (lines 354-372). The Table 4 block
# reads EA lists with H3 ids and coordinates that are not released; Code/03_make_fig2_table4.R
# recounts the same columns from the released data.

# custom function to enforce end-target when rounding proportions
round_preserve_sum <- function(x, digits = 0) {
  up <- 10 ^ digits
  x <- x * up
  y <- floor(x)
  indices <- tail(order(x-y), round(sum(x)) - sum(y))
  y[indices] <- y[indices] + 1
  y / up
}

# [...]
# population share by strata (see sample r script for generation)
stratapop <- tibble::tribble(
                              ~zone,                    ~strata,     ~hhs, ~prop,
                    "North Central",            "Town (>0.02M)",   98297L,  0.11,
                    "North Central",       "<1hr to large city",  364067L,   0.4,
                    "North Central",        "<1hr to int. city",  301774L,  0.33,
                    "North Central", "<1hr to small city/town+",  147266L,  0.16,
                       "North West",            "Town (>0.02M)",  243730L,   0.2,
                       "North West",       "<1hr to large city",  413041L,  0.35,
                       "North West",        "<1hr to int. city",  275368L,  0.23,
                       "North West", "<1hr to small city/town+",  261740L,  0.22,
                      "South South",            "Town (>0.02M)",  188965L,  0.11,
                      "South South",       "<1hr to large city", 1012942L,  0.61,
                      "South South",        "<1hr to int. city",  356610L,  0.22,
                      "South South", "<1hr to small city/town+",   98675L,  0.06
                    ) %>% 
  group_by(zone) %>% 
  mutate(desiredeas = round_preserve_sum(prop * 75)) # we desire 75 eas per zone = 1200 hhs

# read in sample h3 indices with eHealth eaid
sampledeaids <- readr::read_csv(here(
  "Data", "ea_records.csv"
)) %>% select(h3, eaid = ea_uuid)

# read in sample h3 indices with strata
sampledeasstrata <- readr::read_csv(here(
  "Data", "sampledea_table.csv")) %>% 
  select(zone, state, strata = urca_cat_sample, urca = urca, h3) %>% 
  # Combine most rural and second most rural strata
  mutate(strata = ifelse(strata == "1-2hrs+ to cities/town" | 
                           strata == "<1hr to small city/town",  
                         "<1hr to small city/town+",strata))

# read in sampling information
sampled_ea_final <- sf::st_read(here::here(
  "Output", "spatial", "sampling", "final", "sampled_ea_final.gpkg"))

# merge together
sampledea <- left_join(sampledeaids, sampledeasstrata) %>% 
  left_join(sampled_ea_final %>% select(h3, hhs)) 

# determine total grid- or mini-grid electrified eas
sampledea <- maindata_hh %>% 
  left_join(sampledea) %>% 
  group_by(zone, strata, urca, state, eaid, h3, hhs) %>% 
  summarise(com_gridmg = as.numeric(sum(q301__1 == 1, na.rm = T) > 0 | 
                                      sum(q301__2 == 1, na.rm = T) > 0 |
                                      sum(q302 == 1, na.rm = T) > 0 |
                                      sum(q302 == 2, na.rm = T) > 0 |
                                      sum(q303 == 1, na.rm = T) > 0 |
                                      sum(q303 == 2, na.rm = T) > 0)
  ) %>% 
  ungroup() %>% 
  arrange(zone, strata, desc(com_gridmg), desc(hhs))

# define final sample (removing extra EAs due to oversampling)
samplesummary <- sampledea %>% dplyr::count(zone, strata, name = "sampled") %>% 
  left_join(stratapop %>% select(-prop)) %>% 
  arrange(zone, strata)

sampledselectvector <- as.vector(NULL)
for (i in 1:nrow(samplesummary))  {
  
  if (samplesummary$sampled[i] < samplesummary$desiredeas[i]) {
    
    sampledselectvector <- c(sampledselectvector,(c(rep(TRUE,samplesummary$sampled[i]))))
    
  } else {
  
  sampledselectvector <- c(sampledselectvector,(c(rep(TRUE,samplesummary$desiredeas[i]), 
    rep(FALSE,samplesummary$sampled[i]-samplesummary$desiredeas[i]))))
  
  }
  
}

sample <- sampledea[sampledselectvector,]
unusedsample <- sampledea[!sampledselectvector,] %>% 
  arrange(zone, desc(com_gridmg), desc(hhs))

samplecompleteness <- sample %>% 
  dplyr::count(zone, name = "sampled") %>% 
  arrange(zone) %>% 
  left_join(unusedsample %>% dplyr::count(zone, name = "buffer")) %>% 
  mutate(desiredeas = 75,
         missing = desiredeas - sampled)

sampledfillvector <- as.vector(NULL)
for (i in 1:nrow(samplecompleteness))  {
  
  if (samplecompleteness$sampled[i] < samplecompleteness$desiredeas[i]) {
    
    sampledfillvector <- c(sampledfillvector,(c(rep(TRUE,samplecompleteness$missing[i]), 
                                                    rep(FALSE,samplecompleteness$buffer[i] -
                                                          samplecompleteness$missing[i]))))
    
  }
  
}

buffersample <- unusedsample[sampledfillvector,]

sample <- rbind(sample, buffersample) %>% 
  arrange(zone, strata)

sample %>% group_by(zone, strata) %>% 
  summarise(sampled = sum(!is.na(com_gridmg)),
            com_grid = sum(com_gridmg, na.rm = T)) %>% 
  left_join(stratapop %>% select(-prop)) %>% 
  select(zone, strata, desiredeas, sampled, com_grid) %>% 
  mutate(
  strata = factor(strata, levels = c("Town (>0.02M)", "<1hr to large city", "<1hr to int. city",
                                     "<1hr to small city/town+"))
  ) %>% 
  arrange(zone, strata) %>% 
  write.table(.,"clipboard",sep="\t", row.names = F)

# [...]
# Calculate weights for national aggregates ------------------------------------

nigeria_h3polyg_rural <- sf::st_read(
  here("Data", "secondarydata", "spatial", "processed", "nigeria_h3polyg_rural.gpkg"))

nigeria_h3polyg_ruraltbl <- nigeria_h3polyg_rural %>% 
  filter(zone %in% maindata_hh_out$zone,
         elec == "Electrified") %>% 
  tibble() %>% select(-geom) %>% 
  mutate(urca_cat = ifelse(grepl(strata, pattern = "Town"), "Town", strata))

weight_df <- nigeria_h3polyg_ruraltbl %>% 
  group_by(zone, urca_cat) %>% 
  summarise(hhs = sum(hhs)) %>% 
  ungroup() %>% 
  mutate(natweight = hhs / (sum(hhs)))

write.csv(weight_df, here("Output", "data", "natweights.csv"))

