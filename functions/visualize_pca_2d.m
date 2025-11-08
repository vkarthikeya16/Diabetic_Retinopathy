function visualize_pca_2d(featureMatrix, labels, resultsPath)
%% VISUALIZE_PCA_2D - Create 2D PCA projection visualization
%
% Principal Component Analysis (PCA):
% 1. Center data: X_centered = X - mean(X)
% 2. Compute covariance matrix: Σ = (1/n)X_centered'X_centered
% 3. Eigenvalue decomposition: Σv = λv
% 4. Project data: X_pca = X_centered * V
%    where V contains eigenvectors (principal components)
%
% Author: MATLAB ML Engineer

    % Standardize features
    X_std = (featureMatrix - mean(featureMatrix)) ./ std(featureMatrix);
    
    % Perform PCA
    [coeff, score, latent] = pca(X_std);
    
    % Get first two principal components
    PC1 = score(:, 1);
    PC2 = score(:, 2);
    
    % Calculate explained variance
    explainedVar = 100 * latent / sum(latent);
    
    % Create figure
    figure('Position', [100, 100, 800, 600]);
    
    % Plot points
    hold on;
    scatter(PC1(labels == 0), PC2(labels == 0), 80, [0.2 0.6 1.0], 'filled', ...
           'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
    scatter(PC1(labels == 1), PC2(labels == 1), 80, [1.0 0.4 0.2], 'filled', ...
           'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
    hold off;
    
    % Formatting
    xlabel(sprintf('PC1 (%.1f%% variance)', explainedVar(1)), ...
          'FontSize', 13, 'FontWeight', 'bold');
    ylabel(sprintf('PC2 (%.1f%% variance)', explainedVar(2)), ...
          'FontSize', 13, 'FontWeight', 'bold');
    title('2D PCA Projection of Feature Space', ...
         'FontSize', 16, 'FontWeight', 'bold');
    legend({'No DR', 'DR'}, 'Location', 'best', 'FontSize', 12);
    grid on;
    box on;
    
    % Save figure
    saveas(gcf, [resultsPath 'pca_2d_projection.png']);
    fprintf('    Saved: pca_2d_projection.png\n');
    close(gcf);
end
