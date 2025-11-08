function metrics = calculate_metrics(y_true, y_pred)
%% CALCULATE_METRICS - Calculate comprehensive classification metrics
%
% Mathematical Formulations:
% --------------------------
% Confusion Matrix:
%                  Predicted
%                 0        1
% Actual  0    TN       FP
%         1    FN       TP
%
% Accuracy = (TP + TN) / (TP + TN + FP + FN)
% Precision = TP / (TP + FP)
% Recall (Sensitivity) = TP / (TP + FN)
% Specificity = TN / (TN + FP)
% F1-Score = 2 * (Precision * Recall) / (Precision + Recall)
%
% Inputs:
%   y_true - True labels (n_samples x 1)
%   y_pred - Predicted labels (n_samples x 1)
%
% Outputs:
%   metrics - Structure containing all evaluation metrics
%
% Author: MATLAB ML Engineer

    % Ensure column vectors
    y_true = y_true(:);
    y_pred = y_pred(:);
    
    % Confusion matrix components
    TP = sum((y_true == 1) & (y_pred == 1));  % True Positives
    TN = sum((y_true == 0) & (y_pred == 0));  % True Negatives
    FP = sum((y_true == 0) & (y_pred == 1));  % False Positives
    FN = sum((y_true == 1) & (y_pred == 0));  % False Negatives
    
    % Store confusion matrix
    metrics.confusion_matrix = [TN, FP; FN, TP];
    
    % Calculate metrics
    metrics.accuracy = (TP + TN) / (TP + TN + FP + FN);
    
    % Handle division by zero
    if (TP + FP) > 0
        metrics.precision = TP / (TP + FP);
    else
        metrics.precision = 0;
    end
    
    if (TP + FN) > 0
        metrics.recall = TP / (TP + FN);
        metrics.sensitivity = metrics.recall;  % Same as recall
    else
        metrics.recall = 0;
        metrics.sensitivity = 0;
    end
    
    if (TN + FP) > 0
        metrics.specificity = TN / (TN + FP);
    else
        metrics.specificity = 0;
    end
    
    % F1 Score
    if (metrics.precision + metrics.recall) > 0
        metrics.f1_score = 2 * (metrics.precision * metrics.recall) / ...
                          (metrics.precision + metrics.recall);
    else
        metrics.f1_score = 0;
    end
    
    % Store raw counts
    metrics.TP = TP;
    metrics.TN = TN;
    metrics.FP = FP;
    metrics.FN = FN;
end
