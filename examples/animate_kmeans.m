%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% KMeans convergence animation. Each iteration is rendered once and captured
% with getframe; the stored frames are then replayed with movie(), so the
% animation can loop without recomputing anything.
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
[X, ~] = sklearn.datasets.make_blobs('n_samples', 400, 'centers', 4, ...
  'cluster_std', 0.8, 'random_state', 2);
K = 4;
% Deliberately poor initial centroids so the motion is visible.
centers = [-6 -6; -5 -6; -6 -5; -5 -5];
colours = [0.85 0.1 0.1; 0.1 0.6 0.1; 0.1 0.1 0.85; 0.8 0.6 0.1];
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 560 480], 'Name', 'KMeans animation', 'Visible', 'off');
ax = axes('Parent', fig);
frames = struct('cdata', {}, 'colormap', {});
nIter = 15;
for it = 1:nIter
  km = sklearn.cluster.KMeans('n_clusters', K, 'init', centers, ...
    'n_init', 1, 'max_iter', 1);
  labels = fit_predict(km, X);
  newCenters = km.cluster_centers_;

  cla(ax);
  hold(ax, 'on');
  for c = 0:K-1
    idx = (labels == c);
    scatter(ax, X(idx, 1), X(idx, 2), 14, colours(c + 1, :), 'filled');
  end
  scatter(ax, centers(:, 1), centers(:, 2), 120, [0.5 0.5 0.5], 'x', 'LineWidth', 2);
  scatter(ax, newCenters(:, 1), newCenters(:, 2), 170, 'k', 'x', 'LineWidth', 2);
  title(ax, sprintf('KMeans iteration %d / %d (inertia = %.1f)', it, nIter, km.inertia_));
  xlabel(ax, 'feature 1'); ylabel(ax, 'feature 2');
  axis(ax, [-8 4 -8 6]);
  drawnow();
  frames(it) = getframe(fig);

  moved = max(abs(newCenters(:) - centers(:)));
  centers = newCenters;
  if moved < 1e-6
    break;   % converged
  end
end
fprintf('Captured %d frames.\n', numel(frames));
%=============================================================================
% Replay the stored frames (2 loops, 4 frames per second).
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Visible', 'on');
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 2, 4);
%=============================================================================
