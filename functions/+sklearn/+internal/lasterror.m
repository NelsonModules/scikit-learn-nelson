%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = lasterror(value)
  % Store/retrieve the last full Python traceback surfaced by the bridge.
  persistent stored
  if nargin > 0
    stored = value;
  end
  if isempty(stored)
    out = '';
  else
    out = stored;
  end
end
%=============================================================================
