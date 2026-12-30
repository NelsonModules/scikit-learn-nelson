%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function b = bridge()
  % Return the Python bridge module, imported once per session.
  persistent cached
  if ~isempty(cached)
    b = cached;
    return
  end
  executable = sklearn.internal.python_executable();
  % .../functions/+sklearn/+internal/bridge.m -> module root is four levels up.
  functionsDir = fileparts(fileparts(fileparts(nfilename('fullpath'))));
  moduleRoot = fileparts(functionsDir);
  pyDir = [moduleRoot, '/resources/python'];
  try
    pyrun("import sys as __nelson_sys__");
    pyrun("if __nelson_dir__ not in __nelson_sys__.path: __nelson_sys__.path.insert(0, __nelson_dir__)", ...
      '__nelson_dir__', pyDir);
    % Nelson 2.0 runs the base Python even when pyenv selects a virtual environment.
    if verLessThan('nelson', '2.1.0')
      sklearn.internal.add_venv_packages(executable);
    end
    % Packages installed in the user folder by sklearn.install() come first.
    [userDir, isLocal] = sklearn.internal.user_packages();
    if isLocal
      pyrun("if __nelson_user__ not in __nelson_sys__.path: __nelson_sys__.path.insert(0, __nelson_user__)", ...
        '__nelson_user__', userDir);
    end
  catch ex
    error('sklearn:PythonNotFound', '%s', [_('Python could not be started. Check the environment selected with pyenv:'), char(10), ...
      '  ', executable, char(10), ex.message]);
  end
  try
    pyrun("import importlib as __nelson_il__; import nelson_sklearn_bridge as __nelson_skl__; __nelson_skl__ = __nelson_il__.reload(__nelson_skl__)");
    cached = pyrun("__nelson_skl_mod__ = __nelson_skl__", "__nelson_skl_mod__");
  catch ex
    % Without pip, the advice to run sklearn.install() would lead nowhere.
    sklearn.internal.check_pip(executable);
    % Keep the Python error itself, not the whole traceback.
    lines = strsplit(strtrim(ex.message), char(10));
    msg = [_('scikit-learn (and numpy) must be installed in the Python environment.'), char(10), ...
      _('Install it from Nelson with:'), char(10), '  sklearn.install()', char(10), ...
      _('or manually with:'), char(10), ...
      '  "', executable, '" -m pip install scikit-learn', char(10), ...
      strtrim(lines{end})];
    error('sklearn:NotAvailable', '%s', msg);
  end
  try
    generatedFor = sklearn.internal.manifest().sklearn_version;
    installed = char(cached.sklearn_version());
    if ~isempty(generatedFor) && ~strcmp(generatedFor, installed)
      warning('sklearn:VersionMismatch', '%s', [sprintf(_('scikit-learn wrappers were generated for %s but %s is installed.'), generatedFor, installed),  char(10), _('Run sklearn.rebuild() to resync them.')]);
    end
  catch
  end
  b = cached;
end
%=============================================================================
