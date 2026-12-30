%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
MODULE_NAME = 'sklearn';
%=============================================================================
if ismodule(MODULE_NAME)
  error(sprintf(_('Module ''%s'' already loaded.'), MODULE_NAME));
end
%=============================================================================
fprintf(_('Building ''%s'' dependencies.\n'), MODULE_NAME);
nmm_build_dependencies(fileparts(nfilename('fullpath')));
%=============================================================================
% Generate the estimator/function wrappers and their help from the installed
% scikit-learn. The wrappers are generated (not versioned) so they always match
% the scikit-learn actually installed in the Python environment.
MODULE_DIR = fileparts(nfilename('fullpath'));
GENERATE_SCRIPT = [MODULE_DIR, '/tools/generate.py'];
PY_EXE = '';
try
  PY_ENV = pyenv();
  PY_EXE = char(PY_ENV.Executable);
catch
end
if isempty(PY_EXE) || ~isfile(PY_EXE)
  error('sklearn:PythonNotFound', '%s', [_('Python was not found.'), char(10), ...
    _('Install Python 3.10 or later, then select it from Nelson with:'), char(10), ...
    '  pyenv(''Version'', ''<path to the python executable>'')', char(10), ...
    _('Then build the toolbox again.')]);
end
% Ensure the required Python packages are present. scikit-learn pulls in numpy,
% scipy and joblib, so a single check/install covers every dependency used by
% the toolbox. Missing scikit-learn is installed automatically with pip.
fprintf(_('Checking Python dependencies for ''%s''.\n'), MODULE_NAME);
addpath([MODULE_DIR, '/functions']);
[USER_DIR, IS_LOCAL] = sklearn.internal.user_packages();
if ~IS_LOCAL
  USER_DIR = '';
end
if ~sklearn.internal.importable(PY_EXE, USER_DIR)
  fprintf(_('scikit-learn not found in the Python environment; installing it with pip ...\n'));
  sklearn.install();
  [USER_DIR, IS_LOCAL] = sklearn.internal.user_packages();
  if ~IS_LOCAL
    USER_DIR = '';
  end
end
rmpath([MODULE_DIR, '/functions']);
%=============================================================================
% Generate the wrappers.
fprintf(_('Generating ''%s'' wrappers from scikit-learn.\n'), MODULE_NAME);
GENERATE_CMD = ['"', PY_EXE, '" "', GENERATE_SCRIPT, '"'];
if ~isempty(USER_DIR)
  GENERATE_CMD = [GENERATE_CMD, ' --site "', USER_DIR, '"'];
end
[GENERATE_STATUS, GENERATE_MSG] = system(GENERATE_CMD);
if GENERATE_STATUS ~= 0
  error('sklearn:BuildFailed', ['%s', char(10), '%s'], ...
    _('Failed to generate the scikit-learn wrappers.'), GENERATE_MSG);
end
fprintf('%s', GENERATE_MSG);
clear('MODULE_DIR', 'GENERATE_SCRIPT', 'PY_ENV', 'PY_EXE', 'USER_DIR', 'IS_LOCAL', ...
  'GENERATE_CMD', 'GENERATE_STATUS', 'GENERATE_MSG');
%=============================================================================
fprintf(_('Building ''%s'' loader.\n'), MODULE_NAME);
nmm_build_loader(MODULE_NAME, fileparts(nfilename('fullpath')));
%=============================================================================
nmm_build_help(MODULE_NAME, fileparts(nfilename('fullpath')));
%=============================================================================
clear('MODULE_NAME');
%=============================================================================
