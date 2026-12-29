%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Handwritten-digit recognition (8x8 images) with a random forest.
%=============================================================================
d = sklearn.datasets.load_digits();
X = d.data;          % 1797 x 64
y = d.target;        % digit 0..9
fprintf('Dataset: %d samples, %d features, %d classes.\n', ...
  size(X, 1), size(X, 2), numel(unique(y)));
%=============================================================================
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  X, y, 'test_size', 0.25, 'random_state', 0, 'stratify', y);
%=============================================================================
model = sklearn.ensemble.RandomForestClassifier('n_estimators', 200, 'random_state', 0);
fit(model, Xtrain, ytrain);
%=============================================================================
yhat = predict(model, Xtest);
fprintf('Test accuracy: %.3f\n', sklearn.metrics.accuracy_score(ytest, yhat));
%=============================================================================
disp('Confusion matrix (rows = true digit, cols = predicted):');
disp(sklearn.metrics.confusion_matrix(ytest, yhat));
%=============================================================================
report = sklearn.capture('sklearn.metrics.classification_report', ytest, yhat);
disp(report);
%=============================================================================
