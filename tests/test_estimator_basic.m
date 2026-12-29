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
% Basic estimator lifecycle: construct, fit, predict, attributes.
X = [1 2; 3 4; 5 6; 7 8];
y = [1; 2; 3; 4];
m = sklearn.linear_model.LinearRegression();
assert_istrue(isa(m, 'sklearn.Estimator'));
assert_isequal(m.ClassName, 'LinearRegression');
assert_isequal(m.Path, 'sklearn.linear_model.LinearRegression');
assert_isfalse(m.isfitted());
%=============================================================================
fit(m, X, y);
assert_istrue(m.isfitted());
yp = predict(m, [9 10]);
assert_isapprox(yp, 5, 1e-6);
%=============================================================================
% fitted attribute via dot access -> column vector
c = m.coef_;
assert_isequal(size(c), [2 1]);
assert_isapprox(c, [0.25; 0.25], 1e-6);
% chained indexing on the returned array
assert_isapprox(m.coef_(2), 0.25, 1e-6);
% scalar attribute
assert_isapprox(m.intercept_, 0.25, 1e-6);
%=============================================================================
% attributes() lists fitted names
a = attributes(m);
assert_istrue(any(a == "coef_"));
%=============================================================================
% get_params returns a struct
p = get_params(m);
assert_istrue(isstruct(p));
assert_istrue(isfield(p, 'fit_intercept'));
%=============================================================================
% dot assignment forwards to set_params
m.fit_intercept = false;
assert_isequal(get_params(m).fit_intercept, false);
%=============================================================================
% char does not error
s = char(m);
assert_istrue(ischar(s));
%=============================================================================
