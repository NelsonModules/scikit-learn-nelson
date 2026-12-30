%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function check_pip(executable)
  % Raise sklearn:PipNotFound, with advice for this system, when pip is missing.
  [status, ~] = system(['"', executable, '" -m pip --version']);
  if status == 0
    return
  end
  if ispc()
    advice = [_('Install Python from https://www.python.org (pip is included), then select it from Nelson with:'), char(10), ...
      '  pyenv(''Version'', ''<path to the python executable>'')'];
  elseif ismac()
    advice = [_('Install Python from https://www.python.org or with Homebrew, then select it from Nelson with:'), char(10), ...
      '  pyenv(''Version'', ''<path to the python executable>'')'];
  else
    advice = _('Install pip with your package manager (on Debian or Ubuntu: sudo apt install python3-pip).');
  end
  error('sklearn:PipNotFound', '%s', [_('scikit-learn cannot be installed: this Python has no pip.'), char(10), ...
    '  ', executable, char(10), advice]);
end
%=============================================================================
