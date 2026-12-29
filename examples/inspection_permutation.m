%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Permutation feature importance of a random forest (model-agnostic), as a bar
% chart. Requires the graphics module (Nelson GUI or NelSon-adv-cli).
d = sklearn.datasets.load_wine();
model = sklearn.ensemble.RandomForestClassifier('n_estimators', 300, 'random_state', 0);
fit(model, d.data, d.target);
r = sklearn.inspection.permutation_importance(model, d.data, d.target, ...
  'n_repeats', 20, 'random_state', 0);
imp = r.importances_mean;
[sorted, order] = sort(imp, 'descend');
names = d.feature_names(order);
%=============================================================================
f = figure('Position', [100 100 760 520]);
barh(flipud(sorted(:)), 'FaceColor', [0.2 0.5 0.3]);
set(gca, 'YTick', 1:numel(sorted));
set(gca, 'YTickLabel', cellstr(flipud(names(:))));
ylim([0.5, numel(sorted) + 0.5]);
xlabel('permutation importance');
title('Permutation importance (wine, random forest)');
outFile = [tempdir(), 'sklearn_permutation_importance.png'];
saveas(f, outFile);
fprintf('Figure saved to %s\n', outFile);
%=============================================================================
