function tree = train_decision_tree(X, y, max_depth)
%% TRAIN_DECISION_TREE - Train Decision Tree Classifier
%
% Mathematical Formulation:
% -------------------------
% 1. Entropy (measure of impurity):
%    H(S) = -Σ p_i * log₂(p_i)
%    where p_i is the proportion of class i in set S
%
% 2. Information Gain:
%    IG(S, A) = H(S) - Σ (|S_v|/|S|) * H(S_v)
%    where S_v is the subset of S for which attribute A has value v
%
% 3. Splitting criterion:
%    Select feature and threshold that maximize information gain
%
% 4. Recursively split until:
%    - Maximum depth reached
%    - Node is pure (single class)
%    - Insufficient samples
%
% Inputs:
%   X         - Feature matrix (n_samples x n_features)
%   y         - Target labels (n_samples x 1)
%   max_depth - Maximum tree depth
%
% Outputs:
%   tree - Trained decision tree structure
%
% Author: MATLAB ML Engineer
% Reference: Machine Learning (Mitchell, 1997)

    tree = build_tree(X, y, 1, max_depth);
end

function node = build_tree(X, y, current_depth, max_depth)
%% BUILD_TREE - Recursive function to build decision tree
    
    % Create node
    node = struct();
    node.samples = length(y);
    node.class_counts = [sum(y==0), sum(y==1)];
    
    % Stopping criteria
    if current_depth >= max_depth || length(unique(y)) == 1 || length(y) < 10
        % Leaf node - assign majority class
        [~, majority_idx] = max(node.class_counts);
        node.prediction = majority_idx - 1;
        node.is_leaf = true;
        return;
    end
    
    % Find best split
    [best_feature, best_threshold, best_gain] = find_best_split(X, y);
    
    % If no good split found, create leaf
    if best_gain <= 0
        [~, majority_idx] = max(node.class_counts);
        node.prediction = majority_idx - 1;
        node.is_leaf = true;
        return;
    end
    
    % Create internal node
    node.is_leaf = false;
    node.feature_idx = best_feature;
    node.threshold = best_threshold;
    
    % Split data
    left_idx = X(:, best_feature) <= best_threshold;
    right_idx = ~left_idx;
    
    % Recursively build left and right subtrees
    node.left = build_tree(X(left_idx, :), y(left_idx), current_depth + 1, max_depth);
    node.right = build_tree(X(right_idx, :), y(right_idx), current_depth + 1, max_depth);
end

function [best_feature, best_threshold, best_gain] = find_best_split(X, y)
%% FIND_BEST_SPLIT - Find optimal feature and threshold for splitting
    
    [n_samples, n_features] = size(X);
    best_gain = 0;
    best_feature = 1;
    best_threshold = 0;
    
    % Current entropy
    parent_entropy = calculate_entropy(y);
    
    % Try each feature
    for feature_idx = 1:n_features
        % Get unique values for this feature
        values = unique(X(:, feature_idx));
        
        % Try each value as threshold
        for i = 1:length(values)-1
            threshold = (values(i) + values(i+1)) / 2;
            
            % Split data
            left_idx = X(:, feature_idx) <= threshold;
            right_idx = ~left_idx;
            
            if sum(left_idx) == 0 || sum(right_idx) == 0
                continue;
            end
            
            % Calculate information gain
            left_entropy = calculate_entropy(y(left_idx));
            right_entropy = calculate_entropy(y(right_idx));
            
            n_left = sum(left_idx);
            n_right = sum(right_idx);
            
            weighted_entropy = (n_left/n_samples) * left_entropy + ...
                             (n_right/n_samples) * right_entropy;
            
            gain = parent_entropy - weighted_entropy;
            
            % Update best split
            if gain > best_gain
                best_gain = gain;
                best_feature = feature_idx;
                best_threshold = threshold;
            end
        end
    end
end

function entropy = calculate_entropy(y)
%% CALCULATE_ENTROPY - Calculate Shannon entropy
% H(S) = -Σ p_i * log₂(p_i)
    
    if isempty(y)
        entropy = 0;
        return;
    end
    
    classes = unique(y);
    entropy = 0;
    
    for i = 1:length(classes)
        p = sum(y == classes(i)) / length(y);
        if p > 0
            entropy = entropy - p * log2(p);
        end
    end
end