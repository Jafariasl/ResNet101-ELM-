%% ======================================================================
%   ResNet101 + ELM Pipeline  
%   Manuscript Number: AUTCON-D-25-04968
%   Developed in MATLAB R2023a
%
%   Author: Jafar Jafari-Asl
%   Email:  jafar.jafariasl@uni-rostock.de
%   Website: https://jjafariasl.weebly.com/
%
%   Citation:
%   Jafari-Asl, J., Krause, N., Spyridis, S., and Ploennigs, J.
%   "Efficient Concrete Crack Diagnosis Using Deep Learning and
%   Extreme Learning Machine with Foundational Model Benchmarking"
%   (Under review in Automation in Construction)
% ======================================================================

clc; clear; close all;

%% ======================================================================
%   1. Load Dataset
%   ----------------------------------------------------------------------
%   Download the dataset from the corresponding source and store it
%   locally on your machine. Then specify the folder path below to load
%   the images into MATLAB.
% ======================================================================

datasetPath = fullfile('case_1');   % Path to the dataset folder
imds = imageDatastore(datasetPath, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

numClasses = numel(categories(imds.Labels));   % Number of classes

fprintf('Dataset loaded successfully. Number of classes: %d\n', numClasses);


%% ======================================================================
%   2. Split Dataset (70% Training – 30% Testing)
%   ----------------------------------------------------------------------
%   The dataset is randomly divided into 70% for training and 30% for
%   testing to ensure balanced evaluation.
% ======================================================================

trainRatio = 0.70;
[trainSet, testSet] = splitEachLabel(imds, trainRatio, 'randomized');

fprintf('Training samples: %d | Testing samples: %d\n', ...
    numel(trainSet.Files), numel(testSet.Files));


%% ======================================================================
%   3. Deep Learning Feature Extraction (ResNet101)
%   ----------------------------------------------------------------------
%   ResNet101 is used as a feature extractor. All images are resized to
%   match the network input size, and grayscale images are converted to RGB.
% ======================================================================

net = resnet101();
inputSize = net.Layers(1).InputSize;
featureLayer = 'fc1000';

augTrain = augmentedImageDatastore(inputSize, trainSet, 'ColorPreprocessing', 'gray2rgb');
augTest  = augmentedImageDatastore(inputSize, testSet,  'ColorPreprocessing', 'gray2rgb');

trainFeatures = activations(net, augTrain, featureLayer, 'MiniBatchSize', 64, 'OutputAs', 'columns');
testFeatures  = activations(net, augTest,  featureLayer, 'MiniBatchSize', 64, 'OutputAs', 'columns');

trainFeatures = double(trainFeatures);
testFeatures  = double(testFeatures);

trainLabels = grp2idx(trainSet.Labels)';
testLabels  = grp2idx(testSet.Labels)';

fprintf('Feature extraction completed.\n');


%% ======================================================================
%   4. Prepare Data for ELM
%   ----------------------------------------------------------------------
%   The extracted features and corresponding labels are combined into
%   matrices suitable for training and testing the ELM classifier.
% ======================================================================

ELM_Train = [trainLabels' trainFeatures'];
ELM_Test  = [testLabels'  testFeatures'];

save ELM_Train ELM_Train
save ELM_Test  ELM_Test

fprintf('ELM training and testing matrices saved.\n');


%% ======================================================================
%   5. Train ELM Classifier
%   ----------------------------------------------------------------------
%   The Extreme Learning Machine (ELM) is trained using the extracted
%   deep features. The number of hidden neurons and activation function
%   can be adjusted as needed.
% ======================================================================

numHiddenNeurons = 15000;


[trainTime, testTime, trainAcc, testAcc] = ...
    My_ELM(ELM_Train, ELM_Test, numHiddenNeurons, parSim);

fprintf('Training Accuracy: %.2f%% | Testing Accuracy: %.2f%%\n', trainAcc, testAcc);


%% ======================================================================
%   6. Evaluation Metrics
%   ----------------------------------------------------------------------
%   Load predicted and expected labels and compute evaluation metrics
%   including Accuracy, Precision, Recall, Specificity, F-score, and IoU.
% ======================================================================

load('PredictedLabels.mat');
load('ExpectedLabel.mat');

[Accuracy, Precision, Recall, Specificity, FScore, IoU] = ...
    Evaluation_Factors(PredictedLabels, ExpectedLabel);

Results = [Accuracy, Precision, Recall, Specificity, FScore, IoU];

fprintf('Evaluation completed.\n');
