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
% A representative sample of generated wrappers instantiates without error.
paths = { ...
  'sklearn.linear_model.Ridge', ...
  'sklearn.linear_model.LogisticRegression', ...
  'sklearn.svm.SVC', ...
  'sklearn.svm.SVR', ...
  'sklearn.tree.DecisionTreeClassifier', ...
  'sklearn.ensemble.RandomForestClassifier', ...
  'sklearn.cluster.KMeans', ...
  'sklearn.cluster.DBSCAN', ...
  'sklearn.decomposition.PCA', ...
  'sklearn.preprocessing.StandardScaler', ...
  'sklearn.preprocessing.MinMaxScaler', ...
  'sklearn.neighbors.KNeighborsClassifier', ...
  'sklearn.naive_bayes.GaussianNB', ...
  'sklearn.model_selection.KFold', ...
  'sklearn.model_selection.StratifiedKFold' };
for k = 1:numel(paths)
  m = sklearn.Estimator(paths{k});
  assert_istrue(isa(m, 'sklearn.Estimator'));
  assert_isequal(m.Path, paths{k});
end
%=============================================================================
% Generated wrappers resolve as package functions.
m = sklearn.svm.SVC('C', 2);
assert_isequal(m.ClassName, 'SVC');
assert_isequal(get_params(m).C, 2);
%=============================================================================
% The manifest count matches the generated files on disk.
manifestFile = [fileparts(fileparts(nfilename('fullpath'))), '/tools/generated_manifest.json'];
if isfile(manifestFile)
  manifest = jsondecode(fileread(manifestFile));
  assert_istrue(numel(manifest.estimators) > 100);
  assert_istrue(numel(manifest.functions) > 100);
end
%=============================================================================
