
library(xgboost)
library(tidyverse)

train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

# 1. Prepare predictor matrices
x_train <- model.matrix(
  EPA ~ down + distance + yards_to_goal +
    score_diff + play_type_binary,
  data = train_data
)[, -1]

x_test <- model.matrix(
  EPA ~ down + distance + yards_to_goal +
    score_diff + play_type_binary,
  data = test_data
)[, -1]

y_train <- train_data$EPA
y_test <- test_data$EPA

write_csv(as.data.frame(x_train), "x_train.csv")
write_csv(as.data.frame(x_test), "x_test.csv")

write_csv(data.frame(EPA = y_train), "y_train.csv")
write_csv(data.frame(EPA = y_test), "y_test.csv")

# 2. Create XGBoost matrices
dtrain <- xgb.DMatrix(
  data = x_train,
  label = y_train
)

dtest <- xgb.DMatrix(
  data = x_test,
  label = y_test
)

# 3. Fit initial XGBoost model
xgb_params <- list(
  objective = "reg:squarederror",
  eval_metric = "rmse",
  eta = 0.05,
  max_depth = 5,
  subsample = 0.8,
  colsample_bytree = 0.8,
  min_child_weight = 5
)

xgb_model <- xgb.train(
  params = xgb_params,
  data = dtrain,
  nrounds = 250,
  verbose = 0
)

# 4. Generate predictions
xgb_predictions <- predict(
  xgb_model,
  dtest
)

write_csv(
  data.frame(predicted = xgb_predictions),
  "xgb_predictions.csv"
)

# 5. Evaluate model performance
xgb_rmse <- sqrt(
  mean((y_test - xgb_predictions)^2)
)

xgb_mae <- mean(
  abs(y_test - xgb_predictions)
)

xgb_r2 <- 1 -
  sum((y_test - xgb_predictions)^2) /
  sum((y_test - mean(y_test))^2)

cat("\nXGBoost Regression Results\n")
cat("--------------------------\n")
cat("RMSE:", xgb_rmse, "\n")
cat("MAE:", xgb_mae, "\n")
cat("R-squared:", xgb_r2, "\n")

# 6. Hyperparameter tuning
# Preliminary comparison using the 2025 test set.
# For final inference, tune within training data only.

parameter_grid <- expand.grid(
  max_depth = c(2, 4, 6),
  eta = c(0.01, 0.05, 0.1),
  min_child_weight = c(1, 5)
)

xgb_results <- data.frame()

for (i in 1:nrow(parameter_grid)) {
  
  params <- list(
    objective = "reg:squarederror",
    eval_metric = "rmse",
    max_depth = parameter_grid$max_depth[i],
    eta = parameter_grid$eta[i],
    min_child_weight = parameter_grid$min_child_weight[i],
    subsample = 0.8,
    colsample_bytree = 0.8
  )
  
  model <- xgb.train(
    params = params,
    data = dtrain,
    nrounds = 250,
    verbose = 0
  )
  
  predictions <- predict(model, dtest)
  
  rmse <- sqrt(
    mean((y_test - predictions)^2)
  )
  
  xgb_results <- rbind(
    xgb_results,
    data.frame(
      max_depth = params$max_depth,
      eta = params$eta,
      min_child_weight = params$min_child_weight,
      RMSE = rmse
    )
  )
}

cat("\nHyperparameter Results:\n")

print(
  xgb_results %>%
    arrange(RMSE)
)

# 7. Variable importance
xgb_importance <- xgb.importance(
  model = xgb_model
)

print(xgb_importance)

xgb.plot.importance(
  importance_matrix = xgb_importance,
  main = "XGBoost Variable Importance"
)

# 8. Observed versus predicted EPA
prediction_data <- data.frame(
  Observed = y_test,
  Predicted = xgb_predictions
)

ggplot(
  prediction_data,
  aes(x = Observed, y = Predicted)
) +
  geom_point(alpha = 0.15) +
  geom_abline(
    slope = 1,
    intercept = 0,
    color = "red",
    linetype = "dashed"
  ) +
  labs(
    title = "XGBoost: Observed vs. Predicted EPA",
    x = "Observed EPA",
    y = "Predicted EPA"
  ) +
  theme_minimal()

# 9. Residual diagnostics
prediction_data <- prediction_data %>%
  mutate(
    Residual = Observed - Predicted
  )

ggplot(
  prediction_data,
  aes(x = Predicted, y = Residual)
) +
  geom_point(alpha = 0.15) +
  geom_hline(
    yintercept = 0,
    color = "red",
    linetype = "dashed"
  ) +
  labs(
    title = "XGBoost Residual Diagnostics",
    x = "Predicted EPA",
    y = "Residual"
  ) +
  theme_minimal()