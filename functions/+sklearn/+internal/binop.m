%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function r = binop(opName, a, b)
  % Apply a Python binary operator to two operands (Estimator/kernel objects or
  % numbers) and wrap the result. Used to compose kernels with * + ^.
  pa = sklearn.internal.topy(a);
  pb = sklearn.internal.topy(b);
  res = sklearn.internal.dispatch('binop', opName, pa, pb);
  r = sklearn.internal.frompy(res);
end
%=============================================================================
