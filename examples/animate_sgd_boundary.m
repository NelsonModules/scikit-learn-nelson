%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% A linear classifier learning, epoch by epoch. Each epoch's decision boundary
% is rendered and captured with getframe; the stored frames are then replayed
% with movie().
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
[X, y] = sklearn.datasets.make_blobs('n_samples', 200, 'centers', 2, ...
  'cluster_std', 1.2, 'random_state', 3);
model = sklearn.linear_model.SGDClassifier('loss', 'log_loss', ...
  'learning_rate', 'constant', 'eta0', 0.01, 'random_state', 0);
xr = [min(X(:,1)) - 1, max(X(:,1)) + 1];
yr = [min(X(:,2)) - 1, max(X(:,2)) + 1];
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 560 480], 'Name', 'SGD learning', 'Visible', 'off');
ax = axes('Parent', fig);
frames = struct('cdata', {}, 'colormap', {});
nEpochs = 25;
for ep = 1:nEpochs
  partial_fit(model, X, y, 'classes', [0 1]);
  w = model.coef_;
  b = model.intercept_;
  cla(ax);
  hold(ax, 'on');
  scatter(ax, X(y == 0, 1), X(y == 0, 2), 20, 'b', 'filled');
  scatter(ax, X(y == 1, 1), X(y == 1, 2), 20, 'r', 'filled');
  if abs(w(2)) > 1e-9
    by = -(w(1) * xr + b) / w(2);
    plot(ax, xr, by, 'k-', 'LineWidth', 2);
  end
  title(ax, sprintf('SGDClassifier - epoch %d / %d (accuracy = %.2f)', ...
    ep, nEpochs, score(model, X, y)));
  xlabel(ax, 'feature 1'); ylabel(ax, 'feature 2');
  axis(ax, [xr, yr]);
  drawnow();
  frames(ep) = getframe(fig);
end
fprintf('Captured %d frames.\n', numel(frames));
%=============================================================================
% Replay the stored frames (2 loops, 8 frames per second).
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Visible', 'on');
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 2, 8);
%=============================================================================
