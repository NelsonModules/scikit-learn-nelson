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
if exist('pyfunction') == 0
  skip_testsuite(true, 'pyfunction (Nelson callback) not available in this build.')
end
%=============================================================================
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
%=============================================================================
% A metric written in Nelson, called back by scikit-learn during CV, matches
% the built-in accuracy scorer.
nelsonAccuracy = @(ytrue, ypred) sum(ytrue == ypred) / numel(ytrue);
sc = sklearn.scorer(nelsonAccuracy);
cvCustom = sklearn.model_selection.cross_val_score(sklearn.svm.SVC(), X, y, 'cv', 3, 'scoring', sc);
cvBuiltin = sklearn.model_selection.cross_val_score(sklearn.svm.SVC(), X, y, 'cv', 3);
assert_isequal(numel(cvCustom), 3);
assert_isapprox(cvCustom, cvBuiltin, 1e-9);
%=============================================================================
% A transformer whose transform is a Nelson function.
ft = sklearn.functiontransformer(@(M) M * 2);
Z = fit_transform(ft, X);
assert_isapprox(Z, X * 2, 1e-9);
%=============================================================================
% A transformer with a Nelson inverse: log then exp recovers the input.
ftinv = sklearn.functiontransformer(@(M) log(M), 'inverse', @(M) exp(M));
Zi = fit_transform(ftinv, [1 2; 3 4]);
assert_isapprox(inverse_transform(ftinv, Zi), [1 2; 3 4], 1e-9);
%=============================================================================
% A kernel computed in Nelson (SVC kernel callback) matches the built-in RBF.
gamma = 0.5;
rbf = @(A, B) exp(-gamma * max(sum(A .^ 2, 2) + (sum(B .^ 2, 2)') - 2 * (A * B'), 0));
mk = sklearn.svm.SVC('kernel', sklearn.kernel(rbf), 'C', 1);
fit(mk, X, y);
mb = sklearn.svm.SVC('kernel', 'rbf', 'gamma', gamma, 'C', 1);
fit(mb, X, y);
assert_isequal(predict(mk, X), predict(mb, X));
%=============================================================================
