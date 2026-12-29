%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Out-of-core learning: train an SGD classifier one mini-batch at a time with
% partial_fit, as if the data did not fit in memory.
[X, y] = sklearn.datasets.make_classification('n_samples', 4000, 'n_features', 20, ...
  'random_state', 0);
classes = unique(y);
model = sklearn.linear_model.SGDClassifier('random_state', 0);
batch = 250;
n = size(X, 1);
for start = 1:batch:n
  idx = start:min(start + batch - 1, n);
  partial_fit(model, X(idx, :), y(idx), 'classes', classes);
end
fprintf('Streamed %d samples in %d batches.\n', n, ceil(n / batch));
fprintf('Final training accuracy: %.3f\n', score(model, X, y));
%=============================================================================
