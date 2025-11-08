function features = extract_real_features(imagePath)
%% EXTRACT_REAL_FEATURES - Extract features from actual retinal fundus image
%
% This function extracts 20 mathematical features from a real retinal image
%
% Input:
%   imagePath - Full path to image file (e.g., 'images/1.jpg')
%
% Output:
%   features - 1x20 vector of extracted features
%
% Author: MATLAB ML Engineer

    % Read image
    img = imread(imagePath);
    
    % Convert to grayscale if needed
    if size(img, 3) == 3
        grayImg = rgb2gray(img);
    else
        grayImg = img;
    end
    
    % Convert to double for processing
    grayImg = double(grayImg);
    
    % Normalize to [0, 1]
    grayImg = grayImg / 255.0;
    
    %% 1. INTENSITY FEATURES (4 features)
    
    % Mean Intensity
    mean_intensity = mean(grayImg(:));
    
    % Standard Deviation
    std_intensity = std(grayImg(:));
    
    % Skewness
    skewness_intensity = skewness(grayImg(:));
    
    % Kurtosis
    kurtosis_intensity = kurtosis(grayImg(:));
    
    %% 2. ENTROPY AND ENERGY (2 features)
    
    % Entropy (measure of randomness)
    entropy_val = entropy(grayImg);
    
    % Energy (sum of squared elements)
    energy_val = sum(grayImg(:).^2) / numel(grayImg);
    
    %% 3. GLCM TEXTURE FEATURES (5 features)
    
    % Convert to uint8 for GLCM
    grayImg_uint8 = uint8(grayImg * 255);
    
    % Compute GLCM (Gray-Level Co-occurrence Matrix)
    % Using distance=1, angles=[0, 45, 90, 135 degrees]
    try
        glcm = graycomatrix(grayImg_uint8, 'Offset', [0 1; -1 1; -1 0; -1 -1], ...
                           'Symmetric', true, 'NumLevels', 8);
        
        % Calculate GLCM properties
        stats = graycoprops(glcm, {'Contrast', 'Correlation', 'Energy', 'Homogeneity'});
        
        % Average across all directions
        glcm_contrast = mean(stats.Contrast);
        glcm_correlation = mean(stats.Correlation);
        glcm_energy = mean(stats.Energy);
        glcm_homogeneity = mean(stats.Homogeneity);
        
        % GLCM Entropy
        glcm_normalized = glcm / sum(glcm(:));
        glcm_entropy = -sum(glcm_normalized(:) .* log(glcm_normalized(:) + eps));
        
    catch
        % If GLCM fails, use default values
        glcm_contrast = 0;
        glcm_correlation = 0;
        glcm_energy = 0;
        glcm_homogeneity = 0;
        glcm_entropy = 0;
    end
    
    %% 4. MORPHOLOGICAL FEATURES (3 features)
    
    % Simple thresholding to detect lesions/abnormalities
    threshold = graythresh(uint8(grayImg * 255));
    binaryImg = imbinarize(grayImg, threshold);
    
    % Invert if needed (lesions should be white)
    if sum(binaryImg(:)) > numel(binaryImg)/2
        binaryImg = ~binaryImg;
    end
    
    % Calculate region properties
    props = regionprops(binaryImg, 'Area', 'Eccentricity', 'Perimeter');
    
    if ~isempty(props)
        % Get largest region
        [~, idx] = max([props.Area]);
        lesion_area = props(idx).Area;
        lesion_eccentricity = props(idx).Eccentricity;
        lesion_perimeter = props(idx).Perimeter;
    else
        lesion_area = 0;
        lesion_eccentricity = 0;
        lesion_perimeter = 0;
    end
    
    %% 5. COLOR FEATURES (4 features)
    
    % Read original color image
    colorImg = imread(imagePath);
    if size(colorImg, 3) == 3
        red_channel = double(colorImg(:,:,1));
        green_channel = double(colorImg(:,:,2));
        blue_channel = double(colorImg(:,:,3));
        
        red_mean = mean(red_channel(:));
        green_mean = mean(green_channel(:));
        blue_mean = mean(blue_channel(:));
        
        % Red/Green ratio (important for hemorrhage detection)
        red_green_ratio = red_mean / (green_mean + eps);
    else
        % Grayscale image - use intensity values
        red_mean = mean_intensity * 255;
        green_mean = mean_intensity * 255;
        blue_mean = mean_intensity * 255;
        red_green_ratio = 1.0;
    end
    
    %% 6. CLINICAL FEATURES (2 features)
    
    % Blood vessel density (using edge detection as proxy)
    edges = edge(grayImg_uint8, 'Canny');
    blood_vessel_density = sum(edges(:)) / numel(edges);
    
    % Optic disc intensity (brightest region)
    % Assuming optic disc is one of the brightest regions
    sorted_intensities = sort(grayImg(:), 'descend');
    optic_disc_intensity = mean(sorted_intensities(1:round(0.05*numel(grayImg)))) * 255;
    
    %% Combine all features
    features = [
        mean_intensity * 255, ...      % Scale back to 0-255 range
        std_intensity * 255, ...
        skewness_intensity, ...
        kurtosis_intensity, ...
        entropy_val, ...
        energy_val, ...
        glcm_contrast, ...
        glcm_correlation, ...
        glcm_energy, ...
        glcm_homogeneity, ...
        glcm_entropy, ...
        lesion_area, ...
        lesion_eccentricity, ...
        lesion_perimeter, ...
        red_mean, ...
        green_mean, ...
        blue_mean, ...
        red_green_ratio, ...
        blood_vessel_density, ...
        optic_disc_intensity
    ];
    
end