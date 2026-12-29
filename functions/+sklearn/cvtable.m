%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function T = cvtable(search)
  % Cross-validation results of a fitted GridSearchCV/RandomizedSearchCV as a
  % Nelson table, sorted by rank.
  narginchk(1, 1);
  res = sklearn.internal.dispatch('cv_results', search.PyObject);
  T = sklearn.internal.frompy(res);
  if istable(T) && any(strcmp(T.Properties.VariableNames, 'rank_test_score'))
    T = sortrows(T, 'rank_test_score');
  end
end
%=============================================================================
