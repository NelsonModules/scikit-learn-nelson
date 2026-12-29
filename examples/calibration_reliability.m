%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Reliability (calibration) curve of a probabilistic classifier.
% Requires the graphics module (Nelson GUI or NelSon-adv-cli).
d = sklearn.datasets.load_breast_cancer();
[Xtr, Xte, ytr, yte] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.4, 'random_state', 0, 'stratify', d.target);
model = sklearn.naive_bayes.GaussianNB();
fit(model, Xtr, ytr);
proba = predict_proba(model, Xte);
[fracPos, meanPred] = sklearn.calibration.calibration_curve(yte, proba(:, 2), 'n_bins', 10);
%=============================================================================
f = figure();
plot(meanPred, fracPos, 'o-', 'LineWidth', 2);
hold('on');
plot([0 1], [0 1], 'k--');
xlabel('mean predicted probability');
ylabel('fraction of positives');
title('Reliability curve (Gaussian naive Bayes)');
legend('model', 'perfectly calibrated', 'Location', 'southeast');
axis([0 1 0 1]);
outFile = [tempdir(), 'sklearn_reliability_curve.png'];
saveas(f, outFile);
fprintf('Figure saved to %s\n', outFile);
%=============================================================================
