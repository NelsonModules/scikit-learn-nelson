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
  % Install (or upgrade) scikit-learn, its dependencies and pandas with pip.
  %
  %   sklearn.install()                 % installs scikit-learn
  %   sklearn.install('--upgrade')      % passes extra flags to pip
  %
  % pip installs into the Python environment when it can. When it cannot (Python
  % under Program Files, system Python on Linux or macOS), the packages go to a
  % folder of your own, and no administrator rights are needed.
  executable = sklearn.internal.python_executable();
  flags = {};
  for k = 1:numel(varargin)
    flags{end + 1} = char(varargin{k}); %#ok<AGROW>
  end

  sklearn.internal.check_pip(executable);

  [folder, isLocal] = sklearn.internal.user_packages();
  firstMessage = '';
  if ~isLocal
    disp(_('Installing scikit-learn (and dependencies) ...'));
    cmd = ['"', executable, '" -m pip install scikit-learn pandas', joinFlags(flags)];
    [status, firstMessage] = system(cmd);
    if status == 0 && sklearn.internal.importable(executable, '')
      disp(firstMessage);
      disp(_('scikit-learn installed. Restart Nelson if it was already imported.'));
      return
    end
  end

  if isLocal
    if isempty(flags) && sklearn.internal.importable(executable, folder)
      disp([_('scikit-learn is already installed in: '), folder]);
      return
    end
    % Replacing libraries that are in use would leave the folder half deleted.
    if librariesLoaded()
      error('sklearn:RestartRequired', '%s', ...
        _('scikit-learn is in use. Restart Nelson, then run this command before using the toolbox.'));
    end
  end

  disp(_('Installing scikit-learn into your own folder (this can take a few minutes) ...'));
  disp(['  ', folder]);
  % --user cannot be combined with --target; --upgrade replaces what is there.
  flags = flags(~strcmp(flags, '--user'));
  if ~any(strcmp(flags, '--upgrade'))
    flags{end + 1} = '--upgrade';
  end
  cmd = ['"', executable, '" -m pip install --target "', folder, '" scikit-learn pandas', joinFlags(flags)];
  [status, msg] = system(cmd);
  if status ~= 0 || ~sklearn.internal.importable(executable, folder)
    error('sklearn:InstallFailed', '%s', [_('Automatic installation of scikit-learn failed.'), char(10), ...
      _('Install it manually with:'), char(10), ...
      '  ', cmd, char(10), ...
      firstMessage, msg]);
  end
  disp(msg);
  disp(_('scikit-learn installed. Restart Nelson if it was already imported.'));
end
%=============================================================================
function tf = librariesLoaded()
  % True when this session has already imported the compiled libraries.
  tf = false;
  try
    tf = logical(pyrun("import sys as __s__; __v__ = any(n in __s__.modules for n in ('numpy', 'scipy', 'sklearn'))", "__v__"));
  catch
  end
end
%=============================================================================
function text = joinFlags(flags)
  text = '';
  for k = 1:numel(flags)
    text = [text, ' ', flags{k}]; %#ok<AGROW>
  end
end
%=============================================================================
