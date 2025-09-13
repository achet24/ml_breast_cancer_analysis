options(digits = 3)
library(matrixStats)
library(tidyverse)
library(caret)
library(dslabs)
data(brca)

# Understanding the dataset

# Trying to understand how many samples are in the data set and what qualities they have.
dim(brca) # Wrong code - returned NULL because brca is a vector/list and therefore does not have dimensions
dim(brca)
View(brca) #

# Perhaps checking each row is better
dim(brca$x) # Answer: 569 30 Hence, 569 samples and 30 predictors - x is a matrix/dataframe and a componenent of brca, therefore it works
dim(brca$y) # NULL

View(brca$x)
View(brca$y)
# What portion of the samples are malignant?
# "B" = Benign; "M" = Malignant

sum(brca$y == "M") # Answer: 212 samples are malignant
proportion <- 212/569
print(proportion) # Answer: 0.373 proportion of the samples are malignant

# Which column number has the highest mean?
# Calculate the mean of each of column
col_means <- colMeans(brca$x)
highest_mean_col <- which.max(col_means)
highest_mean_col # area_worst = 24

# Which column has the lowest standard deviation
col_sds <- apply(brca$x, 2, sd)
# margin = 2 -> operates across columns
lowest_col <- which.min(col_sds)
lowest_col # fractul_dim_se = 20

# Scaling
?sweep # Returns an array obtained from an input array of values that performs mathematical operations on a row or column of a matrix
?apply # Performs a function on an array or matrix
# subract the col means of x, then divide by the col standard deviations of x
scaler_sub <- sweep(brca$x, 2, col_means, "-")
scale_sds <- sweep(scaler_sub, 2, col_sds, "/")

col1_sds <- apply(scale_sds, 2, sd)
col1_sds # Standard Deviation of 1st column = 1
med <- apply(scale_sds, 2, median)
med # Median Value of 1st column = -0.2149


?prcomp # Principal components analysis.
results_pca <- prcomp(scale_sds)
pca_sds <- results_pca$sdev
pca_var <- pca_sds^2
pca_var_explained <- pca_var / sum(pca_var)
pca_var_explained[1] # Proportion of variance by the first principal component: 0.443

cumulative_var_explained <- cumsum(pca_var_explained)
num_components_90 <- which(cumulative_var_explained >= 0.9)[1] # find the frist index where the cumulative variance reaches or exceeds 90%
num_components_90

# Will plot first two principle components with color coordinating benign and malignant
# Data frame
pca_data <- data.frame(PC1 = results_pca$x[, 1],
                       PC2 = results_pca$x[, 2],
                       Tumortype = brca$y)
ggplot(pca_data, aes(x = PC1, y = PC2, color = Tumortype)) +
  geom_point(alpha = 0.7, size = 2) +
  labs(title = "PCA: First Two Principal Components",
       x = "Principal Component 1",
       y = "Principal Component 2",
       color = "Tumor Type") +
  theme_minimal() 
# Noticed from graph that malignant tumors tend to have larger values of PC1 than benign tumors.


# Creating box plot of first 10 PCs grouped by tumor type
pc_df <- as.data.frame(results_pca$x[, 1:10])
pc_df$TumorType <- brca$y

library(tidyr)
pc_long <- pivot_longer(pc_df, cols = starts_with("PC"), 
                        names_to = "PrincipalComponent", 
                        values_to = "Value")

# Plot boxplots
library(ggplot2)
ggplot(pc_long, aes(x = PrincipalComponent, y = Value, fill = TumorType)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.7) +
  labs(title = "Boxplot of First 10 Principal Components by Tumor Type",
       x = "Principal Component",
       y = "Value",
       fill = "Tumor Type") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
# PC1 is significantly different by tumor type that there is no overlap in the interquartile ranges (IQRs) for benign and malignant samples.
# So far, I have identified different tumor types and whether or not that tumor type is malignant or benign.



# My goals is to create an ensemble method that predicts whether or not a patient has a malignant or benign breast cancer tumor with high accuracy.
set.seed(1) 
test_index <- createDataPartition(brca$y, times = 1, p = 0.2, list = FALSE)
test_x <- scale_sds[test_index,]
test_y <- brca$y[test_index]
train_x <- scale_sds[-test_index,]
train_y <- brca$y[-test_index]


