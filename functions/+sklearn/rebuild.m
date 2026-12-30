%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function rebuild()
  % Regenerate the wrappers against the scikit-learn currently installed in the
  % Python environment. Use it after upgrading scikit-learn, or on a distributed
  % package whose wrappers were generated for another version.
  moduleRoot = fileparts(fileparts(fileparts(nfilename('fullpath'))));
  genScript = [moduleRoot, '/tools/generate.py'];
  executable = sklearn.internal.python_executable();
  cmd = ['"', executable, '" "', genScript, '"'];
  [userDir, isLocal] = sklearn.internal.user_packages();
  if isLocal
    cmd = [cmd, ' --site "', userDir, '"'];
  end
  disp(_('Regenerating scikit-learn wrappers ...'));
  [status, msg] = system(cmd);
  if status ~= 0
    error('sklearn:RebuildFailed', '%s%s%s', char(10), _('Failed to regenerate the wrappers. Is scikit-learn installed?'), msg);
  end
  fprintf('%s', msg);
  sklearn.internal.manifest(true);   % refresh the cached manifest
  disp(_('Wrappers regenerated. Run "clear classes" to pick up new estimators.'));
end
%=============================================================================
