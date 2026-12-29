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
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
%=============================================================================
% Pipeline: scaler + classifier.
pipe = sklearn.pipeline.make_pipeline(sklearn.preprocessing.StandardScaler(), ...
  sklearn.linear_model.LogisticRegression('max_iter', 1000));
fit(pipe, X, y);
s = score(pipe, X, y);
assert_istrue(s > 0.9);
assert_istrue(pipe.isfitted());
%=============================================================================
% GridSearchCV over a pipeline parameter.
grid = struct();
grid.logisticregression__alpha = [10, 1, 0.1];
gs = sklearn.model_selection.GridSearchCV(pipe, grid, 'cv', 3);
fit(gs, X, y);
bp = gs.best_params_;
assert_istrue(isstruct(bp));
assert_istrue(isfield(bp, 'logisticregression__alpha'));
assert_istrue(gs.best_score_ > 0.9);
%=============================================================================
% cross_val_score returns one score per fold.
cvs = sklearn.model_selection.cross_val_score(sklearn.tree.DecisionTreeClassifier(), X, y, 'cv', 5);
assert_isequal(numel(cvs), 5);
assert_istrue(all(cvs >= 0 & cvs <= 1));
%=============================================================================
% clone returns an unfitted estimator.
c = sklearn.clone(pipe);
assert_isfalse(c.isfitted());
%=============================================================================
% Integer grids written as Nelson arrays reach scikit-learn as integers,
% including 1-element grids, lists of grids and validation_curve ranges.
Xg = (1:40)';
yg = double(Xg > 20);
knn = sklearn.neighbors.KNeighborsClassifier();
s = sklearn.model_selection.GridSearchCV(knn, struct('n_neighbors', [3 5]), 'cv', 2);
fit(s, Xg, yg);
assert_istrue(any(s.best_params_.n_neighbors == [3 5]));
pipe = sklearn.pipeline.make_pipeline(sklearn.neighbors.KNeighborsClassifier());
grids = {struct('kneighborsclassifier__n_neighbors', 3), ...
  struct('kneighborsclassifier__n_neighbors', [5 7])};
s = sklearn.model_selection.GridSearchCV(pipe, grids, 'cv', 2);
fit(s, Xg, yg);
assert_istrue(any(s.best_params_.kneighborsclassifier__n_neighbors == [3 5 7]));
r = sklearn.model_selection.RandomizedSearchCV(knn, struct('n_neighbors', [3 5]), 'n_iter', 2, 'cv', 2);
fit(r, Xg, yg);
assert_istrue(any(r.best_params_.n_neighbors == [3 5]));
[trainScores, testScores] = sklearn.model_selection.validation_curve(knn, Xg, yg, ...
  'param_name', 'n_neighbors', 'param_range', [3 5 7], 'cv', 2);
assert_isequal(size(testScores), [3 2]);
%=============================================================================
