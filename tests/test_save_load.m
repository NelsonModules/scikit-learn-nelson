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
X = [1 2; 3 4; 5 6; 7 8];
y = [1; 2; 3; 4];
m = sklearn.linear_model.LinearRegression();
fit(m, X, y);
ref = predict(m, [9 10]);
%=============================================================================
% sklearn.save / sklearn.load round-trip.
fname = [tempdir(), 'nelson_sklearn_model.joblib'];
sklearn.save(m, fname);
assert_istrue(isfile(fname));
m2 = sklearn.load(fname);
assert_istrue(isa(m2, 'sklearn.Estimator'));
assert_isapprox(predict(m2, [9 10]), ref, 1e-9);
rmfile(fname);
%=============================================================================
% Native Nelson save/load via the classdef persistence hooks.
matfile = [tempdir(), 'nelson_sklearn_model.nh5'];
save(matfile, 'm');
clear('m');
load(matfile);
assert_istrue(isa(m, 'sklearn.Estimator'));
assert_isapprox(predict(m, [9 10]), ref, 1e-9);
rmfile(matfile);
%=============================================================================
