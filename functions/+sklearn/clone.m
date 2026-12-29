%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function c = clone(model)
  % Return an unfitted clone of an estimator (sklearn.base.clone).
  narginchk(1, 1);
  if ~isa(model, 'sklearn.Estimator')
    error('sklearn:InvalidArgumentArgumentSklearnEstimator', 'Argument must be a sklearn.Estimator.');
  end
  obj = sklearn.internal.dispatch('clone', model.PyObject);
  c = sklearn.Estimator(obj);
end
%=============================================================================
