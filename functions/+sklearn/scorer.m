%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function s = scorer(metricPath, varargin)
  % Build a scorer to pass to 'scoring', from a scikit-learn metric path or
  % from a Nelson function handle @(ytrue, ypred) -> score (n_jobs = 1 only).
  %
  %   sc = sklearn.scorer('sklearn.metrics.f1_score', 'average', 'macro');
  %   sc = sklearn.scorer(@(yt, yp) mean(yt == yp));
  narginchk(1, inf);
  args = sklearn.internal.args_topy(varargin);
  if isa(metricPath, 'function_handle')
    % A Nelson metric: wrap it so it receives Nelson values (n_jobs = 1 only).
    userMetric = metricPath;
    adapter = @(ytrue, ypred) userMetric(sklearn.internal.frompy(ytrue), sklearn.internal.frompy(ypred));
    pf = pyfunction(adapter);
    s = sklearn.internal.dispatch('make_scorer_callable', pf, args);
  else
    s = sklearn.internal.dispatch('make_scorer', char(metricPath), args);
  end
end
%=============================================================================
