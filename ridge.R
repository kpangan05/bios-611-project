
library(glmnet)
library(tidyverse)

x_train <- read_csv("x_train.csv")
x_test <- read_csv("x_test.csv")

y_train <- read_csv("y_train.csv")$EPA
y_test <- read_csv("y_test.csv")$EPA

x_train <- as.matrix(x_train)
x_test <- as.matrix(x_test)

# Prepare predictors
# x_train <- model.matrix(
#   EPA ~ down + distance + yards_to_goal +
#     score_diff + play_type_binary,
#   data = train_data
# )[, -1]
# 
# x_test <- model.matrix(
#   EPA ~ down + distance + yards_to_goal +
#     score_diff + play_type_binary,
#   data = test_data
# )[, -1]
# 
# y_train <- train_data$EPA
# y_test <- test_data$EPA

# Ridge regression: alpha = 0
ridge_model <- cv.glmnet(
  x = x_train,
  y = y_train,
  alpha = 0,
  family = "gaussian",
  nfolds = 5,
  type.measure = "mse",
  standardize = TRUE
)

# Optimal lambda
cat("Optimal Lambda:", ridge_model$lambda.min, "\n")

# Predictions
ridge_predictions <- as.numeric(
  predict(
    ridge_model,
    newx = x_test,
    s = "lambda.min"
  )
)

write_csv(
  data.frame(predicted = ridge_predictions),
  "ridge_predictions.csv"
)

# Performance metrics
ridge_rmse <- sqrt(
  mean((y_test - ridge_predictions)^2)
)

ridge_mae <- mean(
  abs(y_test - ridge_predictions)
)

ridge_r2 <- 1 -
  sum((y_test - ridge_predictions)^2) /
  sum((y_test - mean(y_test))^2)

cat("\nRidge Regression Results\n")
cat("------------------------\n")
cat("RMSE:", ridge_rmse, "\n")
cat("MAE:", ridge_mae, "\n")
cat("R-squared:", ridge_r2, "\n")

# Coefficients
ridge_coef <- as.matrix(
  coef(ridge_model, s = "lambda.min")
)

ridge_coef_df <- data.frame(
  Variable = rownames(ridge_coef),
  Coefficient = as.numeric(ridge_coef)
)

print(ridge_coef_df)

# Cross-validation plot
plot(
  ridge_model,
  main = "Ridge Regression Cross-Validation"
)