<div align="center">

# Maternal Health Risk Prediction

**Classifying pregnancies as low, moderate or high risk with machine learning**

![Python](https://img.shields.io/badge/Python-3-3776AB?logo=python&logoColor=white)
![R](https://img.shields.io/badge/R-data_preparation-276DC3?logo=r&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-F7931E?logo=scikitlearn&logoColor=white)
![TensorFlow](https://img.shields.io/badge/TensorFlow-FF6F00?logo=tensorflow&logoColor=white)
![CatBoost](https://img.shields.io/badge/CatBoost-FFCC00)
![SHAP](https://img.shields.io/badge/Explained_with-SHAP-8A2BE2)

**Test accuracy 93.6% · Macro F1 0.930 · ROC AUC 0.975 to 0.994**

[Results](#results) · [Method](#method) · [Data](#data) · [Run it](#run-it)

</div>

---

## About

Many complications in pregnancy can be managed if high-risk mothers are found early. This project predicts a pregnancy's **risk level (low, moderate or high)** from routine clinical measurements such as blood pressure, haemoglobin and blood glucose, so that care can be directed to the mothers who need it most.

The project has two parts:

| Part | File | What it does |
|---|---|---|
| Data preparation in R | [`midlab_project_ds.R`](midlab_project_ds.R) | Cleaning, imputation, outlier handling, normalisation, feature selection and PCA on one dataset |
| Modelling in Python | [`DS.ipynb`](DS.ipynb) | Trains four models and a weighted ensemble on the combined data, evaluates them and explains the predictions with SHAP |

This is an ongoing research project, with the results intended for a paper.

---

## Results

On the held-out test set of 4,500 records, the **weighted ensemble** performed best:

| Model | Accuracy | Precision | Recall | Macro F1 |
|---|---:|---:|---:|---:|
| **Weighted ensemble** | **93.62%** | **0.944** | **0.922** | **0.930** |
| HistGradientBoosting | 93.58% | 0.944 | 0.923 | 0.930 |
| CatBoost | 93.53% | 0.943 | 0.922 | 0.930 |
| Neural network | 93.40% | 0.943 | 0.920 | 0.928 |
| Extra Trees | 92.36% | 0.933 | 0.909 | 0.917 |

Precision, recall and F1 are macro averages across the three classes.

**By risk level (ensemble):**

| Risk level | Precision | Recall | F1 | Test records |
|---|---:|---:|---:|---:|
| Low | 0.96 | 0.99 | 0.97 | 1,815 |
| Moderate | 0.88 | 0.95 | 0.91 | 1,584 |
| High | 0.99 | 0.83 | 0.90 | 1,101 |

When the model says a pregnancy is high risk it is almost always right (precision 0.99), and it finds 83% of the high-risk cases. Most of the high-risk cases it misses are labelled moderate rather than low, as the confusion matrix shows.

| Confusion matrix | ROC curves |
|:---:|:---:|
| <img src="figures/confusion-matrix.png" alt="Confusion matrix of the weighted ensemble on the test set" width="100%"> | <img src="figures/roc-curves.png" alt="ROC curves: Low AUC 0.994, Moderate AUC 0.975, High AUC 0.981" width="100%"> |

### What drives the predictions

**Haemoglobin** is by far the most important feature, followed by **HIV status**, **age**, **systolic blood pressure** and **fasting glucose**. The SHAP plot shows how each feature pushes the prediction towards high risk.

| CatBoost feature importance | SHAP values for the high-risk class |
|:---:|:---:|
| <img src="figures/feature-importance.png" alt="CatBoost feature importance led by haemoglobin and HIV status" width="100%"> | <img src="figures/shap-summary.png" alt="SHAP summary plot for the high-risk class" width="100%"> |

---

## Method

### Data preparation (R)

The R script works on the moderate-burden dataset of 10,000 records:

1. **Missing values:** adds missing values on purpose to practise handling them, then compares dropping rows with mean and mode imputation
2. **Noise and outliers:** adds impossible values (such as an age of 250), finds outliers with the IQR rule and removes them
3. **Transformation:** log transform of fasting glucose, min-max normalisation and standardisation
4. **Exploration:** summary statistics, histograms, bar charts, box plots and a correlation heatmap
5. **Feature selection:** keeps numeric features with a correlation of at least 0.1 with the risk level, and categorical features with a chi-square p-value below 0.05
6. **PCA** to see how the features group together
7. **Output:** saves the cleaned dataset and an 80/20 train-test split

### Modelling (Python)

1. **Data:** combines the low, moderate and high-burden datasets into **30,000 records with 18 columns**
2. **Target:** encodes the risk level as low = 0, moderate = 1, high = 2
3. **Features:** 12 clinical measurements: age, gravidity, parity, gestational age, pre-pregnancy BMI, systolic and diastolic blood pressure, haemoglobin, fasting glucose, proteinuria, HIV status and number of antenatal care visits
4. **Split:** 70% training, 15% validation and 15% test, stratified by risk level
5. **Preprocessing:** median imputation, and standard scaling for the neural network
6. **Class balance:** class weights, so the smaller high-risk class counts more in training
7. **Models:**
   - **CatBoost:** 700 iterations, depth 6, with early stopping on the validation set
   - **Extra Trees:** 400 trees with balanced class weights
   - **HistGradientBoosting:** 250 iterations with sample weights
   - **Neural network:** dense layers of 128, 64 and 32 units with batch normalisation, dropout and L2 regularisation, trained with Adam, early stopping and learning-rate reduction
8. **Ensemble:** a grid search on the validation set picks the weights that give the best macro F1. The best mix was 40% HistGradientBoosting, 40% neural network and 20% Extra Trees.
9. **Evaluation:** accuracy, macro precision, recall and F1, a confusion matrix, ROC and precision-recall curves, and a separate high-risk versus not-high-risk report
10. **Explanation:** CatBoost feature importance, and SHAP summary and dependence plots for the high-risk class

---

## Data

[`maternal_all_dataset.zip`](maternal_all_dataset.zip) contains:

| File | Rows | What it is |
|---|---:|---|
| `maternal_moderate_burden(orginal).csv` | 10,000 | The moderate-burden dataset as received |
| `maternal_moderate_burden_5210.csv` | 10,000 | The copy the R script reads |
| `maternal_updated_dataset.csv` | 9,994 | Cleaned dataset written by the R script |
| `maternal_train.csv` | 7,995 | Training set with the selected features |
| `maternal_test.csv` | 1,999 | Test set with the selected features |

Each record has 18 columns, including the 12 clinical measurements above, anaemia status, delivery mode, primary complication, pregnancy outcome and the **risk level**.

> [!NOTE]
> The notebook also needs `maternal_low_burden.csv` and `maternal_high_burden.csv`, which are not in this repository. Add them next to the moderate-burden file to reproduce the 30,000-record results.

---

## Run it

### Python notebook

The notebook is set up for **Google Colab**:

1. Open [`DS.ipynb`](DS.ipynb) in Colab.
2. Run the first cell to install CatBoost, SHAP and openpyxl.
3. When the upload prompt appears, upload `maternal_low_burden.csv`, `maternal_moderate_burden.csv` and `maternal_high_burden.csv`.
4. Run the remaining cells in order.

To run it outside Colab, replace the upload cell with `pd.read_csv()` calls and install `numpy`, `pandas`, `matplotlib`, `seaborn`, `scikit-learn`, `tensorflow`, `catboost` and `shap`.

### R script

1. Unzip the dataset and put `maternal_moderate_burden_5210.csv` in your R working directory.
2. Install the packages: `install.packages(c("dplyr", "factoextra"))`
3. Run [`midlab_project_ds.R`](midlab_project_ds.R) in RStudio.

---

## Built with

Python · pandas · NumPy · scikit-learn · CatBoost · TensorFlow and Keras · SHAP · Matplotlib · seaborn · R · dplyr · factoextra

## Author

**Mohaimenur Rahman Mahin**, B.Sc. in Computer Science and Engineering, American International University-Bangladesh (AIUB)
