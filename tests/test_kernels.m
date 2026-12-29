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
% Gaussian-process kernels are constructible objects.
k = sklearn.gaussian_process.kernels.RBF('length_scale', 1.5);
assert_istrue(isa(k, 'sklearn.Estimator'));
assert_isequal(k.ClassName, 'RBF');
%=============================================================================
% Kernels compose with * and +.
prod = sklearn.gaussian_process.kernels.ConstantKernel('constant_value', 2.0) * k;
assert_istrue(isa(prod, 'sklearn.Estimator'));
sum2 = k + sklearn.gaussian_process.kernels.WhiteKernel();
assert_istrue(isa(sum2, 'sklearn.Estimator'));
%=============================================================================
% Kernels support exponentiation with ^ (and .^).
powK = sklearn.gaussian_process.kernels.RBF(1.0) ^ 2;
assert_istrue(isa(powK, 'sklearn.Estimator'));
powK2 = sklearn.gaussian_process.kernels.RBF(1.0) .^ 2;
assert_istrue(isa(powK2, 'sklearn.Estimator'));
%=============================================================================
% A composed kernel can be handed to a Gaussian-process regressor.
gpr = sklearn.gaussian_process.GaussianProcessRegressor('kernel', prod, 'random_state', 0);
X = (1:10)';
y = sin(X);
fit(gpr, X, y);
yp = predict(gpr, [2.5; 7.5]);
assert_isequal(size(yp), [2 1]);
assert_istrue(gpr.isfitted());
%=============================================================================
