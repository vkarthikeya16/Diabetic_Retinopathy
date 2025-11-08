function visualize_correlation_matrix(featureMatrix, featureNames, resultsPath)
%% VISUALIZE_CORRELATION_MATRIX - Create feature correlation heatmap
%
% Pearson Correlation Coefficient:
% r = Σ[(x_i - x̄)(y_i - ȳ)] / √[Σ(x_i - x̄)² * Σ(y_i - ȳ)²]
%
% Range: [-1, 1]
% r = 1: perfect positive correlation
% r = -1: perfect negative correlation
% r = 0: no linear correlation
%
% Author: MATLAB ML Engineer

    % Compute correlation matrix
    corrMatrix = corr(featureMatrix);
    
    % Create figure
    figure('Position', [100, 100, 1000, 900]);
    
    % Create heatmap
    imagesc(corrMatrix);
    colormap(jet);
    colorbar;
    caxis([-1, 1]);
    
    % Set axis labels
    set(gca, 'XTick', 1:length(featureNames), 'XTickLabel', featureNames, ...
        'XTickLabelRotation', 45, 'FontSize', 9);
    set(gca, 'YTick', 1:length(featureNames), 'YTickLabel', featureNames, ...
        'FontSize', 9);
    
    % Add title
    title('Feature Correlation Matrix', 'FontSize', 16, 'FontWeight', 'bold');
    
    % Make it square
    axis square;
    
    % Save figure
    saveas(gcf, [resultsPath 'correlation_matrix.png']);
    fprintf('    Saved: correlation_matrix.png\n');
    close(gcf);
end
