
library(tidyverse)
train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

interaction_model <- lm(
  EPA ~
    play_type_binary * factor(down) +
    play_type_binary * distance +
    play_type_binary * yards_to_goal +
    score_diff,
  data = train_data
)

summary(interaction_model)

interaction_predictions <- predict(
  interaction_model,
  newdata = test_data
)
write_csv(
  data.frame(predicted = interaction_predictions),
  "interaction_predictions.csv"
)

interaction_rmse <- sqrt(
  mean(
    (test_data$EPA - interaction_predictions)^2
  )
)

interaction_mae <- mean(
  abs(test_data$EPA - interaction_predictions)
)

interaction_r2 <- 1 -
  sum(
    (test_data$EPA - interaction_predictions)^2
  ) /
  sum(
    (test_data$EPA - mean(test_data$EPA))^2
  )

cat("Interaction RMSE:", interaction_rmse, "\n")
cat("Interaction MAE:", interaction_mae, "\n")
cat("Interaction R-squared:", interaction_r2, "\n")

sink("interaction_summary.txt", split = TRUE, type = "output")
summary(interaction_model)
sink()
