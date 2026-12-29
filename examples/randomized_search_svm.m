%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Tune an SVM on the breast-cancer data with randomized hyper-parameter search.
%=============================================================================
d = sklearn.datasets.load_breast_cancer();
X = d.data;
y = d.target;
%=============================================================================
pipe = sklearn.pipeline.make_pipeline( ...
  sklearn.preprocessing.StandardScaler(), ...
  sklearn.svm.SVC());
%=============================================================================
% Sampling grid for the pipeline's SVC step.
distributions = struct();
distributions.svc__C = [0.1, 1, 10, 100];
distributions.svc__gamma = [1e-3, 1e-2, 1e-1, 1];
distributions.svc__kernel = {'rbf', 'poly'};
%=============================================================================
search = sklearn.model_selection.RandomizedSearchCV(pipe, distributions, ...
  'n_iter', 12, 'cv', 5, 'random_state', 0);
fit(search, X, y);
%=============================================================================
fprintf('Best cross-validation accuracy: %.3f\n', search.best_score_);
disp('Best hyper-parameters:');
disp(search.best_params_);
%=============================================================================
