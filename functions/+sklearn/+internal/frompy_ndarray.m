%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function out = frompy_ndarray(value)
  % numpy ndarray -> Nelson. The bridge already returns 1-D arrays as an Nx1
  % column, Fortran-ordered, so one method conversion is enough (bool -> logical,
  % else double). Method form only: the builtin double(...) followed by the
  % py-object method .double() misdispatches in a dotReference call tree on some
  % Nelson builds.
  if char(value.dtype.kind) == 'b'
    out = value.logical();
  else
    out = value.double();
  end
end
%=============================================================================
