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
% Reading a fitted attribute before fitting raises a clear error.
m = sklearn.linear_model.LinearRegression();
msg = '';
try
  c = m.coef_;
catch ex
  msg = ex.identifier;
end
assert_istrue(startsWith(msg, 'sklearn:UnknownAttribute'));
%=============================================================================
% A Python-side error is surfaced as sklearn:PythonError with a short message.
m2 = sklearn.linear_model.LinearRegression();
fit(m2, [1 2; 3 4], [1; 2]);
id = '';
try
  predict(m2, [1 2 3]);   % wrong number of features
catch ex
  id = ex.identifier;
end
assert_istrue(startsWith(id, 'sklearn:PythonError'));
%=============================================================================
% An unknown estimator path raises a Python error, not a crash.
id2 = '';
try
  bad = sklearn.Estimator('sklearn.linear_model.DoesNotExist');
catch ex
  id2 = ex.identifier;
end
assert_istrue(startsWith(id2, 'sklearn:PythonError'));
%=============================================================================
%=============================================================================
% NotFittedError maps to sklearn:NotFitted.
mnf = sklearn.linear_model.LinearRegression();
idnf = '';
try
  predict(mnf, [1 2; 3 4]);
catch ex
  idnf = ex.identifier;
end
assert_istrue(startsWith(idnf, 'sklearn:NotFitted'));
%=============================================================================
% InvalidParameterError maps to sklearn:InvalidParameter.
idip = '';
try
  km = sklearn.cluster.KMeans('n_clusters', -1);
  fit(km, [1 2; 3 4; 5 6]);
catch ex
  idip = ex.identifier;
end
assert_istrue(startsWith(idip, 'sklearn:InvalidParameter'));
%=============================================================================
%=============================================================================
% The full Python traceback is kept for inspection.
mtb = sklearn.linear_model.LinearRegression();
fit(mtb, [1 2; 3 4], [1; 2]);
try
  predict(mtb, [1 2 3]);
catch
end
tb = sklearn.lasttraceback();
assert_istrue(contains(string(tb), "Traceback") || contains(string(tb), "ValueError"));
%=============================================================================
