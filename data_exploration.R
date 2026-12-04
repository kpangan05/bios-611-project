
library(tidyverse)
pbp_analysis <- read_csv("pbp_analysis.csv")

cat("Total analyzed plays:", nrow(pbp_analysis), "\n")

pbp_analysis %>% count(year)
pbp_analysis %>% count(play_type_binary)

pbp_analysis %>%
  summarise(
    missing_EPA = sum(is.na(EPA)),
    missing_yards = sum(is.na(yards_gained)),
    missing_field_position = sum(is.na(yards_to_goal))
  )

# 6. Descriptive statistics by play type
epa_summary <- pbp_analysis %>%
  group_by(play_type_binary) %>%
  summarise(
    plays = n(),
    mean_EPA = mean(EPA, na.rm = TRUE),
    median_EPA = median(EPA, na.rm = TRUE),
    sd_EPA = sd(EPA, na.rm = TRUE),
    .groups = "drop"
  )

print(epa_summary)

# 7. Visualize EPA distributions
ggplot(
  pbp_analysis,
  aes(x = EPA, fill = play_type_binary)
) +
  geom_density(alpha = 0.4) +
  coord_cartesian(xlim = c(-10, 10)) +
  labs(
    title = "EPA Distributions: Passing vs. Rushing",
    x = "Expected Points Added (EPA)",
    y = "Density",
    fill = "Play Type"
  ) +
  theme_minimal()

ggsave("EPA_distribution.png")

# 8. Compare average EPA by down and play type
epa_by_down <- pbp_analysis %>%
  group_by(down, play_type_binary) %>%
  summarise(
    plays = n(),
    mean_EPA = mean(EPA, na.rm = TRUE),
    .groups = "drop"
  )

print(epa_by_down)

ggplot(
  epa_by_down,
  aes(
    x = factor(down),
    y = mean_EPA,
    color = play_type_binary,
    group = play_type_binary
  )
) +
  geom_line() +
  geom_point() +
  labs(
    title = "Mean EPA by Down and Play Type",
    x = "Down",
    y = "Mean EPA",
    color = "Play Type"
  ) +
  theme_minimal()

ggsave("mean_EPA_by_down_play.png")

ggplot(
  pbp_analysis,
  aes(
    x = factor(down),
    y = EPA,
    fill = play_type_binary
  )
) +
  geom_violin(
    position = position_dodge(width = 0.9),
    alpha = 0.7,
    trim = TRUE
  ) +
  stat_summary(
    fun = median,
    geom = "point",
    shape = 23,
    size = 2,
    color = "black",
    position = position_dodge(width = 0.9)
  ) +
  labs(
    title = "EPA Distribution by Down and Play Type",
    x = "Down",
    y = "EPA",
    fill = "Play Type"
  ) +
  theme_minimal()

ggsave("mean_EPA_by_down_play_violin.png")

# 9. Examine EPA by field position
ggplot(
  pbp_analysis,
  aes(
    x = yards_to_goal,
    y = EPA,
    color = play_type_binary
  )
) +
  geom_smooth(
    method = "gam",
    formula = y ~ s(x, bs = "cs"),
    se = FALSE
  ) +
  scale_x_reverse(limits = c(100, 0)) +
  coord_cartesian(ylim = c(-1, 1)) +
  labs(
    title = "EPA by Field Position",
    x = "Yards to Opponent's Goal Line",
    y = "EPA",
    color = "Play Type"
  ) +
  theme_minimal()

ggsave("EPA_by_field_position.png")

# 10. Examine EPA by distance to first down
ggplot(
  pbp_analysis,
  aes(
    x = distance,
    y = EPA,
    color = play_type_binary
  )
) +
  geom_smooth(
    method = "gam",
    formula = y ~ s(x, bs = "cs"),
    se = FALSE
  ) +
  coord_cartesian(xlim = c(0, 20), ylim = c(-0.5, 0.5)) +
  labs(
    title = "EPA by Distance to First Down",
    x = "Yards to First Down",
    y = "EPA",
    color = "Play Type"
  ) +
  theme_minimal()

ggsave("EPA_by_first_down_distance.png")