# EXECUTION GUIDE - Diabetic Retinopathy Binary Classification

## 🎯 Three Ways to Run This Project

---

## Method 1: Quick Start (Recommended for First Time)

**Purpose**: Verifies setup and runs the complete pipeline

### Steps:
1. Open MATLAB
2. Navigate to project directory:
   ```matlab
   cd 'path/to/DR_Binary_Classification'
   ```
3. Run quick start:
   ```matlab
   quick_start
   ```

**What it does**:
- ✅ Checks all required files are present
- ✅ Verifies MATLAB toolboxes
- ✅ Validates Excel annotation file
- ✅ Checks for image directory (optional)
- ✅ Runs the main pipeline automatically

**Expected output**:
```
STEP 1: Verifying setup...
✓ main_DR_pipeline.m found
✓ train_logistic_regression.m found
...
SETUP VERIFICATION COMPLETE
Press any key to start the pipeline...
```

---

## Method 2: Direct Pipeline Execution

**Purpose**: Run the complete analysis directly

### Steps:
```matlab
% In MATLAB command window:
main_DR_pipeline
```

**Runtime**: 2-5 minutes (with synthetic features)

**Output Location**: `./results/`

**Generated Files**:
- `selected_subset.csv` - Balanced dataset
- `features_table.csv` - Extracted features
- `statistical_tests.csv` - Statistical analysis
- `model_comparison.csv` - Model performance
- `all_models_results.mat` - Complete results
- `figures/*.png` - 11 visualization files

---

## Method 3: Step-by-Step Execution (For Learning/Debugging)

**Purpose**: Execute each task individually for understanding

### Task 1-2: Data Loading and Subset Selection
```matlab
% Load annotations
data = readtable('Annotations_of_the_classifications.xlsx');

% Create binary labels
data.BinaryLabel = double(~strcmp(data.Status, 'No DR signs'));

% Select balanced subset
n_per_class = 100;
idx_no_dr = find(data.BinaryLabel == 0);
idx_dr = find(data.BinaryLabel == 1);

selected_no_dr = datasample(idx_no_dr, n_per_class, 'Replace', false);
selected_dr = datasample(idx_dr, n_per_class, 'Replace', false);

selected_data = data([selected_no_dr; selected_dr], :);
```

### Task 3: Feature Extraction (With Real Images)
```matlab
% Extract features from a single image
features = extract_features_from_image('fundus_images/1.jpg');

% Or batch process all images
batch_extract_features('./fundus_images/', 'features.csv');
```

### Task 4: Statistical Analysis
```matlab
% Load features
feature_data = readtable('features_table.csv');
X = feature_data{:, 1:15};  % Features
y = feature_data.BinaryLabel;  % Labels

% Descriptive statistics
fprintf('Mean: %.2f\n', mean(X(:,1)));
fprintf('Std: %.2f\n', std(X(:,1)));

% Inferential statistics (t-test)
feat_no_dr = X(y == 0, 1);
feat_dr = X(y == 1, 1);
[h, p, ci, stats] = ttest2(feat_no_dr, feat_dr);
fprintf('t-statistic: %.4f, p-value: %.6f\n', stats.tstat, p);
```

### Task 5: Visualizations
```matlab
% Create all visualizations
create_visualizations(X, feature_names, feature_table, './figures/');
```

### Task 6: Train Individual Models
```matlab
% Prepare data
X_standardized = (X - mean(X)) ./ std(X);

% Split train/test
cv = cvpartition(y, 'HoldOut', 0.3);
X_train = X_standardized(cv.training, :);
y_train = y(cv.training);
X_test = X_standardized(cv.test, :);
y_test = y(cv.test);

% Train Logistic Regression
[model_lr, metrics_lr] = train_logistic_regression(X_train, y_train, X_test, y_test);
fprintf('Accuracy: %.2f%%\n', metrics_lr.accuracy * 100);

% Train k-NN
[model_knn, metrics_knn] = train_knn(X_train, y_train, X_test, y_test, 5);
fprintf('Accuracy: %.2f%%\n', metrics_knn.accuracy * 100);

% Train Decision Tree
[model_dt, metrics_dt] = train_decision_tree(X_train, y_train, X_test, y_test);
fprintf('Accuracy: %.2f%%\n', metrics_dt.accuracy * 100);

% Train LDA
[model_lda, metrics_lda] = train_lda(X_train, y_train, X_test, y_test);
fprintf('Accuracy: %.2f%%\n', metrics_lda.accuracy * 100);
```

