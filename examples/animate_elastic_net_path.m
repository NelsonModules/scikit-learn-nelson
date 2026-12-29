%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Elastic-net Poisson regression (l1_ratio is new in scikit-learn 1.10). As the
% penalty alpha decreases, the few true coefficients light up one by one while
% the useless ones stay at zero.
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
rng(3);
n = 500;
p = 30;
X = randn(n, p);
truth = zeros(p, 1);
truth([3 8 14 21 27]) = [0.7; -0.5; 0.4; -0.35; 0.55];
% Poisson counts, drawn by inversion of the cumulative distribution.
rate = exp(X * truth);
u = rand(n, 1);
term = exp(-rate);
cumulated = term;
counts = zeros(n, 1);
for k = 1:200
  more = u > cumulated;
  counts(more) = k;
  term = term .* rate / k;
  cumulated = cumulated + term;
end
%=============================================================================
alphas = logspace(0.5, -1.8, 40);
paths = zeros(p, numel(alphas));
for k = 1:numel(alphas)
  model = sklearn.linear_model.PoissonRegressor('alpha', alphas(k), ...
    'l1_ratio', 0.9, 'max_iter', 500);
  fit(model, X, counts);
  paths(:, k) = model.coef_;
end
%=============================================================================
% The figure stays hidden while the frames are computed: only the movie shows.
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [100 100 900 420], 'Name', 'Elastic-net path', 'Visible', 'off');
left = subplot(1, 2, 1);
right = subplot(1, 2, 2);
useful = find(truth ~= 0);
frames = struct('cdata', {}, 'colormap', {});
for k = 1:numel(alphas)
  cla(left);
  hold(left, 'on');
  bar(left, 1:p, paths(:, k));
  plot(left, useful, truth(useful), 'ro', 'LineWidth', 2);
  axis(left, [0 p + 1 -0.7 0.9]);
  title(left, sprintf('alpha = %.4f  -  %d active', alphas(k), sum(paths(:, k) ~= 0)));
  xlabel(left, 'coefficient (red circle: true value)');
  cla(right);
  hold(right, 'on');
  for j = 1:p
    if truth(j) ~= 0
      plot(right, 1:k, paths(j, 1:k), 'LineWidth', 2.5);
    else
      plot(right, 1:k, paths(j, 1:k), 'Color', [0.7 0.7 0.7]);
    end
  end
  axis(right, [1 numel(alphas) -0.7 0.9]);
  title(right, 'Regularization path');
  xlabel(right, 'step (alpha decreasing)');
  drawnow();
  frames(k) = getframe(fig);
end
fprintf('Captured %d frames.\n', numel(frames));
%=============================================================================
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Visible', 'on');
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 2, 10);
%=============================================================================
