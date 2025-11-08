function predictions = predict_logistic(X, weights, bias)
%% PREDICT_LOGISTIC - Make predictions using trained logistic regression model
%
% Mathematical Formula:
% --------------------
% For each sample x_i:
% 1. Compute: z_i = w'x_i + b
% 2. Apply sigmoid: p_i = 1 / (1 + e^(-z_i))
% 3. Threshold: ŷ_i = 1 if p_i >= 0.5, else 0
%
% Inputs:
%   X       - Feature matrix (n_samples x n_features)
%   weights - Trained weight vector (n_features x 1)
%   bias    - Trained bias term (scalar)
%
% Outputs:
%   predictions - Binary predictions {0, 1} (n_samples x 1)
%
% Author: MATLAB ML Engineer

    % Compute linear combination
    z = X * weights + bias;
    
    % Apply sigmoid activation
    probabilities = 1 ./ (1 + exp(-z));
    
    % Threshold at 0.5
    predictions = double(probabilities >= 0.5);
end
