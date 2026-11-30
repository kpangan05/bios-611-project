
library(tidyverse)
library(mgcv)

train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

gam_model <- mgcv::gam(
  EPA ~
    play_type_binary * factor(down) +
    score_diff +
    s(distance, k = 10) +
    s(yards_to_goal, k = 10),
  data = train_data,
  method = "REML"
)

summary(gam_model)

gam_predictions <- predict(
  gam_model,
  newdata = test_data
)

write_csv(
  data.frame(predicted = gam_predictions),
  "gam_predictions.csv"
)

gam_rmse <- sqrt(
  mean((test_data$EPA - gam_predictions)^2
  )
)

gam_mae <- mean(
  abs(test_data$EPA - gam_predictions)
)

gam_r2 <- 1 -
  sum((test_data$EPA - gam_predictions)^2) /
  sum((test_data$EPA - mean(test_data$EPA))^2)

cat("GAM RMSE:", gam_rmse, "\n")
cat("GAM MAE:", gam_mae, "\n")
cat("GAM R-squared:", gam_r2, "\n")

# Visualize smooth terms
plot(
  gam_model,
  pages = 1,
  shade = TRUE,
  shade.col = "lightblue",
  seWithMean = TRUE
)
ggsave("gam_model.png")