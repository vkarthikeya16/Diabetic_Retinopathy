function visualize_metrics_comparison(comparison_table, resultsPath)
%% VISUALIZE_METRICS_COMPARISON - Create bar chart comparing model metrics
%
% Author: MATLAB ML Engineer

    % Extract data
    models = comparison_table.Model;
    accuracy = comparison_table.Accuracy * 100;
    precision = comparison_table.Precision * 100;
    recall = comparison_table.Recall_Sensitivity * 100;
    specificity = comparison_table.Specificity * 100;
    f1 = comparison_table.F1_Score * 100;
    
    % Create figure
    figure('Position', [100, 100, 1200, 600]);
    
    % Create grouped bar chart
    metrics_data = [accuracy, precision, recall, specificity, f1];
    bar_handle = bar(metrics_data);
    
    % Color bars
    colors = [0.2 0.6 1.0; 1.0 0.6 0.2; 0.4 0.8 0.4; 1.0 0.4 0.6; 0.8 0.4 1.0];
    for i = 1:5
        bar_handle(i).FaceColor = colors(i,:);
    end
    
    % Formatting
    set(gca, 'XTickLabel', models, 'FontSize', 11);
    ylabel('Performance (%)', 'FontSize', 13, 'FontWeight', 'bold');
    title('Model Performance Comparison', 'FontSize', 16, 'FontWeight', 'bold');
    legend({'Accuracy', 'Precision', 'Recall', 'Specificity', 'F1-Score'}, ...
          'Location', 'bestoutside', 'FontSize', 11);
    grid on;
    ylim([0 105]);
    
    % Add value labels on bars
    for i = 1:size(metrics_data, 1)
        for j = 1:size(metrics_data, 2)
            text(i + (j-3)*0.15, metrics_data(i,j) + 2, ...
                sprintf('%.1f', metrics_data(i,j)), ...
                'HorizontalAlignment', 'center', 'FontSize', 8, ...
                'FontWeight', 'bold');
        end
    end
    
    % Save figure
    saveas(gcf, [resultsPath 'metrics_comparison.png']);
    fprintf('    Saved: metrics_comparison.png\n');
    close(gcf);
end
