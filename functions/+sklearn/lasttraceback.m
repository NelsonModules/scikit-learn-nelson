%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function s = lasttraceback()
  % Full Python traceback of the last sklearn error (the visible message keeps
  % only its last line).
  s = sklearn.internal.lasterror();
end
%=============================================================================
