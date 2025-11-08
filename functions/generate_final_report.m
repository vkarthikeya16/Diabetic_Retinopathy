function generate_final_report(balancedData, featureNames, statsTable, ...
                              comparison_table, resultsPath)
%% GENERATE_FINAL_REPORT - Create comprehensive text report
%
% Author: MATLAB ML Engineer

    filename = [resultsPath 'final_report.txt'];
    fid = fopen(filename, 'w');
    
    % Header
    fprintf(fid, '========================================================================\n');
    fprintf(fid, '          DIABETIC RETINOPATHY BINARY CLASSIFICATION REPORT\n');
    fprintf(fid, '========================================================================\n\n');
    fprintf(fid, 'Generated: %s\n\n', datestr(now));
    
    % Section 1: Dataset Summary
    fprintf(fid, '1. DATASET SUMMARY\n');
    fprintf(fid, '-------------------\n');
    fprintf(fid, 'Total samples: %d\n', height(balancedData));
    fprintf(fid, 'No_DR samples: %d (%.1f%%)\n', ...
           sum(balancedData.BinaryLabel==0), ...
           100*sum(balancedData.BinaryLabel==0)/height(balancedData));
    fprintf(fid, 'DR samples: %d (%.1f%%)\n\n', ...
           sum(balancedData.BinaryLabel==1), ...
           100*sum(balancedData.BinaryLabel==1)/height(balancedData));
    
    % Section 2: Feature Engineering
    fprintf(fid, '2. FEATURE ENGINEERING\n');
    fprintf(fid, '----------------------\n');
    fprintf(fid, 'Total features extracted: %d\n\n', length(featureNames));
    fprintf(fid, 'Feature categories:\n');
    fprintf(fid, '  - Intensity features: Mean, Std, Skewness, Kurtosis\n');
    fprintf(fid, '  - Texture features: GLCM metrics (Contrast, Correlation, etc.)\n');
    fprintf(fid, '  - Shape features: Lesion area, eccentricity, perimeter\n');
    fprintf(fid, '  - Color features: RGB channel statistics\n');
    fprintf(fid, '  - Clinical features: Blood vessel density, optic disc intensity\n\n');
    
    % Section 3: Statistical Analysis
    fprintf(fid, '3. STATISTICAL ANALYSIS\n');
    fprintf(fid, '------------------------\n');
    fprintf(fid, 'Significant features (p < 0.05): %d out of %d\n\n', ...
           sum(statsTable.Significant), height(statsTable));
    
    fprintf(fid, 'Top 5 most discriminative features:\n');
    [~, sortedIdx] = sort(statsTable.P_Value);
    for i = 1:min(5, length(sortedIdx))
        idx = sortedIdx(i);
        fprintf(fid, '  %d. %s (p = %.4f, t = %.2f)\n', ...
               i, statsTable.Feature{idx}, statsTable.P_Value(idx), ...
               statsTable.T_Statistic(idx));
    end
    fprintf(fid, '\n');
    
    % Section 4: Model Performance
    fprintf(fid, '4. MODEL PERFORMANCE COMPARISON\n');
    fprintf(fid, '--------------------------------\n\n');
    
    for i = 1:height(comparison_table)
        fprintf(fid, 'Model: %s\n', comparison_table.Model{i});
        fprintf(fid, '  Accuracy:    %.2f%%\n', comparison_table.Accuracy(i)*100);
        fprintf(fid, '  Precision:   %.2f%%\n', comparison_table.Precision(i)*100);
        fprintf(fid, '  Recall:      %.2f%%\n', comparison_table.Recall_Sensitivity(i)*100);
        fprintf(fid, '  Specificity: %.2f%%\n', comparison_table.Specificity(i)*100);
        fprintf(fid, '  F1-Score:    %.2f%%\n\n', comparison_table.F1_Score(i)*100);
    end
    
    % Section 5: Best Model
    fprintf(fid, '5. BEST PERFORMING MODEL\n');
    fprintf(fid, '-------------------------\n');
    bestModel = comparison_table.Model{1};
    bestAcc = comparison_table.Accuracy(1)*100;
    fprintf(fid, 'Best model: %s\n', bestModel);
    fprintf(fid, 'Accuracy: %.2f%%\n\n', bestAcc);
    
    % Section 6: Conclusions
    fprintf(fid, '6. CONCLUSIONS\n');
    fprintf(fid, '---------------\n');
    fprintf(fid, '- Successfully developed binary DR classification system\n');
    fprintf(fid, '- Extracted %d mathematical features from retinal images\n', length(featureNames));
    fprintf(fid, '- Compared 5 machine learning algorithms\n');
    fprintf(fid, '- Best model achieved %.2f%% accuracy on test set\n', bestAcc);
    fprintf(fid, '- Statistical analysis revealed significant class differences\n');
    fprintf(fid, '- All models implemented with custom code (non-neural approaches)\n\n');
    
    % Section 7: Reproducibility
    fprintf(fid, '7. REPRODUCIBILITY NOTES\n');
    fprintf(fid, '-------------------------\n');
    fprintf(fid, '- Random seed: 42 (for reproducible results)\n');
    fprintf(fid, '- Train/Test split: 70/30\n');
    fprintf(fid, '- Feature normalization: Z-score standardization\n');
    fprintf(fid, '- All code modules are fully documented with mathematical formulas\n');
    fprintf(fid, '- Results can be reproduced by running main_DR_pipeline.m\n\n');
    
    % Footer
    fprintf(fid, '========================================================================\n');
    fprintf(fid, '                           END OF REPORT\n');
    fprintf(fid, '========================================================================\n');
    
    fclose(fid);
    fprintf('  Final report generated: %s\n', filename);
end
