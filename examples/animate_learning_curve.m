%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% A learning curve building up. The training and validation accuracy are
% computed for growing training-set sizes; each step is rendered and captured
% with getframe, then the stored frames are replayed with movie().
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_digits();
[Xpool, Xval, ypool, yval] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.3, 'random_state', 0, 'stratify', d.target);
nPool = size(Xpool, 1);
sizes = round(linspace(30, nPool, 25));
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 620 460], 'Name', 'Learning curve', 'Visible', 'off');
ax = axes('Parent', fig);
hold(ax, 'on');
xlabel(ax, 'number of training samples');
ylabel(ax, 'accuracy');
axis(ax, [0, nPool, 0.5, 1.02]);
trainX = []; trainY = []; valY = [];
frames = struct('cdata', {}, 'colormap', {});
for k = 1:numel(sizes)
  n = sizes(k);
  model = sklearn.ensemble.RandomForestClassifier('n_estimators', 100, 'random_state', 0);
  fit(model, Xpool(1:n, :), ypool(1:n));
  trainX(end + 1) = n; %#ok<AGROW>
  trainY(end + 1) = score(model, Xpool(1:n, :), ypool(1:n)); %#ok<AGROW>
  valY(end + 1) = score(model, Xval, yval); %#ok<AGROW>

  cla(ax);
  plot(ax, trainX, trainY, 'o-', 'Color', [0.10 0.10 0.85], 'LineWidth', 2);
  plot(ax, trainX, valY, 's-', 'Color', [0.85 0.10 0.10], 'LineWidth', 2);
  title(ax, sprintf('Learning curve  (n = %d, validation accuracy = %.3f)', n, valY(end)));
  axis(ax, [0, nPool, 0.5, 1.02]);
  legend(ax, 'training accuracy', 'validation accuracy', 'Location', 'southeast');
  drawnow();
  frames(k) = getframe(fig);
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
