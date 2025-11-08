function [mu, sigma, prior] = train_naive_bayes(X, y)
%% TRAIN_NAIVE_BAYES - Train Gaussian Naive Bayes Classifier
%
% Mathematical Formulation:
% -------------------------
% Bayes' Theorem:
% P(C_k|x) = [P(x|C_k) * P(C_k)] / P(x)
%
% Naive Bayes Assumption (feature independence):
% P(x|C_k) = Π P(x_j|C_k)
%
% Gaussian Distribution:
% P(x_j|C_k) = (1/√(2πσ²)) * exp(-(x_j - μ)² / (2σ²))
%
% where:
%   μ_jk = mean of feature j in class k
%   σ_jk = standard deviation of feature j in class k
%   P(C_k) = prior probability of class k
%
% Inputs:
%   X - Feature matrix (n_samples x n_features)
%   y - Target labels (n_samples x 1), binary {0, 1}
%
% Outputs:
%   mu    - Mean matrix (2 x n_features): [mean_class0; mean_class1]
%   sigma - Std matrix (2 x n_features): [std_class0; std_class1]
%   prior - Prior probabilities [P(C=0), P(C=1)]
%
% Author: MATLAB ML Engineer

    classes = unique(y);
    n_classes = length(classes);
    n_features = size(X, 2);
    
    % Initialize parameters
    mu = zeros(n_classes, n_features);
    sigma = zeros(n_classes, n_features);
    prior = zeros(n_classes, 1);
    
    % Compute statistics for each class
    for i = 1:n_classes
        class_label = classes(i);
        X_class = X(y == class_label, :);
        
        % Compute mean and standard deviation
        mu(i, :) = mean(X_class);
        sigma(i, :) = std(X_class);
        
        % Compute prior probability
        prior(i) = sum(y == class_label) / length(y);
    end
    
    % Add small constant to avoid division by zero
    sigma = sigma + 1e-6;
end
