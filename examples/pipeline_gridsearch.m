%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Standardize + logistic regression in a pipeline, tuned with GridSearchCV.
%=============================================================================
d = sklearn.datasets.load_iris();
X = d.data;
y = d.target;
%=============================================================================
pipe = sklearn.pipeline.make_pipeline( ...
  sklearn.preprocessing.StandardScaler(), ...
  sklearn.linear_model.LogisticRegression('max_iter', 1000));
%=============================================================================
grid = struct();
grid.logisticregression__alpha = [100, 10, 1, 0.1, 0.01];
%=============================================================================
search = sklearn.model_selection.GridSearchCV(pipe, grid, 'cv', 5);
fit(search, X, y);
%=============================================================================
fprintf('Best cross-validation score: %.3f\n', search.best_score_);
disp('Best parameters:');
disp(search.best_params_);
%=============================================================================