---

## 📊 Understanding the Output

### Console Output Structure:
```
========================================
DR BINARY CLASSIFICATION PIPELINE
========================================

Task 1-2: Loading and refining dataset...
Total images in annotations: 757

Original class distribution:
  No DR signs: 187
  [DR classes]: 570

Binary class distribution:
  No_DR: 187
  DR: 570

Selected subset size: 200 images
  - No_DR: 100
  - DR: 100

========================================
Task 3: Feature Engineering
========================================

Extracted 15 features from 200 images.

========================================
Task 4: Descriptive Statistics
========================================

Feature                   Mean      Median         Std         Min         Max
------------------------------------------------------------------------------------
Mean_Intensity          107.50      108.23       18.50       65.00      155.00
...

--- Inferential Statistics ---
Feature                   t-statistic     p-value    Significant?
----------------------------------------------------------------------
Mean_Intensity                5.4523      0.000001            ***
...

========================================
Task 5: Creating Visualizations
========================================

  1. Feature distribution histograms...
  2. Box plots for class comparison...
  ...
  All visualizations saved successfully!

========================================
Task 6: Machine Learning Models
========================================

Training Model 1: Logistic Regression...
  Accuracy: 85.00%, Sensitivity: 82.00%, Specificity: 88.00%

Training Model 2: k-NN...
  Accuracy: 82.00%, Sensitivity: 80.00%, Specificity: 84.00%

...

========================================
MODEL PERFORMANCE COMPARISON
========================================

Model                 Accuracy  Sensitivity  Specificity  Precision  F1_Score  AUC
-----------------------------------------------------------------------------------
LogisticRegression       0.85         0.82         0.88       0.86      0.84  0.90
kNN                      0.82         0.80         0.84       0.82      0.81  0.87
...

*** BEST MODEL: LogisticRegression ***
Accuracy: 85.00%
Sensitivity: 82.00%
...

========================================
PIPELINE COMPLETED SUCCESSFULLY
========================================
```

---

## 🔧 Customization Options

### Adjust Training Parameters

#### Logistic Regression
```matlab
% In train_logistic_regression.m, lines 42-44:
learning_rate = 0.01;      % Try: 0.001, 0.01, 0.1
n_iterations = 1000;       % Try: 500, 2000, 5000
lambda = 0.01;             % L2 regularization: 0, 0.001, 0.1
```

#### k-NN
```matlab
% In main_DR_pipeline.m, line 201:
[model_knn, metrics_knn] = train_knn(X_train, y_train, X_test, y_test, 5);
                                                                         % ^ Change k: 3, 5, 7, 9
```

#### Decision Tree
```matlab
% In train_decision_tree.m, lines 29-31:
max_depth = 10;            % Try: 5, 10, 15, 20
min_samples_split = 5;     % Try: 2, 5, 10
min_samples_leaf = 2;      % Try: 1, 2, 5
```

### Change Train/Test Split
```matlab
% In main_DR_pipeline.m, line 173:
test_ratio = 0.3;          % Try: 0.2, 0.3, 0.4
```

### Modify Subset Size
```matlab
% In main_DR_pipeline.m, line 108:
n_samples_per_class = 100; % Try: 50, 100, 150
```

---

## 🐛 Troubleshooting

