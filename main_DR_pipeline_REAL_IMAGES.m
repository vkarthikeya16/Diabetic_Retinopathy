%% =======================================================================
%% DIABETIC RETINOPATHY BINARY CLASSIFICATION - WITH REAL IMAGES
%% =======================================================================
% This version extracts features from ACTUAL retinal fundus images
% Modified from original synthetic version
%% =======================================================================

clear all; close all; clc;

%% Configuration and Paths
fprintf('\n========================================\n');
fprintf('DR CLASSIFICATION - REAL IMAGES\n');
fprintf('========================================\n\n');

% Add function paths
addpath('functions');

% Set random seed for reproducibility
rng(42);

% Define paths (USER: MUST UPDATE THESE!)
dataPath = 'data/images/';  % Directory with 1.jpg, 2.jpg, etc.
excelPath = 'C:\Users\kvait\Documents\MATLAB\DR_ML_Project\data\Annotations of the classifications.xlsx\';
resultsPath = 'results_real/';

% Create results directory
if ~exist(resultsPath, 'dir')
    mkdir(resultsPath);
end

% Verify image path exists
if ~exist(dataPath, 'dir')
    error(['Image directory not found: ' dataPath '\n' ...
           'Please update dataPath on line 19 with correct path to your images!']);
end

fprintf('✓ Image directory found: %s\n', dataPath);

%% TASK 1 & 2: Load Data and Create Balanced Subset
fprintf('\n[TASK 1-2] Loading data and creating balanced subset...\n');

annotationData = readtable(excelPath);
fprintf('  Loaded %d annotations\n', height(annotationData));

% Create binary labels
binaryLabels = zeros(height(annotationData), 1);
binaryLabels(~strcmp(annotationData.Status, 'No DR signs')) = 1;

annotationData.BinaryLabel = binaryLabels;
annotationData.BinaryClass = cell(height(annotationData), 1);
annotationData.BinaryClass(binaryLabels == 0) = {'No_DR'};
annotationData.BinaryClass(binaryLabels == 1) = {'DR'};

fprintf('  No_DR: %d images\n', sum(binaryLabels == 0));
fprintf('  DR: %d images\n', sum(binaryLabels == 1));

% Balanced subset
minSamplesPerClass = 100;
idx_noDR = find(binaryLabels == 0);
idx_DR = find(binaryLabels == 1);

selected_noDR = idx_noDR(randperm(length(idx_noDR), min(length(idx_noDR), 150)));
selected_DR = idx_DR(randperm(length(idx_DR), min(length(idx_DR), 150)));
selectedIdx = [selected_noDR; selected_DR];

balancedData = annotationData(selectedIdx, :);
fprintf('  Selected: %d images (%d No_DR + %d DR)\n', ...
    height(balancedData), sum(balancedData.BinaryLabel==0), sum(balancedData.BinaryLabel==1));

writetable(balancedData, [resultsPath 'balanced_dataset.csv']);

%% TASK 3: Extract Features from REAL Images
fprintf('\n[TASK 3] Extracting features from REAL images...\n');
fprintf('  ⚠ This will take 5-15 minutes depending on image size\n\n');

nSamples = height(balancedData);
featureNames = {
    'Mean_Intensity', 'Std_Intensity', 'Skewness_Intensity', 'Kurtosis_Intensity', ...
    'Entropy', 'Energy', ...
    'GLCM_Contrast', 'GLCM_Correlation', 'GLCM_Energy', 'GLCM_Homogeneity', ...
    'GLCM_Entropy', ...
    'Lesion_Area', 'Lesion_Eccentricity', 'Lesion_Perimeter', ...
    'Red_Channel_Mean', 'Green_Channel_Mean', 'Blue_Channel_Mean', ...
    'Red_Green_Ratio', 'Blood_Vessel_Density', 'Optic_Disc_Intensity'
};
nFeatures = length(featureNames);
featureMatrix = zeros(nSamples, nFeatures);

% Extract features
tic;
for i = 1:nSamples
    imgNumber = balancedData.Image(i);
    imgPath = [dataPath num2str(imgNumber) '.jpg'];
    
    if ~exist(imgPath, 'file')
        warning('Image not found: %s', imgPath);
        continue;
    end
    
    try
        featureMatrix(i,:) = extract_real_features(imgPath);
    catch ME
        warning('Error with image %d: %s', imgNumber, ME.message);
    end
    
    if mod(i, 20) == 0
        elapsed = toc;
        remaining = elapsed * (nSamples - i) / i;
        fprintf('    %d/%d (%.1f%%) - Elapsed: %.1fs, Remaining: ~%.1fs\n', ...
            i, nSamples, 100*i/nSamples, elapsed, remaining);
    end
end
fprintf('  ✓ Feature extraction complete! (%.1f seconds)\n', toc);

% Create feature table
featureTable = array2table(featureMatrix, 'VariableNames', featureNames);
featureTable.BinaryLabel = balancedData.BinaryLabel;
featureTable.BinaryClass = balancedData.BinaryClass;

writetable(featureTable, [resultsPath 'extracted_features_REAL.csv']);
fprintf('  Saved: extracted_features_REAL.csv\n');

%% TASK 4: Statistical Analysis
fprintf('\n[TASK 4] Statistical analysis...\n');

statsTable = table();
statsTable.Feature = featureNames';
statsTable.Mean_NoDR = mean(featureMatrix(balancedData.BinaryLabel==0, :))';
statsTable.Std_NoDR = std(featureMatrix(balancedData.BinaryLabel==0, :))';
statsTable.Mean_DR = mean(featureMatrix(balancedData.BinaryLabel==1, :))';
statsTable.Std_DR = std(featureMatrix(balancedData.BinaryLabel==1, :))';

