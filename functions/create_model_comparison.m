function comparison_table = create_model_comparison(modelResults, modelNames)
%% CREATE_MODEL_COMPARISON - Create comprehensive model comparison table
%
% Inputs:
%   modelResults - Structure array containing metrics for each model
%   modelNames   - Cell array of model names
%
% Outputs:
%   comparison_table - Table comparing all models
%
% Author: MATLAB ML Engineer

    n_models = length(modelNames);
    
    % Initialize arrays
    accuracy = zeros(n_models, 1);
    precision = zeros(n_models, 1);
    recall = zeros(n_models, 1);
    specificity = zeros(n_models, 1);
    f1_score = zeros(n_models, 1);
    
    % Extract metrics from each model
    fields = fieldnames(modelResults);
    for i = 1:n_models
        metrics = modelResults.(fields{i});
        accuracy(i) = metrics.accuracy;
        precision(i) = metrics.precision;
        recall(i) = metrics.recall;
        specificity(i) = metrics.specificity;
        f1_score(i) = metrics.f1_score;
    end
    
    % Create table
    comparison_table = table(modelNames', accuracy, precision, recall, ...
                            specificity, f1_score, ...
                            'VariableNames', {'Model', 'Accuracy', 'Precision', ...
                            'Recall_Sensitivity', 'Specificity', 'F1_Score'});
    
    % Sort by accuracy (descending)
    comparison_table = sortrows(comparison_table, 'Accuracy', 'descend');
end
