%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function install(varargin)
  % Install (or upgrade) scikit-learn in Nelson's Python environment with pip.
  %
  %   sklearn.install()                 % installs scikit-learn
  %   sklearn.install('--upgrade')      % passes extra flags to pip
  executable = sklearn.internal.python_executable();
  extra = '';
  for k = 1:numel(varargin)
    extra = [extra, ' ', char(varargin{k})]; %#ok<AGROW>
  end
  cmd = ['"', executable, '" -m pip install scikit-learn', extra];
  disp(_('Installing scikit-learn (and dependencies) ...'));
  [status, msg] = system(cmd);
  if status ~= 0
    failMsg = [_('Automatic installation of scikit-learn failed.'), char(10), ...
      _('Install it manually with:'), char(10), ...
      '  ', cmd, char(10), ...
      _('(add --user if you lack write access, or activate the right virtual environment first).'), char(10), ...
      msg];
    error('sklearn:InstallFailed', '%s', failMsg);
  end
  disp(msg);
  disp(_('scikit-learn installed. Restart Nelson if it was already imported.'));
end
%=============================================================================
