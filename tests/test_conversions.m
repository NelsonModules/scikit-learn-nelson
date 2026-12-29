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
% A returned 2-D array keeps its shape (not transposed).
km = sklearn.cluster.KMeans('n_clusters', 2, 'n_init', 10, 'random_state', 0);
X = [1 2; 1 4; 1 0; 10 2; 10 4; 10 0];
fit(km, X);
C = km.cluster_centers_;
assert_isequal(size(C), [2 2]);
%=============================================================================
% labels_ is an integer-valued column vector.
L = km.labels_;
assert_isequal(size(L), [6 1]);
assert_isequal(sort(unique(L)), [0; 1]);
%=============================================================================
% Integer hyper-parameters are coerced (2.0 accepted as int).
k2 = sklearn.cluster.KMeans('n_clusters', 3, 'n_init', 10, 'random_state', 0);
fit(k2, X);
assert_isequal(size(k2.cluster_centers_, 1), 3);
%=============================================================================
% None round-trips to [].
lr = sklearn.linear_model.LinearRegression();
assert_isequal(get_params(lr).n_jobs, []);
%=============================================================================
% A metric returns a scalar double.
acc = sklearn.metrics.accuracy_score([1;0;1;1], [1;0;0;1]);
assert_isapprox(acc, 0.75, 1e-12);
%=============================================================================
% Confusion matrix keeps its 2-D shape.
cm = sklearn.metrics.confusion_matrix([0;0;1;1], [0;1;1;1]);
assert_isequal(size(cm), [2 2]);
assert_isequal(cm, [1 1; 0 2]);
%=============================================================================
% train_test_split spreads four outputs.
[Xtr, Xte, ytr, yte] = sklearn.model_selection.train_test_split(X, [0;0;0;1;1;1], 'test_size', 0.5, 'random_state', 0);
assert_isequal(size(Xtr, 1), 3);
assert_isequal(size(Xte, 1), 3);
assert_isequal(numel(ytr), 3);
assert_isequal(numel(yte), 3);
%=============================================================================
% A splitter returns 1-based index sets.
kf = sklearn.model_selection.KFold('n_splits', 3);
sp = split(kf, X);
assert_isequal(numel(sp), 3);
allIdx = sort([sp(1).test; sp(2).test; sp(3).test]);
assert_isequal(allIdx, (1:6)');
assert_istrue(min(allIdx) >= 1);
%=============================================================================
% A single requested output takes the first value of a multi-value return.
Xblobs = sklearn.datasets.make_blobs('n_samples', 30, 'centers', 2, 'random_state', 0);
assert_istrue(isnumeric(Xblobs));
assert_isequal(size(Xblobs, 1), 30);
[Xb, yb] = sklearn.datasets.make_blobs('n_samples', 30, 'centers', 2, 'random_state', 0);
assert_isequal(size(Xb, 1), 30);
assert_isequal(numel(yb), 30);
%=============================================================================
% N-D (>2D) arrays round-trip with their shape.
a3 = pyrun("import numpy as np; a3 = np.arange(24.0).reshape(2,3,4)", "a3");
r3 = sklearn.internal.frompy(a3);
assert_isequal(size(r3), [2 3 4]);
assert_isequal(r3(1, 2, 3), 6);
%=============================================================================
% A list of class names comes back as a string array.
d = sklearn.datasets.load_iris();
names = string(d.target_names);
assert_isequal(numel(names), 3);
assert_istrue(any(names == "setosa"));
%=============================================================================
% A double 1 follows the type of the parameter default: max_features=1.0 keeps
% all features and max_df=1.0 keeps every word; int32(1) stays an integer.
[Xr, yr] = sklearn.datasets.make_regression('n_samples', 40, 'n_features', 10, 'random_state', 0);
rf = sklearn.ensemble.RandomForestRegressor('n_estimators', 2, 'max_features', 1.0, 'random_state', 0);
fit(rf, Xr, yr);
trees = rf.estimators_;
assert_isequal(trees{1}.max_features_, 10);
set_params(rf, 'max_features', int32(1));
fit(rf, Xr, yr);
trees = rf.estimators_;
assert_isequal(trees{1}.max_features_, 1);
rf.max_features = 1.0;
fit(rf, Xr, yr);
trees = rf.estimators_;
assert_isequal(trees{1}.max_features_, 10);
pipe = sklearn.pipeline.make_pipeline(sklearn.ensemble.RandomForestRegressor('n_estimators', 2));
set_params(pipe, 'randomforestregressor__max_features', 1.0);
fit(pipe, Xr, yr);
p = get_params(pipe);
assert_isequal(p.randomforestregressor__max_features, 1);
step = pipe.named_steps;
trees = step.randomforestregressor.estimators_;
assert_isequal(trees{1}.max_features_, 10);
cv = sklearn.feature_extraction.text.CountVectorizer('max_df', 1.0);
fit(cv, ["aa bb"; "bb cc"; "bb dd"]);
words = get_feature_names_out(cv);
assert_istrue(any(words == "bb"));
%=============================================================================
% A scalar X is one sample with one feature.
ridge = sklearn.linear_model.Ridge('alpha', 0);
fit(ridge, [1; 2; 3], [2; 4; 6]);
assert_isapprox(predict(ridge, 4), 8, 1e-9);
%=============================================================================
