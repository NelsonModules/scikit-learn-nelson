%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Random-forest feature importances on the wine dataset, as a bar chart.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_wine();
X = d.data;
y = d.target;
featureNames = d.feature_names;
%=============================================================================
model = sklearn.ensemble.RandomForestClassifier('n_estimators', 300, 'random_state', 0);
fit(model, X, y);
importance = model.feature_importances_;
%=============================================================================
[sortedImp, order] = sort(importance, 'descend');
sortedNames = featureNames(order);
% ascending order so the most important feature ends up at the top
impAsc = flipud(sortedImp(:));
namesAsc = flipud(sortedNames(:));
%=============================================================================
f = figure('Position', [100 100 760 520]);
barh(impAsc, 'FaceColor', [0.2 0.4 0.8]);
title('Random-forest feature importances (wine dataset)');
xlabel('importance');
set(gca, 'YTick', 1:numel(impAsc));
set(gca, 'YTickLabel', cellstr(namesAsc));
ylim([0.5, numel(impAsc) + 0.5]);
%=============================================================================
disp('Top 5 features:');
for k = 1:5
  fprintf('  %-28s %.3f\n', sortedNames(k), sortedImp(k));
end
outFile = [tempdir(), 'sklearn_feature_importance.png'];
saveas(f, outFile);
fprintf('Figure saved to %s\n', outFile);
%=============================================================================
