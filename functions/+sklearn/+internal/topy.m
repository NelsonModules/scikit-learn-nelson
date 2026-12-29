%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = topy(value)
  % Convert one Nelson value for the Python bridge. Non-scalar numeric/logical
  % arrays are wrapped in a tagged struct with the size, since the buffer
  % protocol loses vector shape.
  if isa(value, 'sklearn.Estimator')
    out = value.PyObject;
    return
  end
  if isa(value, 'py.object') || startsWith(class(value), 'py.')
    out = value;
    return
  end
  if ischar(value)
    out = value;
    return
  end
  if isstring(value)
    if isscalar(value)
      out = char(value);
    else
      c = cell(1, numel(value));
      for k = 1:numel(value)
        c{k} = char(value(k));
      end
      out = c;
    end
    return
  end
  if iscell(value)
    c = cell(1, numel(value));
    for k = 1:numel(value)
      c{k} = sklearn.internal.topy(value{k});
    end
    out = c;
    return
  end
  if isstruct(value) && isscalar(value)
    out = struct();
    fn = fieldnames(value);
    for k = 1:numel(fn)
      out.(fn{k}) = sklearn.internal.topy(value.(fn{k}));
    end
    return
  end
  if issparse(value)
    % Nelson sparse -> tagged {i,j,v,m,n} (1-based) rebuilt as scipy.sparse.
    [ii, jj, vv] = find(value);
    [m, n] = size(value);
    out = struct('nelsonSparse', true, 'i', ii(:), 'j', jj(:), 'v', vv(:), 'm', m, 'n', n);
    return
  end
  if islogical(value) || isnumeric(value)
    if isscalar(value)
      out = value;
      return
    end
    % flatten column-major so a 1-D buffer round-trips regardless of numpy
    % stride handling
    flat = value(:).';
    out = struct('nelsonArray', 1, 'data', flat, 'shape', double(size(value)));
    return
  end
  % Fallback: hand it over untouched and let Python raise if unsupported.
  out = value;
end
%=============================================================================
