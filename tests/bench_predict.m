%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% <--PYTHON ENVIRONMENT REQUIRED-->
%=============================================================================
if ~ismodule('sklearn')
  run([fileparts(nfilename('fullpathext')), '/../loader.m']);
end
if ~sklearn.isavailable()
  return
end
%=============================================================================
% Benchmark: repeated predict calls (measures the Nelson<->Python round-trip).
d = sklearn.datasets.load_iris();
model = sklearn.linear_model.LogisticRegression('max_iter', 500);
fit(model, d.data, d.target);
X = d.data;
tic();
for k = 1:200
  yhat = predict(model, X);
end
elapsed = toc();
fprintf('200 predict calls: %.3f s (%.2f ms/call)\n', elapsed, 1000 * elapsed / 200);
%=============================================================================