# Proportion of training set that is benign
proportion_B <- sum(train_y == "B") / length(train_y)
proportion_B # 0.628

# Proportion of test set that is benign
pro_B_test <- sum(test_y == "B") / length(test_y)
pro_B_test # 0.626


# Logistic regression model using all predictors
?train
?trainControl()
log_reg <- train(train_x, train_y, method = "glm")
pred_log <- predict(log_reg, newdata = test_x)
confusionMatrix(pred_log, test_y) # Accuracy = 0.939
length(pred_log)


# Loess model
install.packages("gam")
library(gam)
set.seed(5)
loess_model <- train(train_x, train_y, method = "gamLoess")
pred_loess <- predict(loess_model, newdata = test_x) # Had typo here: newdata, not new_data
confusionMatrix(pred_loess, test_y) # Accuracy = 0.93

# K-nearest neighbors model
set.seed(7)
?seq
k_vals <- seq(3, 11, 2)
k_vals # 3-11 every odd value
k_grid <- expand_grid(k = k_vals) # making a tuneGrid of k values - there's an error here because expand_grid is not interpreted as a dataframe apparently
k_grid <- data.frame(k = k_vals)
knn_model <- train(train_x, train_y, method = "knn", tuneGrid = k_grid)
knn_model$bestTune # k = 7
pred_knn <- predict(knn_model, test_x)
confusionMatrix(pred_knn, test_y) # Accuracy = 0.974

# Random Forest Model
set.seed(9)
tuneGrid = data.frame(mtry = c(3, 5, 7, 9))
rf_model <- train(train_x, train_y, method = "rf", tuneGrid = tuneGrid)
rf_model$bestTune # mtry value with highest accuracy = 5
pred_rf <- predict(rf_model, newdata = test_x)
confusionMatrix(pred_rf, test_y) # Accuracy = 0.948
important_var <- varImp(rf_model)
important_var # Most important variable: area_worst
plot(rf_model) # Double checked that mtry = 5 for highest accuracy


# Ensemble
ensemble_preds <- data.frame(
  log = pred_log,
  loess = pred_loess,
  knn = pred_knn,
  rf = pred_rf
)
counterBM <- function(preds) {
  apply(preds, 1, function(row) {
    names(sort(table(row), decreasing = TRUE))[1]
  })
}

ensemble_final <- counterBM(ensemble_preds)
accuracy <- mean(ensemble_final == test_y)
accuracy # Accuracy = 0.965
# code above didnt work

ensemble_final<- factor(ensemble_final, levels = levels(test_y))
accuracy <- mean(ensemble_final == test_y)
accuracy # 0.965


# Diff method
ensemble_preds <- data.frame(
  log = pred_log,
  loess = pred_loess,
  knn = pred_knn,
  rf = pred_rf
)
ensemble_preds_char <- as.data.frame(lapply(ensemble_preds, as.character))

majority_vote <- function(preds) {
  apply(preds, 1, function(row) {
    names(sort(table(row), decreasing = TRUE))[1]
  })
}

ensemble_final <- majority_vote(ensemble_preds_char)
ensemble_final <- factor(ensemble_final, levels = levels(test_y))
accuracy <- mean(ensemble_final == test_y)
accuracy

# Making table of all accuracy
preds <- data.frame(
  log = pred_log,
  loess = pred_loess,
  knn = pred_knn,
  rf = pred_rf,
  ensemble = ensemble_final
)

preds_fixed <- as.data.frame(lapply(preds, function(p) {
  factor(p, levels = levels(test_y))
}))

accuracies <- function(preds_df) {
  sapply(preds_df, function(p) {
    cm <- confusionMatrix(p, test_y)
    cm$overall["Accuracy"]
  })
}

acc_vals <- accuracies(preds_fixed)
data_accuracy <- data.frame(
  Model = names(acc_vals),
  Accuracy = as.numeric(acc_vals)
)
print(data_accuracy) # knn model had the highest accuracy
