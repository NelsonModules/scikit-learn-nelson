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
% info() returns a populated struct.
s = sklearn.info();
assert_istrue(isstruct(s));
assert_istrue(s.available);
assert_istrue(ischar(s.sklearn_version));
assert_istrue(s.n_estimators > 100);
assert_istrue(s.n_functions > 100);
%=============================================================================
% catalog() lists wrappers and filters correctly.
allNames = sklearn.catalog();
assert_istrue(isstring(allNames));
assert_istrue(numel(allNames) > 200);
%=============================================================================
forest = sklearn.catalog('Forest');
assert_istrue(any(forest == "sklearn.ensemble.RandomForestClassifier"));
%=============================================================================
est = sklearn.catalog('', 'estimators');
fun = sklearn.catalog('', 'functions');
assert_istrue(any(est == "sklearn.linear_model.Ridge"));
assert_istrue(any(fun == "sklearn.metrics.accuracy_score"));
assert_isfalse(any(est == "sklearn.metrics.accuracy_score"));
%=============================================================================
% The generated wrappers contain only scikit-learn objects (no re-exported
% third-party helpers such as lru_cache).
assert_isfalse(any(contains(fun, "lru_cache")));
assert_isfalse(any(contains(fun, "namedtuple")));
%=============================================================================
% modules() lists the available submodules.
mods = sklearn.modules();
assert_istrue(isstring(mods));
assert_istrue(any(mods == "svm"));
assert_istrue(any(mods == "linear_model"));
%=============================================================================
% version() and call() work directly.
v = sklearn.version();
assert_istrue(ischar(v));
assert_istrue(~isempty(v));
acc = sklearn.call('sklearn.metrics.accuracy_score', [1; 0; 1], [1; 0; 1]);
assert_isapprox(acc, 1, 1e-12);
%=============================================================================
% docstring returns the scikit-learn docstring text.
s = sklearn.docstring('sklearn.svm.SVC');
assert_istrue(ischar(s));
assert_istrue(contains(string(s), "Vector"));
%=============================================================================
% catalog matches the leaf name, not the full path.
r = sklearn.catalog('roc');
assert_istrue(any(r == "sklearn.metrics.roc_curve"));
assert_istrue(any(r == "sklearn.metrics.roc_auc_score"));
% leaf matching keeps the result small (no gaussian_process.kernels.* flood)
assert_istrue(numel(r) < 8);
%=============================================================================
% Loading the toolbox does not shadow the builtin save / load.
x = magic(4);
fname = [tempdir(), 'nelson_sklearn_builtin_saveload.mat'];
save(fname, 'x');
clear('x');
load(fname);
assert_isequal(x, magic(4));
rmfile(fname);
%=============================================================================
