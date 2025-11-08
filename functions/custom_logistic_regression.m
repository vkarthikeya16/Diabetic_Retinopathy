function [weights, bias, cost_history] = custom_logistic_regression(X, y, learning_rate, max_iter)
%% CUSTOM_LOGISTIC_REGRESSION - Binary Logistic Regression with Gradient Descent
% 
% Mathematical Formulation:
% -------------------------
% Hypothesis: h(x) = σ(w'x + b)
% where σ(z) = 1 / (1 + exp(-z)) is the sigmoid function
%
% Cost Function (Binary Cross-Entropy):
% J(w,b) = -(1/m) Σ[y*log(h(x)) + (1-y)*log(1-h(x))]
%
% Gradient Descent Update Rules:
% w := w - α * (1/m) * X' * (h(X) - y)
% b := b - α * (1/m) * Σ(h(X) - y)
%
% Inputs:
%   X            - Feature matrix (n_samples x n_features)
%   y            - Target labels (n_samples x 1), binary {0, 1}
%   learning_rate - Learning rate α for gradient descent
%   max_iter     - Maximum number of iterations
%
% Outputs:
%   weights      - Learned weight vector (n_features x 1)
%   bias         - Learned bias term (scalar)
%   cost_history - Cost function value at each iteration
%
% Author: MATLAB ML Engineer
% Reference: Pattern Recognition and Machine Learning (Bishop, 2006)

    % Get dimensions
    [n_samples, n_features] = size(X);
    
    % Initialize parameters
    weights = zeros(n_features, 1);
    bias = 0;
    cost_history = zeros(max_iter, 1);
    
    % Ensure y is column vector
    y = y(:);
    
    % Gradient Descent
    for iter = 1:max_iter
        % Forward pass: Compute predictions
        z = X * weights + bias;
        predictions = sigmoid(z);
        
        % Compute cost (binary cross-entropy)
        epsilon = 1e-10; % For numerical stability
        cost = -(1/n_samples) * sum(y .* log(predictions + epsilon) + ...
                                     (1-y) .* log(1 - predictions + epsilon));
        cost_history(iter) = cost;
        
        % Compute gradients
        error = predictions - y;
        dw = (1/n_samples) * (X' * error);
        db = (1/n_samples) * sum(error);
        
        % Update parameters
        weights = weights - learning_rate * dw;
        bias = bias - learning_rate * db;
        
        % Display progress every 200 iterations
        if mod(iter, 200) == 0
            fprintf('      Iteration %d/%d - Cost: %.4f\n', iter, max_iter, cost);
        end
    end
end

function g = sigmoid(z)
%% SIGMOID - Sigmoid activation function
% σ(z) = 1 / (1 + e^(-z))
% Maps any real value to range (0, 1)
    g = 1 ./ (1 + exp(-z));
end
