%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function T = crossvalidate(estimator, X, y, varargin)
  % cross_validate as a Nelson table (one row per fold, one column per metric
  % and timing). Extra name/value pairs go to cross_validate.
  narginchk(3, inf);
  res = sklearn.model_selection.cross_validate(estimator, X, y, varargin{:});
  fn = fieldnames(res);
  cols = cell(1, numel(fn));
  for k = 1:numel(fn)
    cols{k} = res.(fn{k})(:);
  end
  T = table(cols{:}, 'VariableNames', fn);
end
%=============================================================================
