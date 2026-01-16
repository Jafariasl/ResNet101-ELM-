function [TrainingTime, TestingTime, TrainingAccuracy, TestingAccuracy] = My_ELM(train_data, test_data, NumberofHiddenNeurons, parSim)
% ----------------------------------------------------------------------
%   Extreme Learning Machine (ELM) Classifier
% ----------------------------------------------------------------------

%% ---------------------- Optional Parallel Execution -------------------
% If parSim = 1, MATLAB will open a parallel execution block (SPMD).
% This does not change the algorithm but allows parallel operations.
if parSim == 1
    spmd
    end
end

%% ---------------------- Prepare Training Data -------------------------
% The first column contains class labels.
% The remaining columns contain feature vectors extracted from deep learning.
TrainTargets = train_data(:,1)';          
TrainInputs  = train_data(:,2:end)';      
clear train_data;                          % Free memory after extraction

%% ---------------------- Prepare Testing Data --------------------------
% Same structure as training data: labels + features.
TestTargets = test_data(:,1)';            
TestInputs  = test_data(:,2:end)';        
clear test_data;

% Basic dataset dimensions
numTrain  = size(TrainInputs,2);
numTest   = size(TestInputs,2);
numInputs = size(TrainInputs,1);

%% ---------------------- Initialize Hidden Layer -----------------------
% Start measuring CPU time for training.
startTrain = cputime;

% Randomly initialize input weights and hidden neuron biases.
% These values remain fixed during training (ELM property).
InputWeight = rand(NumberofHiddenNeurons, numInputs) * 2 - 1;
HiddenBias  = rand(NumberofHiddenNeurons, 1);

% Compute raw hidden layer output for training samples.
HiddenTrainRaw = InputWeight * TrainInputs;
clear TrainInputs;

% Expand bias vector to match number of samples.
BiasMatrix = repmat(HiddenBias, 1, numTrain);

% Add bias to hidden layer input.
HiddenTrainRaw = HiddenTrainRaw + BiasMatrix;

% Apply activation function (sigmoid).
HiddenTrain = 1 ./ (1 + exp(-HiddenTrainRaw));
clear HiddenTrainRaw;

%% ---------------------- Compute Output Weights ------------------------
% Output weights are computed using Moore–Penrose pseudoinverse.
OutputWeight = pinv(HiddenTrain') * TrainTargets';

% Total CPU time spent on training.
TrainingTime = cputime - startTrain;

%% ---------------------- Training Predictions --------------------------
% Compute predicted labels for training data.
TrainOutputs = (HiddenTrain' * OutputWeight)';
clear HiddenTrain;

%% ---------------------- Testing Phase ---------------------------------
% Start measuring CPU time for testing.
startTest = cputime;

% Compute hidden layer output for test samples.
HiddenTestRaw = InputWeight * TestInputs;
clear TestInputs;

BiasMatrix = repmat(HiddenBias, 1, numTest);
HiddenTestRaw = HiddenTestRaw + BiasMatrix;

HiddenTest = 1 ./ (1 + exp(-HiddenTestRaw));

% Compute predicted labels for test data.
TestOutputs = (HiddenTest' * OutputWeight)';

% Total CPU time spent on testing.
TestingTime = cputime - startTest;

%% ---------------------- Compute Accuracies ----------------------------
trainErrors = 0;
testErrors  = 0;

% Training accuracy
for i = 1:size(TrainTargets,2)
    [~, expected] = max(TrainTargets(:,i));
    [~, actual]   = max(TrainOutputs(:,i));
    if actual ~= expected
        trainErrors = trainErrors + 1;
    end
end
TrainingAccuracy = 1 - trainErrors / size(TrainTargets,2);

% Testing accuracy
for i = 1:size(TestTargets,2)
    [~, expected] = max(TestTargets(:,i));
    [~, actual]   = max(TestOutputs(:,i));
    if actual ~= expected
        testErrors = testErrors + 1;
    end
end
TestingAccuracy = 1 - testErrors / size(TestTargets,2);

%% ---------------------- Save Results ----------------------------------
% Save predicted and expected labels for external evaluation.
[~, PredictedLabels] = max(TestOutputs);
[~, ExpectedLabel]   = max(TestTargets);

save TestOutputs TestOutputs
save PredictedLabels PredictedLabels
save ExpectedLabel ExpectedLabel

end
