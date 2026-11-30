
library(tidyverse)

seasons <- 2023:2025

pbp_raw <- cfbfastR::load_cfb_pbp(seasons = seasons)

write_csv(pbp_raw, "pbp_raw.csv")