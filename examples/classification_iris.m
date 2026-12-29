%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Iris classification with a Support Vector Classifier.
%=============================================================================
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
%=============================================================================
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  X, y, 'test_size', 0.3, 'random_state', 0);
%=============================================================================
model = sklearn.svm.SVC('C', 1, 'kernel', 'rbf', 'gamma', 'scale');
fit(model, Xtrain, ytrain);
%=============================================================================
yhat = predict(model, Xtest);
accuracy = sklearn.metrics.accuracy_score(ytest, yhat);
fprintf('Test accuracy: %.3f\n', accuracy);
%=============================================================================
C = sklearn.metrics.confusion_matrix(ytest, yhat);
disp('Confusion matrix:');
disp(C);
%=============================================================================
