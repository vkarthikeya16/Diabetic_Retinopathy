function predictions = predict_decision_tree(X, tree)
%% PREDICT_DECISION_TREE - Make predictions using trained decision tree
%
% Traversal Algorithm:
% -------------------
% For each sample x:
% 1. Start at root node
% 2. While not at leaf:
%    - If x[feature] <= threshold: go to left child
%    - Else: go to right child
% 3. Return prediction at leaf node
%
% Inputs:
%   X    - Feature matrix (n_samples x n_features)
%   tree - Trained decision tree structure
%
% Outputs:
%   predictions - Predicted labels (n_samples x 1)
%
% Author: MATLAB ML Engineer

    n_samples = size(X, 1);
    predictions = zeros(n_samples, 1);
    
    % Predict for each sample
    for i = 1:n_samples
        predictions(i) = traverse_tree(X(i, :), tree);
    end
end

function prediction = traverse_tree(x, node)
%% TRAVERSE_TREE - Traverse tree to make prediction for single sample
    
    % If leaf node, return prediction
    if node.is_leaf
        prediction = node.prediction;
        return;
    end
    
    % Otherwise, traverse to appropriate child
    if x(node.feature_idx) <= node.threshold
        prediction = traverse_tree(x, node.left);
    else
        prediction = traverse_tree(x, node.right);
    end
end
