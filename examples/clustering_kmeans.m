%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% KMeans clustering on synthetic blobs.
%=============================================================================
[X, ytrue] = sklearn.datasets.make_blobs('n_samples', 300, 'centers', 3, ...
  'cluster_std', 0.6, 'random_state', 0);
%=============================================================================
model = sklearn.cluster.KMeans('n_clusters', 3, 'n_init', 10, 'random_state', 0);
fit(model, X);
%=============================================================================
labels = model.labels_;
centers = model.cluster_centers_;
fprintf('Inertia: %.3f\n', model.inertia_);
disp('Cluster centers:');
disp(centers);
%=============================================================================
sil = sklearn.metrics.silhouette_score(X, labels);
fprintf('Silhouette score: %.3f\n', sil);
%=============================================================================
