%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Train a digit classifier and display its confusion matrix as a heatmap.
% Requires the graphics module (run in the Nelson GUI or NelSon-adv-cli).
%=============================================================================
d = sklearn.datasets.load_digits();
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  d.data, d.target, 'test_size', 0.3, 'random_state', 0, 'stratify', d.target);
%=============================================================================
model = sklearn.ensemble.RandomForestClassifier('n_estimators', 200, 'random_state', 0);
fit(model, Xtrain, ytrain);
yhat = predict(model, Xtest);
C = sklearn.metrics.confusion_matrix(ytest, yhat);
accuracy = sklearn.metrics.accuracy_score(ytest, yhat);
%=============================================================================
f = figure();
imagesc(C);
colormap('hot');
colorbar();
axis('square');
xlabel('predicted digit');
ylabel('true digit');
title(sprintf('Confusion matrix (accuracy = %.3f)', accuracy));
% annotate each cell with its count
for i = 1:size(C, 1)
  for j = 1:size(C, 2)
    if C(i, j) > 0
      text(j, i, sprintf('%d', C(i, j)), ...
        'HorizontalAlignment', 'center', 'Color', [0.2 0.4 1.0]);
    end
  end
end
%=============================================================================
outFile = [tempdir(), 'sklearn_confusion_matrix.png'];
saveas(f, outFile);
fprintf('Saved figure to %s\n', outFile);
%=============================================================================
