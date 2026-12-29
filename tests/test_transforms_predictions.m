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
n = size(X, 1);
%=============================================================================
% predict_proba: n-by-n_classes, rows sum to 1.
clf = sklearn.linear_model.LogisticRegression('max_iter', 1000);
fit(clf, X, y);
proba = predict_proba(clf, X);
assert_isequal(size(proba), [n, 3]);
assert_isapprox(sum(proba, 2), ones(n, 1), 1e-6);
%=============================================================================
% decision_function: n-by-n_classes for a multiclass problem.
scores = decision_function(clf, X);
assert_isequal(size(scores, 1), n);
assert_isequal(size(scores, 2), 3);
%=============================================================================
% predict_log_proba: same shape as predict_proba.
logp = predict_log_proba(clf, X);
assert_isequal(size(logp), [n, 3]);
%=============================================================================
% StandardScaler round-trip: inverse_transform recovers the input.
scaler = sklearn.preprocessing.StandardScaler();
Z = fit_transform(scaler, X);
assert_isequal(size(Z), size(X));
Xback = inverse_transform(scaler, Z);
assert_isapprox(Xback, X, 1e-9);
%=============================================================================
% get_feature_names_out returns one name per feature (a string array).
names = get_feature_names_out(scaler);
assert_istrue(isstring(names));
assert_isequal(numel(names), size(X, 2));
%=============================================================================
% partial_fit trains incrementally and mutates the estimator in place.
sgd = sklearn.linear_model.SGDClassifier('random_state', 0);
partial_fit(sgd, X, y, 'classes', [0 1 2]);
assert_istrue(sgd.isfitted());
yp = predict(sgd, X);
assert_isequal(numel(yp), n);
%=============================================================================
% fit_predict returns cluster labels as a column vector.
km = sklearn.cluster.KMeans('n_clusters', 3, 'n_init', 10, 'random_state', 0);
labels = fit_predict(km, X);
assert_isequal(size(labels), [n, 1]);
assert_isequal(numel(unique(labels)), 3);
%=============================================================================
% score_samples returns one score per sample (column vector).
iso = sklearn.ensemble.IsolationForest('random_state', 0);
fit(iso, X);
s = score_samples(iso, X);
assert_isequal(size(s), [n, 1]);
%=============================================================================
% invoke() can call any estimator method by name.
yp2 = invoke(clf, 'predict', X);
assert_isequal(yp2, predict(clf, X));
%=============================================================================
% capture() returns the printed text of a report-style function.
report = sklearn.capture('sklearn.metrics.classification_report', y, predict(clf, X));
assert_istrue(ischar(report) || isstring(report));
assert_istrue(contains(string(report), "precision"));
%=============================================================================
