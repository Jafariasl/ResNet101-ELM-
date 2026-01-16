function [Accuracy, Precision, Recall, Specificity, FScore, IoU]=Evaluation_Factors(PredictedLabels, ExpectedLabel)

% Convert to categorical if necessary
PredictedLabels = categorical(PredictedLabels);
ExpectedLabels = categorical(ExpectedLabel);

% Confusion matrix
confMat = confusionmat(ExpectedLabels, PredictedLabels);

% Extract true positives, false positives, true negatives, and false negatives
TP = confMat(2, 2); % True Positives
FP = confMat(1, 2); % False Positives
TN = confMat(1, 1); % True Negatives
FN = confMat(2, 1); % False Negatives

% Calculate metrics
Accuracy    = (TP + TN) / (TP + TN + FP + FN);
Precision   = TP / (TP + FP);
Recall      = TP / (TP + FN);  % Same as Sensitivity
Specificity = TN / (TN + FP);
FScore      = 2 * (Precision * Recall) / (Precision + Recall);

% IoU (Intersection over Union) for positive class
Intersection = TP;
Union = TP + FP + FN;
IoU = Intersection / Union;

% Display results
fprintf('Accuracy: %.2f\n', Accuracy);
fprintf('Precision: %.2f\n', Precision);
fprintf('Recall (Sensitivity): %.2f\n', Recall);
fprintf('Specificity: %.2f\n', Specificity);
fprintf('F-score: %.2f\n', FScore);
fprintf('IoU: %.2f\n', IoU);