pValues = zeros(nFeatures, 1);
tStats = zeros(nFeatures, 1);
for i = 1:nFeatures
    [~, p, ~, stats] = ttest2(...
        featureMatrix(balancedData.BinaryLabel==0, i), ...
        featureMatrix(balancedData.BinaryLabel==1, i));
    pValues(i) = p;
    tStats(i) = stats.tstat;
end

statsTable.T_Statistic = tStats;
statsTable.P_Value = pValues;
statsTable.Significant = pValues < 0.05;

writetable(statsTable, [resultsPath 'statistical_analysis.csv']);
fprintf('  Significant features: %d/%d\n', sum(statsTable.Significant), nFeatures);

%% TASK 5: Visualizations
fprintf('\n[TASK 5] Creating visualizations...\n');
set(0, 'DefaultFigureVisible', 'off');  % Prevent display issues

visualize_feature_distributions(featureMatrix, balancedData.BinaryLabel, ...
    featureNames, resultsPath);
visualize_correlation_matrix(featureMatrix, featureNames, resultsPath);
visualize_pca_2d(featureMatrix, balancedData.BinaryLabel, resultsPath);
visualize_3d_features(featureMatrix, balancedData.BinaryLabel, ...
    featureNames, resultsPath);
visualize_boxplots(featureMatrix, balancedData.BinaryLabel, ...
    featureNames, statsTable.P_Value, resultsPath);

fprintf('  ✓ Visualizations complete\n');

%% TASK 6: Machine Learning
fprintf('\n[TASK 6] Training ML models...\n');

% Normalize and split
[featureNorm, ~, ~] = zscore(featureMatrix);
cv = cvpartition(balancedData.BinaryLabel, 'HoldOut', 0.3);
idxTrain = training(cv);
idxTest = test(cv);

X_train = featureNorm(idxTrain, :);
y_train = balancedData.BinaryLabel(idxTrain);
X_test = featureNorm(idxTest, :);
y_test = balancedData.BinaryLabel(idxTest);

fprintf('  Train: %d | Test: %d\n', sum(idxTrain), sum(idxTest));

% Train models
modelNames = {};
modelResults = struct();

fprintf('  [1/5] Logistic Regression...\n');
[weights_LR, bias_LR, ~] = custom_logistic_regression(X_train, y_train, 0.01, 1000);
y_pred_LR = predict_logistic(X_test, weights_LR, bias_LR);
metrics_LR = calculate_metrics(y_test, y_pred_LR);
modelResults.LogisticRegression = metrics_LR;
modelNames{end+1} = 'Logistic Regression';
fprintf('    Accuracy: %.2f%%\n', metrics_LR.accuracy*100);

fprintf('  [2/5] k-NN...\n');
y_pred_KNN = custom_knn(X_train, y_train, X_test, 5);
metrics_KNN = calculate_metrics(y_test, y_pred_KNN);
modelResults.KNN = metrics_KNN;
modelNames{end+1} = 'k-NN (k=5)';
fprintf('    Accuracy: %.2f%%\n', metrics_KNN.accuracy*100);

fprintf('  [3/5] Naive Bayes...\n');
[mu_NB, sigma_NB, prior_NB] = train_naive_bayes(X_train, y_train);
y_pred_NB = predict_naive_bayes(X_test, mu_NB, sigma_NB, prior_NB);
metrics_NB = calculate_metrics(y_test, y_pred_NB);
modelResults.NaiveBayes = metrics_NB;
modelNames{end+1} = 'Naive Bayes';
fprintf('    Accuracy: %.2f%%\n', metrics_NB.accuracy*100);

fprintf('  [4/5] Decision Tree...\n');
tree = train_decision_tree(X_train, y_train, 10);
y_pred_Tree = predict_decision_tree(X_test, tree);
metrics_Tree = calculate_metrics(y_test, y_pred_Tree);
modelResults.DecisionTree = metrics_Tree;
modelNames{end+1} = 'Decision Tree';
fprintf('    Accuracy: %.2f%%\n', metrics_Tree.accuracy*100);

fprintf('  [5/5] SVM...\n');
[w_SVM, b_SVM] = train_linear_svm(X_train, y_train, 1.0, 100);
y_pred_SVM = predict_svm(X_test, w_SVM, b_SVM);
metrics_SVM = calculate_metrics(y_test, y_pred_SVM);
modelResults.SVM = metrics_SVM;
modelNames{end+1} = 'Linear SVM';
fprintf('    Accuracy: %.2f%%\n', metrics_SVM.accuracy*100);

% Compare
comparison_table = create_model_comparison(modelResults, modelNames);
writetable(comparison_table, [resultsPath 'model_comparison.csv']);
disp(comparison_table);

% Visualize
visualize_confusion_matrices(y_test, y_pred_LR, y_pred_KNN, y_pred_NB, ...
    y_pred_Tree, y_pred_SVM, modelNames, resultsPath);
visualize_roc_curves(X_test, y_test, weights_LR, bias_LR, X_train, y_train, ...
    5, mu_NB, sigma_NB, prior_NB, tree, w_SVM, b_SVM, modelNames, resultsPath);
visualize_metrics_comparison(comparison_table, resultsPath);

%% TASK 7: Report
fprintf('\n[TASK 7] Generating report...\n');
generate_final_report(balancedData, featureNames, statsTable, ...
    comparison_table, resultsPath);

fprintf('\n========================================\n');
fprintf('PIPELINE COMPLETED - REAL IMAGES\n');
fprintf('========================================\n');
fprintf('Results saved to: %s\n', resultsPath);
fprintf('These are REAL accuracy metrics!\n\n');