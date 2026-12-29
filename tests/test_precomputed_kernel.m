%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% <--PYTHON ENVIRONMENT REQUIRED-->
%=============================================================================
if ~ismodule('sklearn')
  run([fileparts(nfilename('fullpathext')), '/../loader.m']);
end
%=============================================================================
if ~sklearn.isavailable()
  skip_testsuite(true, 'scikit-learn not available in the Python environment.')
end
%=============================================================================
% A kernel computed in Nelson and passed as a precomputed Gram matrix matches
% the built-in RBF kernel exactly.
d = sklearn.datasets.load_iris();
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.3, 'random_state', 0, 'stratify', d.target);
%=============================================================================
gamma = 0.5;
gram = @(A, B) exp(-gamma * max(sum(A .^ 2, 2) + (sum(B .^ 2, 2)') - 2 * (A * B'), 0));
%=============================================================================
model = sklearn.svm.SVC('kernel', 'precomputed', 'C', 1);
fit(model, gram(Xtrain, Xtrain), ytrain);
yhat = predict(model, gram(Xtest, Xtrain));
acc = sklearn.metrics.accuracy_score(ytest, yhat);
%=============================================================================
builtin = sklearn.svm.SVC('kernel', 'rbf', 'gamma', gamma, 'C', 1);
fit(builtin, Xtrain, ytrain);
accBuiltin = sklearn.metrics.accuracy_score(ytest, predict(builtin, Xtest));
%=============================================================================
assert_istrue(acc > 0.9);
assert_isapprox(acc, accBuiltin, 1e-9);
%=============================================================================
