%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = is_py_estimator(value)
  % True if the Python object is a scikit-learn estimator instance.
  out = logical(sklearn.internal.dispatch('is_estimator', value));
end
%=============================================================================
