function visualize_confusion_matrices(y_test, y_pred_LR, y_pred_KNN, y_pred_NB, ...
                                     y_pred_Tree, y_pred_SVM, modelNames, resultsPath)
%% VISUALIZE_CONFUSION_MATRICES - Create confusion matrices for all models
%
% Author: MATLAB ML Engineer

    predictions = {y_pred_LR, y_pred_KNN, y_pred_NB, y_pred_Tree, y_pred_SVM};
    
    % Create figure
    figure('Position', [50, 50, 1400, 500]);
    
    for i = 1:5
        subplot(2, 3, i);
        
        % Compute confusion matrix
        cm = confusionmat(y_test, predictions{i});
        
        % Create heatmap
        imagesc(cm);
        colormap(flipud(gray));
        colorbar;
        
        % Add text annotations
        textStrings = num2str(cm(:), '%d');
        textStrings = strtrim(cellstr(textStrings));
        [x, y] = meshgrid(1:2);
        hStrings = text(x(:), y(:), textStrings(:), ...
                       'HorizontalAlignment', 'center', ...
                       'FontSize', 16, 'FontWeight', 'bold', 'Color', 'red');
        
        % Formatting
        set(gca, 'XTick', 1:2, 'XTickLabel', {'No DR', 'DR'}, 'FontSize', 11);
        set(gca, 'YTick', 1:2, 'YTickLabel', {'No DR', 'DR'}, 'FontSize', 11);
        xlabel('Predicted Class', 'FontSize', 12, 'FontWeight', 'bold');
        ylabel('True Class', 'FontSize', 12, 'FontWeight', 'bold');
        title(modelNames{i}, 'FontSize', 13, 'FontWeight', 'bold');
        axis square;
    end
    
    sgtitle('Confusion Matrices - All Models', 'FontSize', 16, 'FontWeight', 'bold');
    
    % Save figure
    saveas(gcf, [resultsPath 'confusion_matrices.png']);
    fprintf('    Saved: confusion_matrices.png\n');
    close(gcf);
end
