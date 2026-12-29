%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% ROC curve of a binary classifier on the breast-cancer dataset.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_breast_cancer();
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.4, 'random_state', 0, 'stratify', d.target);
%=============================================================================
model = sklearn.pipeline.make_pipeline( ...
  sklearn.preprocessing.StandardScaler(), ...
  sklearn.linear_model.LogisticRegression('max_iter', 5000));
fit(model, Xtrain, ytrain);
%=============================================================================
% probability of the positive class
proba = predict_proba(model, Xtest);
scores = proba(:, 2);
[fpr, tpr, ~] = sklearn.metrics.roc_curve(ytest, scores);
auc = sklearn.metrics.roc_auc_score(ytest, scores);
%=============================================================================
f = figure();
plot(fpr, tpr, 'b-', 'LineWidth', 2);
hold('on');
plot([0 1], [0 1], 'k--');
xlabel('false positive rate');
ylabel('true positive rate');
title(sprintf('ROC curve (AUC = %.3f)', auc));
legend('logistic regression', 'chance', 'Location', 'southeast');
axis([0 1 0 1]);
%=============================================================================
outFile = [tempdir(), 'sklearn_roc_curve.png'];
saveas(f, outFile);
fprintf('AUC = %.3f, figure saved to %s\n', auc, outFile);
%=============================================================================
