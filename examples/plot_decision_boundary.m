%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Visualize the decision boundary of an RBF SVM on two interleaving moons.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
[X, y] = sklearn.datasets.make_moons('n_samples', 300, 'noise', 0.25, 'random_state', 0);
%=============================================================================
model = sklearn.svm.SVC('kernel', 'rbf', 'C', 1, 'gamma', 2);
fit(model, X, y);
%=============================================================================
% Evaluate the classifier on a dense grid to draw the boundary.
pad = 0.5;
x1 = linspace(min(X(:,1)) - pad, max(X(:,1)) + pad, 200);
x2 = linspace(min(X(:,2)) - pad, max(X(:,2)) + pad, 200);
[G1, G2] = meshgrid(x1, x2);
grid = [G1(:), G2(:)];
Z = predict(model, grid);
Z = reshape(Z, size(G1));
%=============================================================================
f = figure();
contourf(x1, x2, Z, [-0.5 0.5 1.5]);
colormap([0.7 0.8 1.0; 1.0 0.8 0.7]);
hold('on');
class0 = (y == 0);
plot(X(class0, 1), X(class0, 2), 'o', 'MarkerSize', 5, 'MarkerEdgeColor', 'b', 'MarkerFaceColor', 'b');
plot(X(~class0, 1), X(~class0, 2), 'o', 'MarkerSize', 5, 'MarkerEdgeColor', 'r', 'MarkerFaceColor', 'r');
xlabel('feature 1');
ylabel('feature 2');
title('RBF SVM decision boundary (two moons)');
legend('boundary', 'class 0', 'class 1');
%=============================================================================
outFile = [tempdir(), 'sklearn_decision_boundary.png'];
saveas(f, outFile);
fprintf('Saved figure to %s\n', outFile);
%=============================================================================
