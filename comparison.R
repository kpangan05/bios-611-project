
library(tidyverse)

test_data <- read_csv("test_data.csv")
y_test <- read_csv("y_test.csv")$EPA

lm_predictions <- read_csv("lm_predictions.csv")$predicted
interaction_predictions <- read_csv("interaction_predictions.csv")$predicted
# logistic_predictions <- read_csv("logistic_predictions.csv")$predicted
gam_predictions <- read_csv("gam_predictions.csv")$predicted
predictions <- read_csv("predictions.csv")$predicted
xgb_predictions <- read_csv("xgb_predictions.csv")$predicted
lasso_predictions <- read_csv("lasso_predictions.csv")$predicted
ridge_predictions <- read_csv("ridge_predictions.csv")$predicted

metrics <- function(actual, predicted) {

  actual <- as.numeric(actual)
  predicted <- as.numeric(predicted)

  data.frame(
    RMSE = sqrt(mean((actual - predicted)^2, na.rm = TRUE)),
    MAE = mean(abs(actual - predicted), na.rm = TRUE),
    R_squared = 1 - sum((actual - predicted)^2, na.rm = TRUE) /
      sum((actual - mean(actual, na.rm = TRUE))^2, na.rm = TRUE)
  )
}

lm_metrics <- metrics(
  test_data$EPA,
  lm_predictions
)

interaction_metrics <- metrics(
  test_data$EPA,
  interaction_predictions
)

# logistic_metrics <- metrics(
#   test_data$EPA,
#   logistic_predictions
# )

gam_metrics <- metrics(
  test_data$EPA,
  gam_predictions
)

rf_metrics <- metrics(
  test_data$EPA,
  predictions
)

xgb_metrics <- metrics(
  y_test,
  xgb_predictions
)

lasso_metrics <- metrics(
  y_test,
  lasso_predictions
)

ridge_metrics <- metrics(
  y_test,
  ridge_predictions
)

model_comparison <- bind_rows(
  Linear_Regression = lm_metrics,
  Interaction_Regression = interaction_metrics,
  # Logistic_Regression = logistic_metrics,
  GAM = gam_metrics,
  Random_Forest = rf_metrics,
  XGBoost = xgb_metrics,
  LASSO = lasso_metrics,
  Ridge = ridge_metrics,
  .id = "Model"
)

print(model_comparison)

ggplot(
  model_comparison,
  aes(
    x = reorder(Model, RMSE),
    y = RMSE,
    fill = Model
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Model Performance Comparison",
    subtitle = "Root Mean Squared Error (2025 Test Set)",
    x = "Model",
    y = "RMSE"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
ggsave("model_performance_comparison.png")

ggplot(
  model_comparison,
  aes(
    x = reorder(Model, R_squared),
    y = R_squared,
    fill = Model
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Model Predictive Performance",
    subtitle = "R-squared on 2025 Test Set",
    x = "Model",
    y = expression(R^2)
  ) +
  theme_minimal() +
  theme(legend.position = "none")
ggsave("model_predictive_performance.png")
