%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Custom kernel with an SVM, computed entirely in Nelson.
%
% scikit-learn cannot call a Nelson function back as a kernel, but it accepts a
% precomputed Gram matrix (kernel = 'precomputed'). You compute the kernel in
% Nelson and pass the matrix:
%   - train on K_train(i, j) = k(Xtrain(i,:), Xtrain(j,:))   (n_train x n_train)
%   - predict on K_test(i, j)  = k(Xtest(i,:),  Xtrain(j,:))  (n_test  x n_train)
%=============================================================================
d = sklearn.datasets.load_iris();
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.3, 'random_state', 0, 'stratify', d.target);
%=============================================================================
% An RBF kernel k(a, b) = exp(-gamma * ||a - b||^2), as a Nelson function of two
% sample matrices. The pairwise squared distances are computed with matrix ops.
gamma = 0.5;
gram = @(A, B) exp(-gamma * max(sum(A .^ 2, 2) + (sum(B .^ 2, 2)') - 2 * (A * B'), 0));
%=============================================================================
model = sklearn.svm.SVC('kernel', 'precomputed', 'C', 1);
Ktrain = gram(Xtrain, Xtrain);
fit(model, Ktrain, ytrain);
%=============================================================================
Ktest = gram(Xtest, Xtrain);
yhat = predict(model, Ktest);
accuracy = sklearn.metrics.accuracy_score(ytest, yhat);
fprintf('Precomputed RBF kernel accuracy: %.3f\n', accuracy);
%=============================================================================
% Sanity check: the built-in RBF kernel with the same gamma gives the same
% result, which confirms the Nelson-side kernel is correct.
builtin = sklearn.svm.SVC('kernel', 'rbf', 'gamma', gamma, 'C', 1);
fit(builtin, Xtrain, ytrain);
accuracyBuiltin = sklearn.metrics.accuracy_score(ytest, predict(builtin, Xtest));
fprintf('Built-in RBF kernel accuracy:    %.3f\n', accuracyBuiltin);
%=============================================================================
