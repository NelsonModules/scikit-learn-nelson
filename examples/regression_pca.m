%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% PCA dimensionality reduction followed by ridge regression.
%=============================================================================
d = sklearn.datasets.load_diabetes();
X = d.data;
y = d.target;
%=============================================================================
[Xtrain, Xtest, ytrain, ytest] = sklearn.model_selection.train_test_split( ...
  X, y, 'test_size', 0.25, 'random_state', 0);
%=============================================================================
pca = sklearn.decomposition.PCA('n_components', 5);
Ztrain = fit_transform(pca, Xtrain);
Ztest = transform(pca, Xtest);
fprintf('Explained variance (5 comps): %.3f\n', sum(pca.explained_variance_ratio_));
%=============================================================================
model = sklearn.linear_model.Ridge('alpha', 1.0);
fit(model, Ztrain, ytrain);
yhat = predict(model, Ztest);
%=============================================================================
r2 = sklearn.metrics.r2_score(ytest, yhat);
mse = sklearn.metrics.mean_squared_error(ytest, yhat);
fprintf('R2 score: %.3f\n', r2);
fprintf('MSE: %.3f\n', mse);
%=============================================================================
