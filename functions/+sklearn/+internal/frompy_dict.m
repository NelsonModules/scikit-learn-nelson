%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = frompy_dict(value)
  % py.dict -> Nelson struct (keys must be valid field names). A dict tagged
  % 'nelsonSparse' becomes a Nelson sparse matrix. Uses py.dict.struct() because
  % brace/get indexing on py.dict is not reliable across builds.
  raw = value.struct();
  fn = fieldnames(raw);
  if any(strcmp(fn, 'nelsonSparse'))
    ii = sklearn.internal.frompy(raw.i);
    jj = sklearn.internal.frompy(raw.j);
    vv = sklearn.internal.frompy(raw.v);
    m = sklearn.internal.frompy(raw.m);
    n = sklearn.internal.frompy(raw.n);
    if isempty(ii)
      out = sparse(m, n);
    else
      out = sparse(ii(:), jj(:), vv(:), m, n);
    end
    return
  end
  out = struct();
  for k = 1:numel(fn)
    out.(fn{k}) = sklearn.internal.frompy(raw.(fn{k}));
  end
end
%=============================================================================
