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
% scorer + GridSearchCV + cvtable: a sorted results table.
sc = sklearn.scorer('sklearn.metrics.f1_score', 'average', 'macro');
grid = struct();
grid.C = [0.1, 1, 10];
gs = sklearn.model_selection.GridSearchCV(sklearn.svm.SVC(), grid, 'cv', 3, 'scoring', sc);
fit(gs, X, y);
T = sklearn.cvtable(gs);
assert_istrue(istable(T));
assert_isequal(size(T, 1), 3);
assert_istrue(any(strcmp(T.Properties.VariableNames, 'rank_test_score')));
assert_isequal(double(T.rank_test_score(1)), 1);
%=============================================================================
% crossvalidate: one row per fold.
CV = sklearn.crossvalidate(sklearn.tree.DecisionTreeClassifier(), X, y, 'cv', 5);
assert_istrue(istable(CV));
assert_isequal(size(CV, 1), 5);
assert_istrue(any(strcmp(CV.Properties.VariableNames, 'test_score')));
%=============================================================================
% learningcurve: a table with the expected columns.
LC = sklearn.learningcurve(sklearn.linear_model.LogisticRegression('max_iter', 500), ...
  X, y, 'cv', 5, 'shuffle', true, 'random_state', 0);
assert_istrue(istable(LC));
assert_isequal(LC.Properties.VariableNames, {'train_size', 'train_mean', 'train_std', 'val_mean', 'val_std'});
%=============================================================================
% summary and doctor run without error and print something.
out = evalc('sklearn.summary(gs)');
assert_istrue(~isempty(out));
out = evalc('sklearn.doctor()');
assert_istrue(contains(string(out), "scikit-learn"));
%=============================================================================
% set_config / get_config round-trip.
sklearn.set_config('display', 'diagram');
assert_isequal(sklearn.get_config().display, 'diagram');
sklearn.set_config('display', 'text');
%=============================================================================
% load_iris('as_frame', true) returns feature columns as a table.
df = sklearn.datasets.load_iris('as_frame', true);
assert_istrue(istable(df.data));
assert_isequal(size(df.data, 2), 4);
%=============================================================================
% to_onnx returns bytes when skl2onnx is available (skipped otherwise).
m = sklearn.linear_model.LogisticRegression('max_iter', 500);
fit(m, [1 2; 3 4; 5 6; 7 8], [0; 1; 0; 1]);
try
  b = sklearn.to_onnx(m, [1 2]);
  assert_istrue(numel(b) > 0);
catch ex
  assert_istrue(contains(lower(string(ex.message)), "onnx"));
end
%=============================================================================
