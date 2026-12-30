%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function [folder, installed] = user_packages()
  % Per-user folder that receives scikit-learn when the Python environment
  % cannot be written to. There is one folder per Python version, because the
  % compiled libraries of one version do not load in another.
  version = '';
  try
    e = pyenv();
    version = char(e.Version);
  catch
  end
  folder = [prefdir(), '/sklearn-python/', version];
  installed = isfile([folder, '/sklearn/__init__.py']);
end
%=============================================================================
