%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function s = docstring(path)
  % Return the scikit-learn docstring of an estimator or function.
  %
  %   s = sklearn.docstring('sklearn.svm.SVC')
  %   s = sklearn.docstring('sklearn.metrics.roc_curve')
  narginchk(1, 1);
  res = sklearn.internal.dispatch('doc', char(path));
  s = char(sklearn.internal.frompy(res));
end
%=============================================================================
