%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function args = args_topy(argsCell)
  % Convert a cell of Nelson arguments into a cell (-> Python list) ready for
  % the bridge. Empty input yields an empty cell.
  n = numel(argsCell);
  args = cell(1, n);
  for k = 1:n
    args{k} = sklearn.internal.topy(argsCell{k});
  end
end
%=============================================================================
