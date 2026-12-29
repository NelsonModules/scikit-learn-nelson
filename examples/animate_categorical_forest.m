%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Native categorical splits (new in scikit-learn 1.10 for forests and trees).
% The class depends on an arbitrary set of category codes: a forest reading the
% codes as numbers needs many thresholds, a categorical one needs a single split.
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
rng(1);
nCategories = 24;
n = 600;
code = floor(nCategories * rand(n, 1));
value = rand(n, 1);
lucky = rand(nCategories, 1) > 0.5;
y = double(xor(lucky(code + 1), value > 0.65));
X = [code, value];
[g1, g2] = meshgrid(0:nCategories - 1, linspace(0, 1, 80));
grid = [g1(:), g2(:)];
truth = reshape(double(xor(lucky(g1(:) + 1), g2(:) > 0.65)), size(g1));
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 900 420], 'Name', 'Categorical forest', 'Visible', 'off');
left = subplot(1, 2, 1);
right = subplot(1, 2, 2);
axesList = [left, right];
names = {'codes read as numbers', 'native categorical splits'};
frames = struct('cdata', {}, 'colormap', {});
for depth = 1:8
  for k = 1:2
    model = sklearn.ensemble.RandomForestClassifier('n_estimators', 30, ...
      'max_depth', depth, 'random_state', 0);
    if k == 2
      set_params(model, 'categorical_features', 0);
    end
    fit(model, X, y);
    P = predict_proba(model, grid);
    Z = reshape(P(:, 2), size(g1));
    imagesc(axesList(k), 0:nCategories - 1, linspace(0, 1, 80), Z);
    colormap(axesList(k), jet(256));
    axis(axesList(k), 'xy');
    title(axesList(k), sprintf('%s - depth %d - %.0f%%', names{k}, depth, ...
      100 * mean(mean((Z > 0.5) == truth))));
    xlabel(axesList(k), 'category'); ylabel(axesList(k), 'value');
  end
  drawnow();
  frames(depth) = getframe(fig);
end
fprintf('Captured %d frames.\n', numel(frames));
%=============================================================================
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Visible', 'on');
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 3, 2);
%=============================================================================
