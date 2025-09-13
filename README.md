# 🧠 Machine Learning Approaches for Breast Cancer Tumor Classification

## 📌 Abstract
This project investigates the performance of several machine learning models on the **Breast Cancer Wisconsin (Diagnostic) Dataset**. The primary objective is to predict whether a tumor is **benign** or **malignant** based on 30 numerical predictors. Multiple classifiers were evaluated, including logistic regression, loess regression, k-nearest neighbors, and random forests. An ensemble method was also implemented to combine model predictions for improved robustness.

---

## 1️⃣ Introduction
Breast cancer classification is a critical problem in medical diagnostics. Early and accurate identification of malignant tumors can significantly improve treatment outcomes. This study applies a range of machine learning methods to compare predictive performance and identify the most accurate classifier.

---

## 2️⃣ Dataset Overview
- **Source:** `dslabs` R package (`brca`)  
- **Samples:** 569  
- **Predictors:** 30 numerical features  
- **Classes:**  
  - Benign (`B`)  
  - Malignant (`M`)  
- **Class Distribution:**  
  - Malignant: 37.3%  
  - Benign: 62.7%  

---

## 3️⃣ Methodology

### 🔧 3.1 Data Preprocessing
- Standardized all predictors to mean 0 and standard deviation 1.
- Applied Principal Component Analysis (PCA); first 10 PCs explained over 90% of the variance.

### 🧪 3.2 Train/Test Split
- **Training set:** 80%  
- **Test set:** 20%  
- Used stratified sampling to preserve class proportions.

### 🤖 3.3 Models Trained
- **Logistic Regression (GLM)**  
- **Loess Regression (`gamLoess`)**  
- **K-Nearest Neighbors (KNN)**  
  - Tuned `k` from 3 to 11 (odd values)  
- **Random Forests (RF)**  
  - Tuned `mtry` from 3 to 9  
- **Ensemble Method:**  
  - Majority voting across the four models

---

## 4️⃣ Results

| Model                     | Accuracy |
|---------------------------|----------|
| Logistic Regression       | 0.939    |
| Loess Regression          | 0.930    |
| KNN (k = 7)               | **0.974** |
| Random Forest (mtry = 5)  | 0.948    |
| **Ensemble (Voting)**     | 0.965    |

- 🏆 **KNN** achieved the highest individual accuracy (97.4%).  
- 🧩 The **ensemble method** (96.5%) showed strong generalization by combining multiple models.  
- 🔍 Random Forest feature importance identified `area_worst` as the most influential predictor.

---

## 5️⃣ Discussion
Simple models like KNN can outperform more complex ones such as Random Forests on this dataset. The ensemble approach offers a balanced solution, reducing overfitting and leveraging the strengths of each model.

---

## 6️⃣ Conclusion
Machine learning models can effectively classify breast tumors with high accuracy. The KNN model performed best individually, while the ensemble method provided a reliable and robust alternative. Future work could explore boosting, stacking, cross-validation, and feature selection for deeper insights and improved performance.

---

## 7️⃣ Reproducibility

To reproduce the results, install the required R packages:

```r
install.packages(c("dslabs", "caret", "ggplot2", "matrixStats", "gam"))
