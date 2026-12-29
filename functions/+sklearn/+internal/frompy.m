%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = frompy(value)
  % Convert a value from the Python bridge into a Nelson value: vectors become
  % columns, dict -> struct, list of strings -> string array, None -> [],
  % estimators -> sklearn.Estimator.
  cls = class(value);
  if ~startsWith(cls, 'py.')
    % Already a native Nelson value (auto-converted scalar).
    out = value;
    return
  end
  switch cls
    case 'py.NoneType'
      out = [];
    case 'py.bool'
      out = value.logical();
    case 'py.int'
      out = value.double();
    case 'py.float'
      out = value.double();
    case 'py.str'
      out = char(value);
    case 'py.bytes'
      out = uint8(value);
    case 'py.bytearray'
      out = uint8(value);
    case 'py.dict'
      out = sklearn.internal.frompy_dict(value);
    case {'py.list', 'py.tuple'}
      out = sklearn.internal.frompy_list(value);
    case {'py.DataFrame', 'py.Series'}
      out = table(value);
    case {'py.memoryview', 'py.array.array'}
      % a Nelson array returned by a pyfunction callback comes back as a buffer
      out = double(value);
    otherwise
      if startsWith(cls, 'py.numpy.ndarray')
        out = sklearn.internal.frompy_ndarray(value);
      elseif startsWith(cls, 'py.numpy.')
        % numpy scalar
        out = value.double();
      elseif sklearn.internal.is_py_estimator(value)
        out = sklearn.Estimator(value);
      else
        % Unknown Python object: hand back the raw handle.
        out = value;
      end
  end
end
%=============================================================================
