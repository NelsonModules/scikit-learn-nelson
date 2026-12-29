%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function save(model, filename)
  % Persist a fitted estimator to disk (joblib if available, else pickle).
  %
  %   sklearn.save(model, 'model.joblib')
  narginchk(2, 2);
  if ~isa(model, 'sklearn.Estimator')
    error('sklearn:InvalidArgumentFirstArgumentSklearnEstimator', 'First argument must be a sklearn.Estimator.');
  end
  sklearn.internal.dispatch('save_file', model.PyObject, char(filename));
end
%=============================================================================
