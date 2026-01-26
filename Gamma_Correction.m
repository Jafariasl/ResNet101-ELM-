%% Gamma Correction for Image Enhancement
clear; clc; close all;

% ================================
% 1. Simple Configuration
% ================================
imagePath = 'R:\D\Papers-2025\Papers-UROS\CNN\E-DiCoNet-main\CaseII\Positive\04460.jpg';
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

% % ================================
% % Quick Guide for Batch Processing
% % ================================
% fprintf('\n===============================\n');
% fprintf('BATCH PROCESSING GUIDE\n');
% fprintf('===============================\n\n');
% 
% fprintf('Simple code to process all images in a folder:\n\n');
% fprintf('inputFolder = ''C:\\\\Images\\\\Input'';\n');
% fprintf('outputFolder = ''Enhanced_Images'';\n');
% fprintf('gammaValue = 0.8;\n\n');
% fprintf('%% Create output folder\n');
% fprintf('if ~exist(outputFolder, ''dir'')\n');
% fprintf('    mkdir(outputFolder);\n');
% fprintf('end\n\n');
% fprintf('%% Get all image files\n');
% fprintf('files = dir(fullfile(inputFolder, ''*.jpg''));\n');
% fprintf('files = [files; dir(fullfile(inputFolder, ''*.png''))];\n');
% fprintf('files = [files; dir(fullfile(inputFolder, ''*.bmp''))];\n\n');
% fprintf('for i = 1:length(files)\n');
% fprintf('    %% Read image\n');
% fprintf('    imgPath = fullfile(inputFolder, files(i).name);\n');
% fprintf('    img = imread(imgPath);\n');
% fprintf('    \n');
% fprintf('    %% Apply gamma correction\n');
% fprintf('    imgEnhanced = im2double(img) .^ gammaValue;\n');
% fprintf('    \n');
% fprintf('    %% Save enhanced image\n');
% fprintf('    [~, name, ext] = fileparts(files(i).name);\n');
% fprintf('    outputName = sprintf(''%%s_gamma_%%0.1f%%s'', name, gammaValue, ext);\n');
% fprintf('    outputPath = fullfile(outputFolder, outputName);\n');
% fprintf('    imwrite(im2uint8(imgEnhanced), outputPath);\n');
% fprintf('    \n');
% fprintf('    fprintf(''Processed: %%s\\n'', files(i).name);\n');
% fprintf('end\n');
% fprintf('fprintf(''\\nBatch processing completed!\\n'');\n\n');
% 
% fprintf('===============================\n');
% fprintf('INSTRUCTIONS\n');
% fprintf('===============================\n\n');
% fprintf('1. SINGLE IMAGE PROCESSING:\n');
% fprintf('   - Replace "imagePath" on line 9 with your image path\n');
% fprintf('   - Run the code (F5)\n');
% fprintf('   - Enhanced image saved in "Enhanced_Images" folder\n\n');
% fprintf('2. BATCH PROCESSING:\n');
% fprintf('   - Use the batch processing code above\n');
% fprintf('   - Set "inputFolder" to your images folder\n');
% fprintf('   - All images will be enhanced and saved\n\n');
% fprintf('3. GAMMA VALUES:\n');
% fprintf('   - γ < 1.0: Brightens the image\n');
% fprintf('   - γ > 1.0: Darkens the image\n');
% fprintf('   - Optimal for cracks: γ = 0.8 (from your study)\n\n');
% fprintf('4. IMAGE FORMATS SUPPORTED:\n');
% fprintf('   - JPG/JPEG, PNG, BMP, TIFF\n');