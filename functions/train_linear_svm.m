function [w, b] = train_linear_svm(X, y, C, max_iter)
%% TRAIN_LINEAR_SVM - Train Linear Support Vector Machine
%
% Mathematical Formulation:
% -------------------------
% Primal Optimization Problem:
% minimize: (1/2)||w||² + C * Σ max(0, 1 - y_i(w'x_i + b))
%
% This is the hinge loss formulation:
% L_hinge(w,b) = max(0, 1 - y(w'x + b))
%
% Gradient Descent Update:
% If y_i(w'x_i + b) >= 1:
%   ∂L/∂w = w
%   ∂L/∂b = 0
% Else:
%   ∂L/∂w = w - C*y_i*x_i
%   ∂L/∂b = -C*y_i
%
% Inputs:
%   X        - Feature matrix (n_samples x n_features)
%   y        - Target labels (n_samples x 1), binary {0, 1}
%   C        - Regularization parameter (tradeoff between margin and error)
%   max_iter - Maximum number of iterations
%
% Outputs:
%   w - Weight vector (n_features x 1)
%   b - Bias term (scalar)
%
% Author: MATLAB ML Engineer
% Reference: Pattern Recognition and Machine Learning (Bishop, 2006)

    % Convert labels from {0,1} to {-1,+1} for SVM formulation
    y_svm = 2*y - 1;
    
    % Get dimensions
    [n_samples, n_features] = size(X);
    
    % Initialize parameters
    w = zeros(n_features, 1);
    b = 0;
    
    % Learning rate
    learning_rate = 0.001;
    
    % Gradient descent
    for iter = 1:max_iter
        % Compute margins for all samples
        margins = y_svm .* (X * w + b);
        
        % Initialize gradients
        dw = w;  % Regularization term
        db = 0;
        
        % Accumulate gradients for samples with margin < 1
        for i = 1:n_samples
            if margins(i) < 1
                dw = dw - C * y_svm(i) * X(i, :)';
                db = db - C * y_svm(i);
            end
        end
        
        % Average gradients
        dw = dw / n_samples;
        db = db / n_samples;
        
        % Update parameters
        w = w - learning_rate * dw;
        b = b - learning_rate * db;
        
        % Display progress
        if mod(iter, 20) == 0
            % Compute hinge loss
            hinge_loss = sum(max(0, 1 - margins)) / n_samples;
            total_loss = 0.5 * (w' * w) + C * hinge_loss;
            fprintf('      Iteration %d/%d - Loss: %.4f\n', iter, max_iter, total_loss);
        end
    end
end
