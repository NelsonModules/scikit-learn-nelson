%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function bytes = to_onnx(model, X)
  % Serialise a fitted estimator to ONNX bytes (requires the skl2onnx package).
  % X is a representative input used to infer the input type.
  narginchk(2, 2);
  args = sklearn.internal.args_topy({X});
  res = sklearn.internal.dispatch('to_onnx', model.PyObject, args);
  bytes = uint8(res);
end
%=============================================================================
