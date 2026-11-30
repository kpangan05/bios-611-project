
library(glmnet)
library(tidyverse)

x_train <- read_csv("x_train.csv")
x_test <- read_csv("x_test.csv")

y_train <- read_csv("y_train.csv")$EPA
y_test <- read_csv("y_test.csv")$EPA

x_train <- as.matrix(x_train)
x_test <- as.matrix(x_test)

# # 1. Prepare predictor matrices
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

# 2. Cross-validation for LASSO
# alpha = 1 specifies LASSO regression

lasso_model <- cv.glmnet(
  x = x_train,
  y = y_train,
  alpha = 1,
  family = "gaussian",
  nfolds = 5,
  type.measure = "mse",
  standardize = TRUE
)

# 3. Examine optimal lambda values
cat("Lambda minimum:", lasso_model$lambda.min, "\n")
cat("Lambda 1SE:", lasso_model$lambda.1se, "\n")

# 4. Visualize cross-validation results
plot(
  lasso_model,
  main = "LASSO Cross-Validation"
)

# 5. Generate predictions using optimal lambda
lasso_predictions <- as.numeric(
  predict(
    lasso_model,
    newx = x_test,
    s = "lambda.min"
  )
)

write_csv(
  data.frame(predicted = lasso_predictions),
  "lasso_predictions.csv"
)

# 6. Evaluate model performance
lasso_rmse <- sqrt(
  mean((y_test - lasso_predictions)^2)
)

lasso_mae <- mean(
  abs(y_test - lasso_predictions)
)

lasso_r2 <- 1 -
  sum((y_test - lasso_predictions)^2) /
  sum((y_test - mean(y_test))^2)

cat("\nLASSO Regression Results\n")
cat("------------------------\n")
cat("RMSE:", lasso_rmse, "\n")
cat("MAE:", lasso_mae, "\n")
cat("R-squared:", lasso_r2, "\n")

# 7. Examine LASSO coefficients
lasso_coefficients <- as.matrix(
  coef(lasso_model, s = "lambda.min")
)

lasso_coef_df <- data.frame(
  Variable = rownames(lasso_coefficients),
  Coefficient = as.numeric(lasso_coefficients)
) %>%
  filter(Variable != "(Intercept)") %>%
  arrange(desc(abs(Coefficient)))

print(lasso_coef_df)

# 8. Identify variables selected by LASSO
selected_variables <- lasso_coef_df %>%
  filter(Coefficient != 0)

cat("\nSelected Variables:\n")
print(selected_variables)

# 9. Visualize coefficients
ggplot(
  lasso_coef_df,
  aes(
    x = reorder(Variable, Coefficient),
    y = Coefficient,
    fill = Coefficient > 0
  )
) +
  geom_col() +
  coord_flip() +
  scale_fill_manual(
    values = c("TRUE" = "steelblue",
               "FALSE" = "indianred")
  ) +
  labs(
    title = "LASSO Regression Coefficients",
    subtitle = "Predicting College Football EPA",
    x = "Predictor",
    y = "Coefficient",
    fill = "Positive Effect"
  ) +
  theme_minimal()

# 10. Plot observed versus predicted EPA
lasso_plot_data <- data.frame(
  Observed = y_test,
  Predicted = lasso_predictions
)

ggplot(
  lasso_plot_data,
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
    title = "LASSO: Observed vs. Predicted EPA",
    x = "Observed EPA",
    y = "Predicted EPA"
  ) +
  theme_minimal()

# 11. Residual diagnostics
lasso_plot_data <- lasso_plot_data %>%
  mutate(
    Residual = Observed - Predicted
  )

ggplot(
  lasso_plot_data,
  aes(x = Predicted, y = Residual)
) +
  geom_point(alpha = 0.15) +
  geom_hline(
    yintercept = 0,
    color = "red",
    linetype = "dashed"
  ) +
  labs(
    title = "LASSO Residual Diagnostics",
    x = "Predicted EPA",
    y = "Residual"
  ) +
  theme_minimal()