%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% A damaged surface heals itself: large round holes are cut in it, then filled
% by IterativeImputer (stable since scikit-learn 1.10), which predicts each
% column from the others. The holes close while the surface rotates.
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
[x, y] = meshgrid(linspace(-3, 3, 150), linspace(-3, 3, 160));
Z = sin(1.6 * x) .* cos(1.2 * y) + 0.6 * exp(-((x - 1).^2 + y.^2));
centres = [-1.8 -1.5; 1.0 0.2; -0.6 1.7; 1.9 -1.9; 2.0 2.0];
radius = 0.6;
% distance of every point to the centre of the closest hole
distance = inf(size(Z));
for k = 1:size(centres, 1)
  distance = min(distance, sqrt((x - centres(k, 1)).^2 + (y - centres(k, 2)).^2));
end
holes = distance < radius;
damaged = Z;
damaged(holes) = NaN;
%=============================================================================
imputer = sklearn.impute.IterativeImputer('max_iter', 20, 'random_state', 0);
repaired = fit_transform(imputer, damaged);
meanError = mean(abs(repaired(holes) - Z(holes)));
%=============================================================================
% The frames are computed in a window placed off the screen: only the movie
% shows. ('Visible', 'off' would draw the surface incorrectly.)
disp('Computing the frames, the movie starts when they are ready ...');
fig = figure('Color', 'w', 'Position', [-20000 100 720 560], 'Name', 'Self-healing surface');
ax = axes('Parent', fig);
frames = struct('cdata', {}, 'colormap', {});
nStill = 12;
nHealing = 36;
nFinal = 12;
for k = 1:(nStill + nHealing + nFinal)
  progress = min(max((k - nStill) / nHealing, 0), 1);
  S = repaired;
  S(distance < radius * (1 - progress)) = NaN;
  cla(ax);
  surf(ax, x, y, S, 'EdgeColor', 'none');
  colormap(ax, jet(256));
  caxis(ax, [-1.2 1.6]);
  axis(ax, [-3 3 -3 3 -1.6 1.8]);
  view(ax, -40 + 1.5 * k, 45);
  if progress == 0
    title(ax, sprintf('%.0f%% of the surface is missing', 100 * mean(holes(:))));
  elseif progress < 1
    title(ax, 'IterativeImputer is filling the holes');
  else
    title(ax, sprintf('Repaired  -  mean error %.3f', meanError));
  end
  drawnow();
  frames(k) = getframe(fig);
end
fprintf('Captured %d frames, mean error %.4f.\n', numel(frames), meanError);
%=============================================================================
% An axes filling the window shows each frame at its original size.
clf(fig);
set(fig, 'Position', [100 100 720 560]);
drawnow();
movie(axes('Parent', fig, 'Position', [0 0 1 1]), frames, 2, 12);
%=============================================================================
