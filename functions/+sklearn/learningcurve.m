%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function T = learningcurve(estimator, X, y, varargin)
  % Learning curve as a Nelson table (train size, mean/std of the train and
  % validation scores). Extra name/value pairs go to learning_curve.
  narginchk(3, inf);
  [sizes, trainScores, testScores] = sklearn.model_selection.learning_curve(estimator, X, y, varargin{:});
  T = table(sizes(:), mean(trainScores, 2), std(trainScores, 0, 2), ...
    mean(testScores, 2), std(testScores, 0, 2), ...
    'VariableNames', {'train_size', 'train_mean', 'train_std', 'val_mean', 'val_std'});
end
%=============================================================================
