%% CLEANUP_PROJECT - Remove invalid synthetic results

fprintf('Cleaning up invalid synthetic results...\n\n');

% Step 1: Archive old results
if exist('results', 'dir') && ~isempty(dir('results/*.csv'))
    fprintf('Archiving old results to results_SYNTHETIC_INVALID/...\n');
    if ~exist('results_SYNTHETIC_INVALID', 'dir')
        mkdir('results_SYNTHETIC_INVALID');
    end
    movefile('results/*', 'results_SYNTHETIC_INVALID/');
    fprintf('  ✓ Archived\n\n');
else
    fprintf('  No old results to archive\n\n');
end

% Step 2: Rename old main script
if exist('main_DR_pipeline.m', 'file') && ~exist('main_DR_pipeline_SYNTHETIC.m', 'file')
    fprintf('Renaming main_DR_pipeline.m to main_DR_pipeline_SYNTHETIC.m...\n');
    movefile('main_DR_pipeline.m', 'main_DR_pipeline_SYNTHETIC.m');
    fprintf('  ✓ Renamed\n\n');
end

% Step 3: Verify new script exists
if exist('main_DR_pipeline_REAL_IMAGES.m', 'file')
    fprintf('✓ main_DR_pipeline_REAL_IMAGES.m found\n\n');
else
    warning('✗ main_DR_pipeline_REAL_IMAGES.m NOT FOUND!');
    fprintf('  Please download this file from Claude\n\n');
end

% Step 4: Verify extract_real_features exists
if exist('functions/extract_real_features.m', 'file')
    fprintf('✓ extract_real_features.m found\n\n');
else
    warning('✗ extract_real_features.m NOT FOUND in functions/!');
    fprintf('  Please download this file from Claude\n\n');
end

% Step 5: List what's ready
fprintf('========================================\n');
fprintf('PROJECT CLEANUP COMPLETE\n');
fprintf('========================================\n\n');

fprintf('Ready to run with REAL images:\n');
fprintf('  1. Update dataPath in main_DR_pipeline_REAL_IMAGES.m (line 19)\n');
fprintf('  2. Run: main_DR_pipeline_REAL_IMAGES\n\n');

fprintf('Files you can DELETE (100%% synthetic):\n');
fprintf('  - results_SYNTHETIC_INVALID/ folder (or keep for comparison)\n');
fprintf('  - main_DR_pipeline_SYNTHETIC.m (or keep for reference)\n\n');