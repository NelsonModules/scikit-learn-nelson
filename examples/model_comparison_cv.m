%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Compare several classifiers with 5-fold cross-validation on the wine data.
%=============================================================================
d = sklearn.datasets.load_wine();
X = d.data;
y = d.target;
%=============================================================================
% Each candidate is a standardizing pipeline so scale-sensitive models are fair.
names = ["Logistic Regression", "Linear SVM", "RBF SVM", ...
         "Random Forest", "k-Nearest Neighbors"];
models = { ...
  sklearn.linear_model.LogisticRegression('max_iter', 5000), ...
  sklearn.svm.SVC('kernel', 'linear'), ...
  sklearn.svm.SVC('kernel', 'rbf'), ...
  sklearn.ensemble.RandomForestClassifier('n_estimators', 200, 'random_state', 0), ...
  sklearn.neighbors.KNeighborsClassifier('n_neighbors', 5)};
%=============================================================================
meanScore = zeros(numel(models), 1);
stdScore = zeros(numel(models), 1);
for k = 1:numel(models)
  pipe = sklearn.pipeline.make_pipeline(sklearn.preprocessing.StandardScaler(), models{k});
  scores = sklearn.model_selection.cross_val_score(pipe, X, y, 'cv', 5);
  meanScore(k) = mean(scores);
  stdScore(k) = std(scores);
end
%=============================================================================
[~, order] = sort(meanScore, 'descend');
disp('Cross-validated accuracy (best first):');
for k = 1:numel(order)
  i = order(k);
  fprintf('  %-22s %.3f +/- %.3f\n', names(i), meanScore(i), stdScore(i));
end
%=============================================================================
