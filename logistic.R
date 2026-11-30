
library(caret)
library(pROC)
library(tidyverse)

train_data <- read_csv("train_data.csv")
test_data <- read_csv("test_data.csv")

# 1. binary outcome
train_class <- train_data %>%
  mutate(
    high_EPA = factor(
      ifelse(EPA > 1, "Yes", "No"),
      levels = c("No", "Yes")
    )
  )

test_class <- test_data %>%
  mutate(
    high_EPA = factor(
      ifelse(EPA > 1, "Yes", "No"),
      levels = c("No", "Yes")
    )
  )

# 2. Fit logistic regression
logistic_model <- glm(
  high_EPA ~
    play_type_binary +
    factor(down) +
    distance +
    yards_to_goal +
    score_diff,
  data = train_class,
  family = binomial
)

summary(logistic_model)

# 3. Calculate odds ratios
odds_ratios <- exp(
  coef(logistic_model)
)

print(odds_ratios)

# 4. Predict probabilities
logistic_prob <- predict(
  logistic_model,
  newdata = test_class,
  type = "response"
)

# 5. Classify using 0.50 threshold
logistic_predictions <- factor(
  ifelse(logistic_prob >= 0.50, "Yes", "No"),
  levels = c("No", "Yes")
)

write_csv(
  data.frame(predicted = logistic_predictions),
  "logistic_predictions.csv"
)

# 6. Confusion matrix
confusion <- confusionMatrix(
  logistic_predictions,
  test_class$high_EPA,
  positive = "Yes"
)

print(confusion)

# 7. ROC curve and AUC
roc_model <- roc(
  response = test_class$high_EPA,
  predictor = logistic_prob,
  levels = c("No", "Yes"),
  direction = "<",
  quiet = TRUE
)

cat("Logistic Regression AUC:",
    as.numeric(auc(roc_model)), "\n")

plot(
  roc_model,
  col = "steelblue",
  lwd = 2,
  main = "ROC Curve: High-EPA Classification"
)

abline(
  a = 0,
  b = 1,
  lty = 2,
  col = "red"
)

# 8. Examine predicted probability distribution
ggplot(
  data.frame(
    Probability = logistic_prob,
    Actual = test_class$high_EPA
  ),
  aes(
    x = Probability,
    fill = Actual
  )
) +
  geom_density(alpha = 0.4) +
  labs(
    title = "Predicted Probability of High-EPA Plays",
    x = "Predicted Probability",
    y = "Density",
    fill = "Actual Outcome"
  ) +
  theme_minimal()