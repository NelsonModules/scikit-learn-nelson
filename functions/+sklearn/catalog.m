%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function names = catalog(pattern, kind)
  % List the available scikit-learn wrappers (dotted paths).
  %
  %   sklearn.catalog()                 % every estimator and function path
  %   sklearn.catalog('Forest')         % paths containing 'Forest' (case-insensitive)
  %   sklearn.catalog('', 'estimators') % only estimators
  %   sklearn.catalog('roc', 'functions')
  %
  % kind is 'all' (default), 'estimators' or 'functions'.
  narginchk(0, 2);
  if nargin < 1
    pattern = '';
  end
  if nargin < 2
    kind = 'all';
  end
  manifest = sklearn.internal.manifest();
  switch lower(char(kind))
    case 'estimators'
      paths = manifest.estimators;
    case 'functions'
      paths = manifest.functions;
    case 'all'
      paths = [manifest.estimators; manifest.functions];
    otherwise
      error('sklearn:InvalidArgumentKindAllEstimatorsFunctions', 'kind must be ''all'', ''estimators'' or ''functions''.');
  end
  paths = string(paths);
  if ~isempty(char(pattern))
    % match the leaf (last dotted segment), not the full path, to avoid noise
    leaves = regexprep(paths, '^.*\.', '');
    keep = contains(lower(leaves), lower(string(pattern)));
    paths = paths(keep);
  end
  names = sort(paths);
end
%=============================================================================
