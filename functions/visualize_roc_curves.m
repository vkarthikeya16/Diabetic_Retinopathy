function visualize_roc_curves(X_test, y_test, weights_LR, bias_LR, X_train, y_train, ...
                              k, mu_NB, sigma_NB, prior_NB, tree, w_SVM, b_SVM, ...
                              modelNames, resultsPath)
%% VISUALIZE_ROC_CURVES - Create ROC curves for all models
%
% ROC (Receiver Operating Characteristic):
% - X-axis: False Positive Rate (FPR) = FP / (FP + TN)
% - Y-axis: True Positive Rate (TPR) = TP / (TP + FN) [= Sensitivity]
%
% AUC (Area Under Curve): Overall model performance metric
% AUC = 1.0: Perfect classifier
% AUC = 0.5: Random classifier
%
% Author: MATLAB ML Engineer

    figure('Position', [100, 100, 800, 700]);
    hold on;
    
    colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; ...
              0.4940 0.1840 0.5560; 0.4660 0.6740 0.1880];
    
    % Logistic Regression ROC
    scores_LR = 1 ./ (1 + exp(-(X_test * weights_LR + bias_LR)));
    [fpr, tpr, ~, auc] = compute_roc(y_test, scores_LR);
    plot(fpr, tpr, 'LineWidth', 2.5, 'Color', colors(1,:), ...
        'DisplayName', sprintf('%s (AUC=%.3f)', modelNames{1}, auc));
    
    % k-NN ROC (using distance-based scores)
    scores_KNN = compute_knn_scores(X_train, y_train, X_test, k);
    [fpr, tpr, ~, auc] = compute_roc(y_test, scores_KNN);
    plot(fpr, tpr, 'LineWidth', 2.5, 'Color', colors(2,:), ...
        'DisplayName', sprintf('%s (AUC=%.3f)', modelNames{2}, auc));
    
    % Naive Bayes ROC
    scores_NB = compute_nb_scores(X_test, mu_NB, sigma_NB, prior_NB);
    [fpr, tpr, ~, auc] = compute_roc(y_test, scores_NB);
    plot(fpr, tpr, 'LineWidth', 2.5, 'Color', colors(3,:), ...
        'DisplayName', sprintf('%s (AUC=%.3f)', modelNames{3}, auc));
    
    % Decision Tree ROC
    scores_Tree = compute_tree_scores(X_test, tree);
    [fpr, tpr, ~, auc] = compute_roc(y_test, scores_Tree);
    plot(fpr, tpr, 'LineWidth', 2.5, 'Color', colors(4,:), ...
        'DisplayName', sprintf('%s (AUC=%.3f)', modelNames{4}, auc));
    
    % SVM ROC
    scores_SVM = X_test * w_SVM + b_SVM;
    [fpr, tpr, ~, auc] = compute_roc(y_test, scores_SVM);
    plot(fpr, tpr, 'LineWidth', 2.5, 'Color', colors(5,:), ...
        'DisplayName', sprintf('%s (AUC=%.3f)', modelNames{5}, auc));
    
    % Plot diagonal (random classifier)
    plot([0 1], [0 1], 'k--', 'LineWidth', 1.5, 'DisplayName', 'Random (AUC=0.500)');
    
    hold off;
    
    % Formatting
    xlabel('False Positive Rate', 'FontSize', 13, 'FontWeight', 'bold');
    ylabel('True Positive Rate', 'FontSize', 13, 'FontWeight', 'bold');
    title('ROC Curves Comparison', 'FontSize', 16, 'FontWeight', 'bold');
    legend('Location', 'southeast', 'FontSize', 11);
    grid on;
    box on;
    axis square;
    xlim([0 1]);
    ylim([0 1]);
    
    % Save figure
    saveas(gcf, [resultsPath 'roc_curves.png']);
    fprintf('    Saved: roc_curves.png\n');
    close(gcf);
end

function [fpr, tpr, thresholds, auc] = compute_roc(y_true, scores)
%% COMPUTE_ROC - Calculate ROC curve and AUC
    
    % Sort by scores
    [scores_sorted, idx] = sort(scores, 'descend');
    y_sorted = y_true(idx);
    
    % Initialize
    n_samples = length(y_true);
    n_pos = sum(y_true == 1);
    n_neg = sum(y_true == 0);
    
    tpr = zeros(n_samples + 1, 1);
    fpr = zeros(n_samples + 1, 1);
    thresholds = [inf; scores_sorted];
    
    % Compute TPR and FPR at each threshold
    tp = 0;
    fp = 0;
    for i = 1:n_samples
        if y_sorted(i) == 1
            tp = tp + 1;
        else
            fp = fp + 1;
        end
        tpr(i+1) = tp / n_pos;
        fpr(i+1) = fp / n_neg;
    end
    
    % Compute AUC using trapezoidal rule
    auc = trapz(fpr, tpr);
end

function scores = compute_knn_scores(X_train, y_train, X_test, k)
%% COMPUTE_KNN_SCORES - Compute probability-like scores for k-NN
    n_test = size(X_test, 1);
    scores = zeros(n_test, 1);
    
    for i = 1:n_test
        distances = sqrt(sum((X_train - X_test(i,:)).^2, 2));
        [~, sorted_idx] = sort(distances);
        k_nearest_labels = y_train(sorted_idx(1:k));
        scores(i) = sum(k_nearest_labels) / k;  % Proportion of DR in k neighbors
    end
end

function scores = compute_nb_scores(X_test, mu, sigma, prior)
%% COMPUTE_NB_SCORES - Compute probability scores for Naive Bayes
    n_samples = size(X_test, 1);
    log_posteriors = zeros(n_samples, 2);
    
    for k = 1:2
        diff = X_test - mu(k, :);
        log_likelihood = -0.5 * sum(log(2*pi) + 2*log(sigma(k,:)) + ...
                                    (diff.^2) ./ (sigma(k,:).^2), 2);
        log_posteriors(:, k) = log_likelihood + log(prior(k));
    end
    
    % Convert to probabilities
    posteriors = exp(log_posteriors - max(log_posteriors, [], 2));
    posteriors = posteriors ./ sum(posteriors, 2);
    scores = posteriors(:, 2);  % Probability of DR class
end

function scores = compute_tree_scores(X_test, tree)
%% COMPUTE_TREE_SCORES - Compute leaf probabilities for decision tree
    n_samples = size(X_test, 1);
    scores = zeros(n_samples, 1);
    
    for i = 1:n_samples
        leaf = traverse_to_leaf(X_test(i, :), tree);
        % Use class distribution at leaf as probability
        scores(i) = leaf.class_counts(2) / sum(leaf.class_counts);
    end
end

function node = traverse_to_leaf(x, node)
%% TRAVERSE_TO_LEAF - Traverse tree to leaf node
    if node.is_leaf
        return;
    end
    
    if x(node.feature_idx) <= node.threshold
        node = traverse_to_leaf(x, node.left);
    else
        node = traverse_to_leaf(x, node.right);
    end
end
