%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Custom scoring written in Nelson, called back by scikit-learn.
%
% scikit-learn calls the Nelson metric during cross-validation (a Python ->
% Nelson callback via pyfunction). Only works single-threaded (n_jobs = 1).
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
%=============================================================================
% A metric defined in Nelson: accuracy. It receives Nelson vectors.
nelsonAccuracy = @(ytrue, ypred) sum(ytrue == ypred) / numel(ytrue);
customScorer = sklearn.scorer(nelsonAccuracy);
%=============================================================================
% Sweep the SVM regularization and score each model with the Nelson metric.
Cvalues = logspace(-2, 2, 15);
meanScore = zeros(size(Cvalues));
for k = 1:numel(Cvalues)
  model = sklearn.svm.SVC('C', Cvalues(k), 'kernel', 'rbf', 'gamma', 'scale');
  cv = sklearn.model_selection.cross_val_score(model, X, y, 'cv', 5, 'scoring', customScorer);
  meanScore(k) = mean(cv);
end
%=============================================================================
f = figure();
semilogx(Cvalues, meanScore, 'o-', 'LineWidth', 2, 'Color', [0.2 0.4 0.8]);
xlabel('C (log scale)');
ylabel('cross-validated accuracy');
title('SVM tuning scored by a Nelson metric (Python callback)');
grid('on');
outFile = [tempdir(), 'sklearn_custom_scorer.png'];
saveas(f, outFile);
[~, best] = max(meanScore);
fprintf('Best C = %.3g, CV accuracy = %.3f\n', Cvalues(best), meanScore(best));
fprintf('Figure saved to %s\n', outFile);
%=============================================================================
