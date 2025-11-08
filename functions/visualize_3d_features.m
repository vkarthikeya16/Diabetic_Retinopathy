function visualize_3d_features(featureMatrix, labels, featureNames, resultsPath)
%% VISUALIZE_3D_FEATURES - Create 3D scatter plot of top 3 features
%
% Visualizes the three most discriminative features in 3D space
%
% Author: MATLAB ML Engineer

    % Select top 3 features with highest class separation
    meanDiff = abs(mean(featureMatrix(labels==0, :)) - ...
                   mean(featureMatrix(labels==1, :)));
    [~, topIdx] = sort(meanDiff, 'descend');
    
    % Extract top 3 features
    feat1 = featureMatrix(:, topIdx(1));
    feat2 = featureMatrix(:, topIdx(2));
    feat3 = featureMatrix(:, topIdx(3));
    
    % Create figure
    figure('Position', [100, 100, 900, 700]);
    
    % 3D scatter plot
    hold on;
    scatter3(feat1(labels == 0), feat2(labels == 0), feat3(labels == 0), ...
            80, [0.2 0.6 1.0], 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
    scatter3(feat1(labels == 1), feat2(labels == 1), feat3(labels == 1), ...
            80, [1.0 0.4 0.2], 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
    hold off;
    
    % Formatting
    xlabel(strrep(featureNames{topIdx(1)}, '_', ' '), ...
          'FontSize', 12, 'FontWeight', 'bold');
    ylabel(strrep(featureNames{topIdx(2)}, '_', ' '), ...
          'FontSize', 12, 'FontWeight', 'bold');
    zlabel(strrep(featureNames{topIdx(3)}, '_', ' '), ...
          'FontSize', 12, 'FontWeight', 'bold');
    title('3D Feature Space Visualization', 'FontSize', 16, 'FontWeight', 'bold');
    legend({'No DR', 'DR'}, 'Location', 'best', 'FontSize', 12);
    grid on;
    box on;
    view(45, 30);
    
    % Save figure
    saveas(gcf, [resultsPath '3d_feature_space.png']);
    fprintf('    Saved: 3d_feature_space.png\n');
    close(gcf);
end
