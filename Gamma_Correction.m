%% Gamma Correction for Image Enhancement
clear; clc; close all;

% ================================
% 1. Simple Configuration
% ================================
imagePath = 'R:\D\Papers-2025\Papers-UROS\CNN\E-DiCoNet-main\CaseII\Positive\04460.jpg';  % Change it to your datasets
outputFolder = 'Enhanced_Images';          % Output folder name
gammaValue = 0.8;                         % Optimal gamma value from the study

% ================================
% 2. Create Output Folder
% ================================
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
    fprintf('Created new folder: %s\n', outputFolder);
end

% ================================
% 3. Read and Enhance Image
% ================================
try
    % Read the image
    originalImage = imread(imagePath);
    fprintf('Image loaded: %s\n', imagePath);
    
    % Convert to double (0 to 1 range)
    imgDouble = im2double(originalImage);
    
    % Apply gamma correction: I_out = I_in ^ gamma
    enhancedImage = imgDouble .^ gammaValue;
    
    % ================================
    % 4. Display Results
    % ================================
    figure('Position', [100 100 900 400], 'Name', 'Gamma Correction Results');
    
    % Original image
    subplot(1,3,1);
    imshow(originalImage);
    title('Original Image');
    
    % Enhanced image
    subplot(1,3,2);
    imshow(enhancedImage);
    title(sprintf('Enhanced (γ=%.1f)', gammaValue));
    
    % Histogram comparison
    subplot(1,3,3);
    
    % Convert to grayscale for histogram
    if size(originalImage,3) == 3  % Color image
        grayOrig = rgb2gray(imgDouble);
        grayEnh = rgb2gray(enhancedImage);
    else  % Grayscale image
        grayOrig = imgDouble;
        grayEnh = enhancedImage;
    end
    
    % Plot histograms
    histogram(grayOrig(:), 50, 'FaceColor', 'r', 'FaceAlpha', 0.5);
    hold on;
    histogram(grayEnh(:), 50, 'FaceColor', 'b', 'FaceAlpha', 0.5);
    title('Histogram Comparison');
    legend('Original', 'Enhanced');
    xlabel('Pixel Intensity');
    ylabel('Frequency');
    grid on;
    
    % ================================
    % 5. Save Enhanced Image
    % ================================
    [~, name, ext] = fileparts(imagePath);
    outputName = sprintf('%s_gamma_%.1f%s', name, gammaValue, ext);
    outputPath = fullfile(outputFolder, outputName);
    
    % Convert back to uint8 for saving
    enhancedImageToSave = im2uint8(enhancedImage);
    imwrite(enhancedImageToSave, outputPath);
    
    fprintf('Enhanced image saved:\n%s\n', outputPath);
    fprintf('Gamma value used: %.1f\n', gammaValue);
    
    % Calculate improvement metrics
    contrastOrig = std(grayOrig(:));
    contrastEnh = std(grayEnh(:));
    fprintf('Contrast improvement: %.2fx\n', contrastEnh/contrastOrig);
    
catch error
    fprintf('Error! Please check the image path:\n%s\n', error.message);
end

