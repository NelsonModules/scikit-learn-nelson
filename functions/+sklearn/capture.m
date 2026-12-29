%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function txt = capture(functionPath, varargin)
  % Call a scikit-learn function that prints to stdout (e.g.
  % classification_report with output_dict=false) and return the printed text.
  narginchk(1, inf);
  args = sklearn.internal.args_topy(varargin);
  res = sklearn.internal.dispatch('capture_print', functionPath, args);
  txt = sklearn.internal.frompy(res);
  if ~(ischar(txt) || isstring(txt))
    txt = char(res);
  end
end
%=============================================================================
