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
parts = str2double(strsplit(char(sklearn.internal.dispatch('sklearn_version')), '.'));
if parts(1) == 1 && parts(2) < 10
  skip_testsuite(true, 'scikit-learn 1.10 or later required.')
end
%=============================================================================
% IterativeImputer is stable and has a wrapper.
imp = sklearn.impute.IterativeImputer('random_state', 0);
Z = fit_transform(imp, [1 2; 2 4; 3 NaN; 4 8]);
assert_isapprox(Z(3, 2), 6, 0.1);
%=============================================================================
% Native categorical splits: indices (0-based) or a logical mask, one or more.
X = [0 1 5; 1 2 6; 2 0 7; 0 1 8; 1 2 9; 2 0 1];
y = [0; 1; 0; 0; 1; 0];
selectors = {0, [0 1], int32([0 1]), [true true false]};
for k = 1:numel(selectors)
  tree = sklearn.tree.DecisionTreeClassifier('categorical_features', selectors{k});
  fit(tree, X, y);
  assert_isequal(predict(tree, X), y);
end
forest = sklearn.ensemble.RandomForestClassifier('n_estimators', 5, 'random_state', 0);
set_params(forest, 'categorical_features', [0 1]);
fit(forest, X, y);
assert_isequal(numel(predict(forest, X)), 6);
%=============================================================================
% Elastic-net penalty for the generalized linear models.
[Xr, yr] = sklearn.datasets.make_regression('n_samples', 60, 'n_features', 8, 'random_state', 0);
counts = round(exp(yr / max(abs(yr))));
glm = sklearn.linear_model.PoissonRegressor('alpha', 1, 'l1_ratio', 1.0);
fit(glm, Xr, counts);
assert_istrue(any(glm.coef_ == 0));
%=============================================================================
% LogisticRegression takes alpha (1/C) and an automatic solver.
clf = sklearn.linear_model.LogisticRegression('alpha', 1, 'l1_ratio', 0.5);
fit(clf, X, y);
assert_istrue(~isempty(char(clf.solver_)));
%=============================================================================
% Objects removed by scikit-learn 1.10 have no wrapper left.
assert_isequal(numel(sklearn.catalog('PassiveAggressive')), 0);
%=============================================================================
