%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Cross-validate a model with several metrics and inspect the results as a table.
d = sklearn.datasets.load_wine();
model = sklearn.pipeline.make_pipeline(sklearn.preprocessing.StandardScaler(), ...
  sklearn.svm.SVC());
T = sklearn.crossvalidate(model, d.data, d.target, ...
  'cv', 5, 'scoring', {'accuracy', 'f1_macro'});
disp('Per-fold results:');
disp(T);
fprintf('Mean accuracy: %.3f\n', mean(T.test_accuracy));
fprintf('Mean f1 (macro): %.3f\n', mean(T.test_f1_macro));
%=============================================================================
