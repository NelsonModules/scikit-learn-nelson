%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function raise_py(ex)
  % Re-raise a Python exception surfaced by the engine as a clean Nelson error.
  full = string(ex.message);
  sklearn.internal.lasterror(char(full));
  lines = splitlines(full);
  lines(strlength(strtrim(lines)) == 0) = [];
  if ~isempty(lines)
    msg = char(strtrim(lines(end)));
  else
    msg = char(full);
  end
  if contains(full, 'NotFittedError')
    id = 'sklearn:NotFitted';
  elseif contains(full, 'InvalidParameterError')
    id = 'sklearn:InvalidParameter';
  elseif contains(full, 'NotImplementedError')
    id = 'sklearn:NotImplemented';
  elseif contains(full, 'ConvergenceError') || contains(full, 'ConvergenceWarning')
    id = 'sklearn:Convergence';
  elseif contains(full, 'MemoryError')
    id = 'sklearn:OutOfMemory';
  else
    id = 'sklearn:PythonError';
  end
  error(id, '%s', msg);
end
%=============================================================================
