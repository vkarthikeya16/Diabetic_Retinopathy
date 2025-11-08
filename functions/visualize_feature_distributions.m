function visualize_feature_distributions(featureMatrix, labels, featureNames, resultsPath)
%% VISUALIZE_FEATURE_DISTRIBUTIONS - Create feature distribution comparisons
%
% Creates overlaid histograms comparing feature distributions between
% No_DR and DR classes for top discriminative features.
%
% Author: MATLAB ML Engineer

    % Select top 6 most different features for visualization
    nFeatures = min(6, size(featureMatrix, 2));
    
    % Calculate mean difference between classes for each feature
    meanDiff = abs(mean(featureMatrix(labels==0, :)) - ...
                   mean(featureMatrix(labels==1, :)));
    [~, topIdx] = sort(meanDiff, 'descend');
    topIdx = topIdx(1:nFeatures);
    
    % Create figure
    figure('Position', [100, 100, 1200, 800]);
    
    for i = 1:nFeatures
        subplot(2, 3, i);
        
        featureIdx = topIdx(i);
        data_noDR = featureMatrix(labels == 0, featureIdx);
        data_DR = featureMatrix(labels == 1, featureIdx);
        
        % Create overlaid histograms
        hold on;
        histogram(data_noDR, 20, 'FaceColor', [0.2 0.6 1.0], ...
                 'FaceAlpha', 0.6, 'EdgeColor', 'none');
        histogram(data_DR, 20, 'FaceColor', [1.0 0.4 0.2], ...
                 'FaceAlpha', 0.6, 'EdgeColor', 'none');
        hold off;
        
        % Formatting
        xlabel(strrep(featureNames{featureIdx}, '_', ' '), 'FontSize', 11);
        ylabel('Frequency', 'FontSize', 11);
        title(featureNames{featureIdx}, 'FontSize', 12, 'FontWeight', 'bold');
        legend({'No DR', 'DR'}, 'Location', 'best', 'FontSize', 10);
        grid on;
        box on;
    end
    
    sgtitle('Feature Distributions: DR vs No DR', ...
            'FontSize', 16, 'FontWeight', 'bold');
    
    % Save figure
    saveas(gcf, [resultsPath 'feature_distributions.png']);
    fprintf('    Saved: feature_distributions.png\n');
    close(gcf);
end
