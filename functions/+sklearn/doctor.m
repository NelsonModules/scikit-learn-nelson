%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function doctor()
  % Diagnose the toolbox setup: Python environment, scikit-learn version and
  % whether the wrappers match the installed scikit-learn.
  s = sklearn.info();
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
    return
  end
  try
    gen = sklearn.internal.manifest().sklearn_version;
    if ~isempty(gen) && ~strcmp(gen, s.sklearn_version)
      fprintf('  status       : wrappers generated for %s but %s installed; run sklearn.rebuild()\n', gen, s.sklearn_version);
    else
      fprintf('  status       : wrappers match the installed scikit-learn.\n');
    end
  catch
  end
end
%=============================================================================