### Issue 1: "Out of memory"
**Solution**:
```matlab
% Reduce dataset size
n_samples_per_class = 50;  % Instead of 100

% Or clear workspace
clear; close all; clc;
```

### Issue 2: "Undefined function"
**Solution**:
```matlab
% Add project directory to path
addpath(genpath(pwd));

% Or check file location
which train_logistic_regression  % Should show file path
```

### Issue 3: Excel file error
**Solution**:
```matlab
% Ensure Excel file is closed in other programs
% Or read manually:
data = readtable('Annotations_of_the_classifications.xlsx');
```

### Issue 4: Figures not displaying
**Solution**:
```matlab
% Enable figure visibility
set(0, 'DefaultFigureVisible', 'on');

% Or check figures folder
dir('./results/figures/')
```

### Issue 5: Slow execution
**Solution**:
```matlab
% Reduce k-NN computations (most time-consuming)
% In train_knn.m, use k=3 instead of k=5

% Or reduce training data
n_samples_per_class = 50;
```

---

## 📈 Expected Timeline

| Task | Runtime | Output |
|------|---------|--------|
| Setup & Data Loading | 5 sec | Console output |
| Feature Extraction* | 10-15 min | features_table.csv |
| Statistical Analysis | 10 sec | statistical_tests.csv |
| Visualizations | 30 sec | 11 PNG files |
| Model Training | 1-2 min | model_comparison.csv |
| **Total** | **2-5 min** | All outputs |

*With synthetic features: 10 sec  
*With real images: 10-15 min depending on image count

---

## ✅ Success Indicators

After successful execution, you should see:

### Files Created:
```
results/
├── selected_subset.csv
├── features_table.csv
├── extracted_features.mat
├── statistical_tests.csv
├── model_comparison.csv
├── all_models_results.mat
└── figures/
    ├── fig1_feature_distributions.png
    ├── fig2_boxplots_comparison.png
    ├── fig3_correlation_heatmap.png
    ├── fig4_2d_scatter_plots.png
    ├── fig5_3d_scatter_plot.png
    ├── fig6_feature_importance.png
    ├── fig7_model_accuracy_comparison.png
    ├── fig8_multi_metric_radar.png
    ├── fig9_roc_curves_comparison.png
    ├── fig10_confusion_matrices.png
    └── fig11_detailed_metrics_comparison.png
```

### Console Messages:
- ✅ "PIPELINE COMPLETED SUCCESSFULLY"
- ✅ "All visualizations saved successfully"
- ✅ "All model comparison visualizations saved successfully"
- ✅ Best model identified with performance metrics

---

## 🎓 Next Steps After Execution

### For Research Paper:
1. Review `model_comparison.csv`
2. Select best model
3. Include figures in manuscript
4. Report statistical tests from `statistical_tests.csv`
5. Cite mathematical formulas from documentation

### For Further Development:
1. Implement cross-validation
2. Add ensemble methods
3. Feature selection analysis
4. Hyperparameter optimization
5. External validation on new dataset

### For Learning:
1. Study `mathematical_formulas_documentation.m`
2. Step through each training function
3. Modify hyperparameters
4. Experiment with feature engineering
5. Compare algorithm performance

---

## 📞 Quick Reference

| Action | Command |
|--------|---------|
| Run complete pipeline | `main_DR_pipeline` |
| Quick start with verification | `quick_start` |
| Extract features from image | `extract_features_from_image('path/to/image.jpg')` |
| Batch extract features | `batch_extract_features('./images/', 'output.csv')` |
| Train single model | `[model, metrics] = train_logistic_regression(X_tr, y_tr, X_te, y_te)` |
| View help | `help function_name` |
| Check file location | `which filename` |
| Clear workspace | `clear; close all; clc;` |

---

## 🎉 You're Ready!

Choose your execution method and start the analysis. The pipeline is fully automated and will guide you through each step with progress indicators.

**Recommended First Run**: Use `quick_start` to verify everything works correctly.

---

**Happy Analyzing! 🔬📊**
