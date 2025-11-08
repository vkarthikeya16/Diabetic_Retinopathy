%% ========================================================================
%  MATHEMATICAL FORMULAS FOR FEATURE ENGINEERING
%  ========================================================================
%  Task 3: Detailed mathematical concepts and equations for all features
%  extracted from retinal fundus images
%% ========================================================================

%% 1. INTENSITY-BASED FEATURES
%  -------------------------------------------------------------------------

%% 1.1 Mean Intensity
%  Definition: Average pixel intensity across the image
%  Formula: μ = (1/N) * Σ I(x,y)
%  where:
%    I(x,y) = intensity value at pixel (x,y)
%    N = total number of pixels
%
%  MATLAB Implementation:
%    mean_intensity = mean(image_matrix(:));

%% 1.2 Standard Deviation of Intensity
%  Definition: Measure of intensity variation
%  Formula: σ = sqrt((1/N) * Σ(I(x,y) - μ)²)
%  
%  MATLAB Implementation:
%    std_intensity = std(image_matrix(:));

%% 1.3 Skewness
%  Definition: Measure of asymmetry in intensity distribution
%  Formula: Skewness = E[(I - μ)³] / σ³
%           = (1/N) * Σ((I(x,y) - μ)/σ)³
%  
%  Interpretation:
%    - Positive skew: tail on the right (bright outliers)
%    - Negative skew: tail on the left (dark outliers)
%    - Zero: symmetric distribution
%
%  MATLAB Implementation:
%    skewness_intensity = skewness(image_matrix(:));

%% 1.4 Kurtosis
%  Definition: Measure of "tailedness" of distribution
%  Formula: Kurtosis = E[(I - μ)⁴] / σ⁴
%           = (1/N) * Σ((I(x,y) - μ)/σ)⁴
%  
%  Interpretation:
%    - High kurtosis: heavy tails, more outliers
%    - Low kurtosis: light tails, fewer outliers
%    - Normal distribution: kurtosis ≈ 3
%
%  MATLAB Implementation:
%    kurtosis_intensity = kurtosis(image_matrix(:));


%% 2. TEXTURE FEATURES (Gray-Level Co-occurrence Matrix - GLCM)
%  -------------------------------------------------------------------------
%  GLCM captures spatial relationships between pixel intensities
%  P(i,j) = probability that pixels with intensity i and j occur at 
%           specific spatial relationship

%% 2.1 GLCM Contrast
%  Definition: Measure of local intensity variations
%  Formula: Contrast = Σ Σ (i - j)² * P(i,j)
%  
%  Physical meaning: Measures the amount of local variation present
%  High contrast → large intensity differences between neighbors
%
%  MATLAB Implementation:
%    glcm = graycomatrix(gray_image, 'Offset', [0 1]);
%    stats = graycoprops(glcm, 'Contrast');
%    contrast = stats.Contrast;

%% 2.2 GLCM Correlation
%  Definition: Measure of linear dependency between pixel pairs
%  Formula: Correlation = Σ Σ [(i - μ_i)(j - μ_j) * P(i,j)] / (σ_i * σ_j)
%  where:
%    μ_i = Σ i * P_i(i)  (mean of row sums)
%    μ_j = Σ j * P_j(j)  (mean of column sums)
%    σ_i, σ_j = standard deviations
%
%  Range: [-1, 1]
%  High correlation → highly predictable pixel relationships
%
%  MATLAB Implementation:
%    stats = graycoprops(glcm, 'Correlation');
%    correlation = stats.Correlation;

%% 2.3 GLCM Energy (Angular Second Moment)
%  Definition: Measure of textural uniformity
%  Formula: Energy = Σ Σ P(i,j)²
%  
%  Range: [0, 1]
%  High energy → uniform/repetitive texture
%  Low energy → complex/heterogeneous texture
%
%  MATLAB Implementation:
%    stats = graycoprops(glcm, 'Energy');
%    energy = stats.Energy;

%% 2.4 GLCM Homogeneity (Inverse Difference Moment)
%  Definition: Measure of closeness of distribution to GLCM diagonal
%  Formula: Homogeneity = Σ Σ [P(i,j) / (1 + |i - j|)]
%  
%  Range: [0, 1]
%  High homogeneity → similar gray-tone distributions
%  Low homogeneity → heterogeneous texture
%
%  MATLAB Implementation:
%    stats = graycoprops(glcm, 'Homogeneity');
%    homogeneity = stats.Homogeneity;

%% 2.5 GLCM Entropy
%  Definition: Measure of randomness/disorder in texture
%  Formula: Entropy = -Σ Σ P(i,j) * log(P(i,j))
%  
%  High entropy → complex, disordered texture
%  Low entropy → simple, ordered texture
%
%  MATLAB Implementation:
%    entropy_value = -sum(glcm(:) .* log(glcm(:) + eps));


%% 3. SHAPE-BASED FEATURES (LESION ANALYSIS)
%  -------------------------------------------------------------------------
%  These features require segmentation of lesions (hemorrhages, 
%  exudates, microaneurysms)

%% 3.1 Lesion Area
%  Definition: Total number of pixels in lesion region
%  Formula: Area = Σ Σ B(x,y)
%  where B(x,y) = 1 if pixel is lesion, 0 otherwise
%
%  MATLAB Implementation:
%    binary_mask = imbinarize(processed_image);
%    area = sum(binary_mask(:));
%    % Or using regionprops:
%    props = regionprops(binary_mask, 'Area');
%    total_area = sum([props.Area]);

