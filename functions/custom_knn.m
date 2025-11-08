function predictions = custom_knn(X_train, y_train, X_test, k)
%% CUSTOM_KNN - k-Nearest Neighbors Classifier
%
% Mathematical Formulation:
% -------------------------
% For each test sample x_test:
% 1. Compute Euclidean distance to all training samples:
%    d(x_test, x_train_i) = sqrt(Σ(x_test_j - x_train_i_j)²)
%
% 2. Find k nearest neighbors (smallest distances)
%
% 3. Majority voting:
%    ŷ = mode({y_i : i ∈ k-nearest neighbors})
%
% Inputs:
%   X_train - Training feature matrix (n_train x n_features)
%   y_train - Training labels (n_train x 1)
%   X_test  - Test feature matrix (n_test x n_features)
%   k       - Number of nearest neighbors
%
% Outputs:
%   predictions - Predicted labels for test set (n_test x 1)
%
% Author: MATLAB ML Engineer
% Reference: Pattern Classification (Duda, Hart & Stork, 2000)

    n_test = size(X_test, 1);
    predictions = zeros(n_test, 1);
    
    % Predict for each test sample
    for i = 1:n_test
        % Compute Euclidean distances to all training samples
        distances = sqrt(sum((X_train - X_test(i,:)).^2, 2));
        
        % Find indices of k nearest neighbors
        [~, sorted_idx] = sort(distances);
        k_nearest_idx = sorted_idx(1:k);
        
        % Get labels of k nearest neighbors
        k_nearest_labels = y_train(k_nearest_idx);
        
        % Majority voting
        predictions(i) = mode(k_nearest_labels);
    end
end
