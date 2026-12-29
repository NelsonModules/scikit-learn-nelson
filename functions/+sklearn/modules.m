%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function m = modules()
  % List the scikit-learn submodules that have generated wrappers.
  man = sklearn.internal.manifest();
  allPaths = string([man.estimators; man.functions]);
  mods = regexprep(allPaths, '\.[^.]+$', '');   % drop the leaf name
  mods = regexprep(mods, '^sklearn\.', '');      % drop the sklearn. prefix
  m = unique(mods);
end
%=============================================================================
