%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function varargout = call(functionPath, varargin)
  % Call a scikit-learn module-level function by its dotted path and return the
  % result(s) converted to Nelson values. Supports multiple outputs (tuples are
  % spread, e.g. train_test_split, make_blobs).
  %
  %   acc = sklearn.call('sklearn.metrics.accuracy_score', ytrue, ypred)
  %   [Xtr, Xte, ytr, yte] = sklearn.call('sklearn.model_selection.train_test_split', X, y, 'test_size', 0.3)
  narginchk(1, inf);
  args = sklearn.internal.args_topy(varargin);
  no = max(nargout, 1);
  res = sklearn.internal.dispatch('call_n', functionPath, args, int32(no));
  resCell = res.cell();
  varargout = cell(1, no);
  for k = 1:no
    varargout{k} = sklearn.internal.frompy(resCell{k});
  end
end
%=============================================================================
