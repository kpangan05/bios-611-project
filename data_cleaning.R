
library(cfbfastR)
library(tidyverse)

pbp_raw <- read_csv("pbp_raw.csv")

# pbp_raw <- pbp_raw %>% filter(runif(nrow(pbp_raw)) < 0.05)

# Inspect dataset and column names
dim(pbp_raw)
names(pbp_raw)
glimpse(pbp_raw)

# 3. Check that required variables exist
needed_vars <- c(
  "year", "week", "game_id", "down", "distance",
  "yards_to_goal", "rush", "pass", "yards_gained",
  "EPA", "pos_team_score", "def_pos_team_score"
)

missing_vars <- setdiff(needed_vars, names(pbp_raw))
print(missing_vars)

# 4. Create the analysis dataset
# Assumes rush/pass are mutually exclusive indicators
# coded as 1, and the defensive score column is
# named def_pos_team_score.

pbp_raw %>%
  mutate(
    play_type_binary = case_when(
      rush == 1 & pass != 1 ~ "Rush",
      pass == 1 & rush != 1 ~ "Pass",
      TRUE ~ NA_character_
    ),
    score_diff = pos_team_score - def_pos_team_score
  ) %>%
  filter(
    !is.na(EPA),
    !is.na(play_type_binary),
    !is.na(down),
    down %in% 1:4,
    !is.na(distance),
    !is.na(yards_to_goal)
  ) %>%
  select(
    any_of(c(
      "year", "week", "game_id", "id_play", "pos_team",
      "down", "distance", "yards_to_goal",
      "play_type_binary", "yards_gained", "EPA",
      "score_diff", "period", "clock_minutes",
      "clock_seconds"
    ))
  ) %>%
  write_csv("pbp_analysis.csv")