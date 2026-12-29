%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
addpath([fileparts(nfilename('fullpath')), '/../functions']);
if isdir([modulepath('sklearn'), '/locale'])
  [status, message] = i18nHelpers('register', 'sklearn', modulepath('sklearn'));
  if ~status
    warning(message);
  end
end
%=============================================================================
