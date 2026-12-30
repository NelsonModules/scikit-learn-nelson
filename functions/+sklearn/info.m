%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function varargout = info()
  % Diagnostic information about the scikit-learn toolbox and its environment.
  %
  %   sklearn.info()          % prints a short report
  %   s = sklearn.info()      % returns the report as a struct
  s = struct();
  s.available = true;
  s.problem = '';
  try
    b = sklearn.internal.bridge();
  catch ex
    s.available = false;
    s.problem = ex.message;
  end
  if s.available
    s.sklearn_version = char(b.sklearn_version());
    s.numpy_version = char(pyrun('import numpy as _np; _v = _np.__version__', '_v'));
    try
      s.scipy_version = char(pyrun('import scipy as _sp; _v = _sp.__version__', '_v'));
    catch
      s.scipy_version = '(not installed)';
    end
  else
    s.sklearn_version = '(not available)';
    s.numpy_version = '(not available)';
    s.scipy_version = '(not available)';
  end
  try
    e = pyenv();
    s.python_executable = char(e.Executable);
    s.python_version = char(e.Version);
    if isempty(s.python_executable)
      s.python_executable = 'not found';
    end
  catch
    s.python_executable = 'not found';
    s.python_version = '';
  end
  s.local_packages = '';
  try
    [userDir, isLocal] = sklearn.internal.user_packages();
    if isLocal
      s.local_packages = userDir;
    end
  catch
  end
  manifest = sklearn.internal.manifest();
  s.n_estimators = numel(manifest.estimators);
  s.n_functions = numel(manifest.functions);

  if nargout == 0
    fprintf('  scikit-learn toolbox for Nelson\n');
    fprintf('  -------------------------------\n');
    fprintf('  scikit-learn : %s\n', s.sklearn_version);
    fprintf('  numpy        : %s\n', s.numpy_version);
    fprintf('  scipy        : %s\n', s.scipy_version);
    fprintf('  python       : %s (%s)\n', s.python_version, s.python_executable);
    fprintf('  wrappers     : %d estimators, %d functions\n', s.n_estimators, s.n_functions);
    if ~isempty(s.local_packages)
      fprintf('  packages     : %s\n', s.local_packages);
    end
    if ~s.available
      fprintf('  problem      : %s\n', s.problem);
    end
  else
    varargout{1} = s;
  end
end
%=============================================================================
