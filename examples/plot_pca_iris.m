%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Project the 4-D iris data to 2 principal components and colour by species.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
speciesNames = d.target_names;
%=============================================================================
pca = sklearn.decomposition.PCA('n_components', 2);
Z = fit_transform(pca, X);
ratio = pca.explained_variance_ratio_;
%=============================================================================
f = figure();
colours = [0.85 0.1 0.1; 0.1 0.6 0.1; 0.1 0.1 0.85];
hold('on');
for c = 0:2
  idx = (y == c);
  plot(Z(idx, 1), Z(idx, 2), 'o', 'MarkerSize', 6, 'MarkerEdgeColor', colours(c + 1, :), 'MarkerFaceColor', colours(c + 1, :));
end
xlabel(sprintf('PC 1 (%.1f%% variance)', 100 * ratio(1)));
ylabel(sprintf('PC 2 (%.1f%% variance)', 100 * ratio(2)));
title('PCA projection of the iris dataset');
legend(speciesNames(1), speciesNames(2), speciesNames(3));
%=============================================================================
outFile = [tempdir(), 'sklearn_pca_iris.png'];
saveas(f, outFile);
fprintf('Saved figure to %s\n', outFile);
%=============================================================================
