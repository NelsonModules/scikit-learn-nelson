%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function t = functiontransformer(fun, varargin)
  % A stateless transformer whose transform is a Nelson function @(X) -> Xnew.
  % The function receives a Nelson matrix and returns one. n_jobs = 1 only.
  %
  %   t = sklearn.functiontransformer(@(X) log1p(X));
  %   t = sklearn.functiontransformer(@(X) log(X), 'inverse', @(X) exp(X));
  narginchk(1, inf);
  userFun = fun;
  adapter = @(X) userFun(sklearn.internal.frompy(X));
  pf = pyfunction(adapter);
  extra = varargin;
  % An 'inverse' handle is wrapped and forwarded as FunctionTransformer's
  % inverse_func.
  k = find(strcmp(extra, 'inverse'), 1);
  if ~isempty(k) && k < numel(extra) && isa(extra{k + 1}, 'function_handle')
    invFun = extra{k + 1};
    invAdapter = @(X) invFun(sklearn.internal.frompy(X));
    extra{k} = 'inverse_func';
    extra{k + 1} = pyfunction(invAdapter);
  end
  t = sklearn.Estimator('sklearn.preprocessing.FunctionTransformer', 'func', pf, extra{:});
end
%=============================================================================
