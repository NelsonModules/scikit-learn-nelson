%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function m = manifest(forceReload)
  % Load (and cache) the generated wrapper manifest.
  persistent cached
  if nargin > 0 && forceReload
    cached = [];
  end
  if ~isempty(cached)
    m = cached;
    return
  end
  % .../functions/+sklearn/+internal/manifest.m -> module root is four levels up.
  functionsDir = fileparts(fileparts(fileparts(nfilename('fullpath'))));
  moduleRoot = fileparts(functionsDir);
  manifestFile = [moduleRoot, '/tools/generated_manifest.json'];
  if isfile(manifestFile)
    raw = jsondecode(fileread(manifestFile));
    cached = struct('sklearn_version', '', 'estimators', {{}}, 'functions', {{}});
    if isfield(raw, 'sklearn_version')
      cached.sklearn_version = raw.sklearn_version;
    end
    if isfield(raw, 'estimators')
      cached.estimators = cellstr(string(raw.estimators));
    end
    if isfield(raw, 'functions')
      cached.functions = cellstr(string(raw.functions));
    end
  else
    cached = struct('sklearn_version', '', 'estimators', {cell(0, 1)}, 'functions', {cell(0, 1)});
  end
  m = cached;
end
%=============================================================================
