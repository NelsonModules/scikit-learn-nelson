%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function pf = kernel(fun)
  % Wrap a Nelson kernel @(X, Y) -> Gram matrix as a callable for a support
  % vector machine: sklearn.svm.SVC('kernel', sklearn.kernel(@myKernel)).
  % Called back by scikit-learn (n_jobs = 1 only); precomputed kernels are
  % faster for large problems (see the custom kernel help page).
  narginchk(1, 1);
  userKernel = fun;
  adapter = @(X, Y) userKernel(sklearn.internal.frompy(X), sklearn.internal.frompy(Y));
  pf = pyfunction(adapter);
end
%=============================================================================
