%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function model = load(filename)
  % Load an estimator previously saved with sklearn.save.
  %
  %   model = sklearn.load('model.joblib')
  narginchk(1, 1);
  obj = sklearn.internal.dispatch('load_file', char(filename));
  model = sklearn.Estimator(obj);
end
%=============================================================================
