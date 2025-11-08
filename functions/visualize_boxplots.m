function visualize_boxplots(featureMatrix, labels, featureNames, pValues, resultsPath)
%% VISUALIZE_BOXPLOTS - Create box plots for most significant features
%
% Box Plot Components:
% - Box: Interquartile range (IQR = Q3 - Q1)
% - Line in box: Median (Q2)
% - Whiskers: Extend to 1.5*IQR or min/max data point
% - Outliers: Points beyond whiskers
%
% Author: MATLAB ML Engineer

    % Select top 6 most significant features
    [~, sortedIdx] = sort(pValues);
    topIdx = sortedIdx(1:min(6, length(pValues)));
    
    % Create figure
    figure('Position', [100, 100, 1200, 800]);
    
    for i = 1:length(topIdx)
        subplot(2, 3, i);
        
        featureIdx = topIdx(i);
        data_noDR = featureMatrix(labels == 0, featureIdx);
        data_DR = featureMatrix(labels == 1, featureIdx);
        
        % Combine data for box plot
        data = [data_noDR; data_DR];
        groups = [zeros(size(data_noDR)); ones(size(data_DR))];
        
        % Create box plot
        boxplot(data, groups, 'Labels', {'No DR', 'DR'}, ...
               'Colors', [0.2 0.6 1.0; 1.0 0.4 0.2], 'Symbol', 'o');
        
        % Formatting
        ylabel('Feature Value', 'FontSize', 11);
        title(sprintf('%s (p=%.4f)', featureNames{featureIdx}, pValues(featureIdx)), ...
             'FontSize', 11, 'FontWeight', 'bold');
        grid on;
        box on;
    end
    
    sgtitle('Box Plots of Most Significant Features', ...
           'FontSize', 16, 'FontWeight', 'bold');
    
    % Save figure
    saveas(gcf, [resultsPath 'boxplots_significant_features.png']);
    fprintf('    Saved: boxplots_significant_features.png\n');
    close(gcf);
end
