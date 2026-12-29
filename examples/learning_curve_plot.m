%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Learning curve as a table, then plotted. Requires the graphics module.
d = sklearn.datasets.load_digits();
model = sklearn.svm.SVC('gamma', 0.001);
T = sklearn.learningcurve(model, d.data, d.target, 'cv', 5, ...
  'shuffle', true, 'random_state', 0);
disp(T);
%=============================================================================
f = figure();
plot(T.train_size, T.train_mean, 'o-', 'LineWidth', 2);
hold('on');
plot(T.train_size, T.val_mean, 's-', 'LineWidth', 2);
xlabel('number of training samples');
ylabel('accuracy');
title('Learning curve (SVM on digits)');
legend('training', 'validation', 'Location', 'southeast');
outFile = [tempdir(), 'sklearn_learning_curve.png'];
saveas(f, outFile);
fprintf('Figure saved to %s\n', outFile);
%=============================================================================
