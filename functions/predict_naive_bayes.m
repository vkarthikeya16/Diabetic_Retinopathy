function predictions = predict_naive_bayes(X, mu, sigma, prior)
%% PREDICT_NAIVE_BAYES - Make predictions using trained Naive Bayes model
%
% Mathematical Formula:
% --------------------
% For each sample x:
% 1. Compute log likelihood for each class k:
%    log P(x|C_k) = Σ log(P(x_j|C_k))
%    where P(x_j|C_k) ~ N(μ_jk, σ_jk²)
%
% 2. Add log prior:
%    log P(C_k|x) ∝ log P(x|C_k) + log P(C_k)
%
% 3. Predict class with maximum posterior:
%    ŷ = argmax_k [log P(C_k|x)]
%
% Inputs:
%   X     - Feature matrix (n_samples x n_features)
%   mu    - Mean matrix from training (2 x n_features)
%   sigma - Std matrix from training (2 x n_features)
%   prior - Prior probabilities from training (2 x 1)
%
% Outputs:
%   predictions - Predicted class labels (n_samples x 1)
%
% Author: MATLAB ML Engineer

    n_samples = size(X, 1);
    n_classes = size(mu, 1);
    log_posteriors = zeros(n_samples, n_classes);
    
    % Compute log posterior for each class
    for k = 1:n_classes
        % Log likelihood: sum of log probabilities for each feature
        % Using Gaussian PDF formula:
        % log P(x_j|C_k) = -0.5*log(2π) - log(σ_jk) - (x_j-μ_jk)²/(2σ_jk²)
        
        diff = X - mu(k, :);
        log_likelihood = -0.5 * sum(log(2*pi) + 2*log(sigma(k,:)) + ...
                                    (diff.^2) ./ (sigma(k,:).^2), 2);
        
        % Add log prior
        log_posteriors(:, k) = log_likelihood + log(prior(k));
    end
    
    % Predict class with maximum log posterior
    [~, predictions] = max(log_posteriors, [], 2);
    predictions = predictions - 1;  % Convert to {0, 1} labels
end