%% 3.2 Lesion Perimeter
%  Definition: Length of lesion boundary
%  Computed using boundary tracing algorithms
%
%  MATLAB Implementation:
%    props = regionprops(binary_mask, 'Perimeter');
%    total_perimeter = sum([props.Perimeter]);

%% 3.3 Lesion Eccentricity
%  Definition: Measure of how elongated a region is
%  Formula: e = sqrt(1 - (b²/a²))
%  where:
%    a = semi-major axis length
%    b = semi-minor axis length
%  
%  Range: [0, 1]
%  0 = perfect circle, 1 = line segment
%
%  MATLAB Implementation:
%    props = regionprops(binary_mask, 'Eccentricity');
%    mean_eccentricity = mean([props.Eccentricity]);


%% 4. COLOR CHANNEL FEATURES
%  -------------------------------------------------------------------------

%% 4.1 Red Channel Mean
%  Definition: Average intensity in red channel
%  Formula: μ_R = (1/N) * Σ R(x,y)
%  
%  Clinical relevance: Hemorrhages appear darker in red channel
%
%  MATLAB Implementation:
%    red_channel = rgb_image(:,:,1);
%    red_mean = mean(red_channel(:));

%% 4.2 Green Channel Mean
%  Definition: Average intensity in green channel
%  Formula: μ_G = (1/N) * Σ G(x,y)
%  
%  Clinical relevance: Best channel for vessel visualization
%
%  MATLAB Implementation:
%    green_channel = rgb_image(:,:,2);
%    green_mean = mean(green_channel(:));

%% 4.3 Blue Channel Mean
%  Definition: Average intensity in blue channel
%  Formula: μ_B = (1/N) * Σ B(x,y)
%  
%  Clinical relevance: Useful for detecting yellow exudates
%
%  MATLAB Implementation:
%    blue_channel = rgb_image(:,:,3);
%    blue_mean = mean(blue_channel(:));


%% 5. EXAMPLE: COMPLETE FEATURE EXTRACTION FUNCTION
%  -------------------------------------------------------------------------

function features = extract_features_from_image(image_path)
    % Read image
    img = imread(image_path);
    
    % Convert to grayscale for texture analysis
    if size(img, 3) == 3
        gray_img = rgb2gray(img);
    else
        gray_img = img;
    end
    
    % 1. Intensity features
    features.mean_intensity = mean(gray_img(:));
    features.std_intensity = std(double(gray_img(:)));
    features.skewness_intensity = skewness(double(gray_img(:)));
    features.kurtosis_intensity = kurtosis(double(gray_img(:)));
    
    % 2. Texture features (GLCM)
    glcm = graycomatrix(gray_img, 'Offset', [0 1; -1 1; -1 0; -1 -1]);
    stats = graycoprops(glcm, {'Contrast', 'Correlation', 'Energy', 'Homogeneity'});
    features.glcm_contrast = mean(stats.Contrast);
    features.glcm_correlation = mean(stats.Correlation);
    features.glcm_energy = mean(stats.Energy);
    features.glcm_homogeneity = mean(stats.Homogeneity);
    
    % Entropy (manual calculation)
    glcm_norm = glcm / sum(glcm(:));
    features.glcm_entropy = -sum(glcm_norm(:) .* log(glcm_norm(:) + eps));
    
    % 3. Shape features (example: detect bright regions as lesions)
    threshold = graythresh(gray_img);
    binary_mask = gray_img > (threshold * 255);
    props = regionprops(binary_mask, 'Area', 'Perimeter', 'Eccentricity');
    
    if ~isempty(props)
        features.lesion_area = sum([props.Area]);
        features.lesion_perimeter = sum([props.Perimeter]);
        features.lesion_eccentricity = mean([props.Eccentricity]);
    else
        features.lesion_area = 0;
        features.lesion_perimeter = 0;
        features.lesion_eccentricity = 0;
    end
    
    % 4. Color channel features
    if size(img, 3) == 3
        features.red_channel_mean = mean(img(:,:,1), 'all');
        features.green_channel_mean = mean(img(:,:,2), 'all');
        features.blue_channel_mean = mean(img(:,:,3), 'all');
    else
        features.red_channel_mean = features.mean_intensity;
        features.green_channel_mean = features.mean_intensity;
        features.blue_channel_mean = features.mean_intensity;
    end
end


%% 6. FEATURE NORMALIZATION
%  -------------------------------------------------------------------------
%% Z-score Normalization (Standardization)
%  Formula: z = (x - μ) / σ
%  Result: mean = 0, std = 1
%
%  MATLAB Implementation:
%    X_normalized = (X - mean(X)) ./ std(X);

%% Min-Max Normalization
%  Formula: x_norm = (x - x_min) / (x_max - x_min)
%  Result: range = [0, 1]
%
%  MATLAB Implementation:
%    X_normalized = (X - min(X)) ./ (max(X) - min(X));


%% ========================================================================
%  REFERENCES
%  ========================================================================
%  1. Haralick, R. M. (1973). Textural features for image classification.
%     IEEE Transactions on Systems, Man, and Cybernetics.
%  
%  2. Gonzalez, R. C., & Woods, R. E. (2018). Digital Image Processing.
%     Pearson Education.
%  
%  3. Niemeijer, M., et al. (2010). Retinopathy online challenge: 
%     Automatic detection of microaneurysms in digital color fundus 
%     photographs. IEEE TMI.
%% ========================================================================
