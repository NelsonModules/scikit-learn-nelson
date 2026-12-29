%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function set_config(varargin)
  % Set global scikit-learn configuration, e.g. set_config('display', 'diagram').
  sklearn.call('sklearn.set_config', varargin{:});
end
%=============================================================================
