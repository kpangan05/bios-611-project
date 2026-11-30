
library(randomForest)
library(ranger)
library(tidyverse)

train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

# Train Random Forest
set.seed(611)

rf_model <- ranger(
  EPA ~ . - year,
  data = train_data,
  num.trees = 500,
  importance = "permutation",
  num.threads = parallel::detectCores() - 1
)

predictions <- predict(rf_model, data = test_data)$predictions

write_csv(
  data.frame(predicted = predictions),
  "predictions.csv"
)

rmse <- sqrt(mean((test_data$EPA - predictions)^2))
mae <- mean(abs(test_data$EPA - predictions))

r2 <- 1 - sum((test_data$EPA - predictions)^2) /
  sum((test_data$EPA - mean(test_data$EPA))^2)

print(rmse)
print(mae)
print(r2)

importance <- sort(
  rf_model$variable.importance,
  decreasing = TRUE
)

importance

# Variable importance
importance_df <- data.frame(
  Variable = names(rf_model$variable.importance),
  Importance = rf_model$variable.importance
) %>%
  arrange(desc(Importance))

ggplot(importance_df, aes(
  x = reorder(Variable, Importance),
  y = Importance
)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(
    title = "Random Forest Variable Importance",
    subtitle = "Predicting CFB Expected Points Added (EPA)",
    x = "Predictor",
    y = "Permutation Importance"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.y = element_text(size = 10)
  )

ggsave("rf_variable_importance.png")