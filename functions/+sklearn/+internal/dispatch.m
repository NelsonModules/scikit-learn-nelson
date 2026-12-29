%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function res = dispatch(op, varargin)
  % Route every bridge request through the Python route(spec) entry point with a
  % single container argument {op, arg1, ...}. This surfaces the real Python
  % error: a multi-argument call that raises is otherwise retried by the engine
  % with a string promoted to a keyword. Returns the raw Python result.
  b = sklearn.internal.bridge();
  spec = [{op}, varargin];
  try
    res = b.route(spec);
  catch ex
    sklearn.internal.raise_py(ex);
  end
end
%=============================================================================
