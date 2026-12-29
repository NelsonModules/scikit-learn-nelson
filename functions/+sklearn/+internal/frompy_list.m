%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = frompy_list(value)
  % py.list / py.tuple -> string array (all scalar strings), double column
  % (all numeric/logical scalars), or a cell column otherwise.
  items = value.cell();
  n = numel(items);
  if n == 0
    out = {};
    return
  end
  converted = cell(1, n);
  allStr = true;
  allNum = true;
  for k = 1:n
    e = sklearn.internal.frompy(items{k});
    converted{k} = e;
    if ~(ischar(e) || (isstring(e) && isscalar(e)))
      allStr = false;
    end
    if ~((isnumeric(e) || islogical(e)) && isscalar(e))
      allNum = false;
    end
  end
  if allStr
    out = strings(n, 1);
    for k = 1:n
      out(k) = string(converted{k});
    end
  elseif allNum
    out = zeros(n, 1);
    for k = 1:n
      out(k) = double(converted{k});
    end
  else
    out = converted(:);
  end
end
%=============================================================================
