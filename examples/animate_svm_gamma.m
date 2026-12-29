%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% An RBF SVM decision surface as gamma grows, from underfit to overfit. Each
% gamma is rendered once and captured with getframe (the expensive fit + grid
% prediction is done once); the stored frames are then replayed with movie().
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
[X, y] = sklearn.datasets.make_moons('n_samples', 200, 'noise', 0.25, 'random_state', 0);
pad = 0.5;
x1 = linspace(min(X(:,1)) - pad, max(X(:,1)) + pad, 120);
x2 = linspace(min(X(:,2)) - pad, max(X(:,2)) + pad, 120);
[G1, G2] = meshgrid(x1, x2);
grid = [G1(:), G2(:)];
gammas = logspace(-1, 1.5, 24);
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 580 500], 'Name', 'SVM gamma sweep', 'Visible', 'off');
ax = axes('Parent', fig);
frames = struct('cdata', {}, 'colormap', {});
for k = 1:numel(gammas)
  model = sklearn.svm.SVC('kernel', 'rbf', 'C', 1, 'gamma', gammas(k));
  fit(model, X, y);
  Z = reshape(predict(model, grid), size(G1));
  cla(ax);
  contourf(ax, x1, x2, Z, [-0.5 0.5 1.5]);
  colormap(ax, [0.72 0.80 1.0; 1.0 0.80 0.72]);
  hold(ax, 'on');
  scatter(ax, X(y == 0, 1), X(y == 0, 2), 20, 'b', 'filled');
  scatter(ax, X(y == 1, 1), X(y == 1, 2), 20, 'r', 'filled');
  title(ax, sprintf('RBF SVM  gamma = %.2f  (train accuracy = %.2f)', ...
    gammas(k), score(model, X, y)));
  xlabel(ax, 'feature 1'); ylabel(ax, 'feature 2');
  axis(ax, [x1(1) x1(end) x2(1) x2(end)]);
  drawnow();
  frames(k) = getframe(fig);
end
fprintf('Captured %d frames.\n', numel(frames));
%=============================================================================
% Replay the stored frames (2 loops, 5 frames per second).
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Visible', 'on');
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 2, 5);
%=============================================================================
