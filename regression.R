
library(tidyverse)

train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

# model <- lm(
#   EPA ~ play_type_binary *
#     (
#       factor(down) +
#         splines::ns(distance, df = 4) +
#         splines::ns(yards_to_goal, df = 4)
#     ) +
#     factor(year) +
#     score_diff,
#   data = pbp_analysis
# )
# 
# summary(model)

lm_model <- lm(
  EPA ~
    down +
    distance +
    yards_to_goal +
    score_diff +
    play_type_binary,
  data = train_data
)

summary(lm_model)

# Predictions
lm_predictions <- predict(
  lm_model,
  newdata = test_data
)
write_csv(
  data.frame(predicted = lm_predictions),
  "lm_predictions.csv"
)

# Performance metrics
lm_rmse <- sqrt(
  mean((test_data$EPA - lm_predictions)^2)
)

lm_mae <- mean(
  abs(test_data$EPA - lm_predictions)
)

lm_r2 <- 1 -
  sum((test_data$EPA - lm_predictions)^2) /
  sum((test_data$EPA - mean(test_data$EPA))^2)

cat("Linear Regression RMSE:", lm_rmse, "\n")
cat("Linear Regression MAE:", lm_mae, "\n")
cat("Linear Regression R-squared:", lm_r2, "\n")