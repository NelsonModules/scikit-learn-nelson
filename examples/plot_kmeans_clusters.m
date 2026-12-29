%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Cluster synthetic blobs with KMeans and plot the clusters and centroids.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
[X, ~] = sklearn.datasets.make_blobs('n_samples', 400, 'centers', 4, ...
  'cluster_std', 0.7, 'random_state', 0);
%=============================================================================
model = sklearn.cluster.KMeans('n_clusters', 4, 'n_init', 10, 'random_state', 0);
labels = fit_predict(model, X);
centers = model.cluster_centers_;
%=============================================================================
f = figure();
colours = [0.85 0.1 0.1; 0.1 0.6 0.1; 0.1 0.1 0.85; 0.8 0.6 0.1];
hold('on');
for c = 0:3
  idx = (labels == c);
  scatter(X(idx, 1), X(idx, 2), 18, colours(c + 1, :), 'filled');
end
scatter(centers(:, 1), centers(:, 2), 200, 'k', 'x', 'LineWidth', 2);
xlabel('feature 1');
ylabel('feature 2');
title(sprintf('KMeans clusters (inertia = %.1f)', model.inertia_));
%=============================================================================
outFile = [tempdir(), 'sklearn_kmeans_clusters.png'];
saveas(f, outFile);
fprintf('Saved figure to %s\n', outFile);
%=============================================================================
