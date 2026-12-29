%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function outs = call_out(functionPath, requestedOutputs, argsCell)
  % Return a cell of max(requestedOutputs, 1) converted outputs. Generated
  % function wrappers forward their own nargout so multi-output functions such as
  % train_test_split work (a nested [c{1:n}] = f() does not pass n as nargout).
  no = max(requestedOutputs, 1);
  args = sklearn.internal.args_topy(argsCell);
  res = sklearn.internal.dispatch('call_n', functionPath, args, int32(no));
  resCell = res.cell();
  outs = cell(1, no);
  for k = 1:no
    outs{k} = sklearn.internal.frompy(resCell{k});
  end
end
%=============================================================================
