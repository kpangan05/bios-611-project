
library(tidyverse)
pbp_analysis <- read_csv("pbp_analysis.csv")

# Prepare data
ml_data <- pbp_analysis %>%
  select(
    EPA,
    down,
    distance,
    yards_to_goal,
    score_diff,
    play_type_binary,
    year
  ) %>%
  drop_na() %>%
  mutate(
    play_type_binary = as.factor(play_type_binary),
    year = as.factor(year)
  )

# Split into training and testing data by season
train_data <- ml_data %>%
  filter(as.integer(as.character(year)) <= 2024) %>%
  write_csv("train_data.csv")

test_data <- ml_data %>%
  filter(as.integer(as.character(year)) >= 2025) %>%
  write_csv("test_data.csv")

