%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Unsupervised outlier detection with an Isolation Forest.
%=============================================================================
% Inliers: a compact Gaussian blob. Outliers: a handful of spread-out points.
inliers = sklearn.datasets.make_blobs('n_samples', 200, 'centers', 1, ...
  'cluster_std', 0.5, 'random_state', 0);
outliers = [4 4; -4 4; 4 -4; -4 -4; 0 4.5; 4.5 0; -4.5 0; 0 -4.5];
X = [inliers; outliers];
nOutliers = size(outliers, 1);
%=============================================================================
detector = sklearn.ensemble.IsolationForest('contamination', 0.04, 'random_state', 0);
fit(detector, X);
%=============================================================================
% predict returns +1 for inliers and -1 for anomalies.
flags = predict(detector, X);
detected = find(flags == -1);
fprintf('Detected %d anomalies out of %d points.\n', numel(detected), size(X, 1));
%=============================================================================
% How many of the true injected outliers were caught?
trueOutlierRows = (size(inliers, 1) + 1):size(X, 1);
caught = sum(flags(trueOutlierRows) == -1);
fprintf('Recovered %d of %d injected outliers.\n', caught, nOutliers);
%=============================================================================
