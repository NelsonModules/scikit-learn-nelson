%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function tf = isavailable()
  % Return true if scikit-learn is importable in the Python environment.
  try
    sklearn.internal.bridge();
    tf = true;
  catch
    tf = false;
  end
end
%=============================================================================
