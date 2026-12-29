%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function h = plotroc(ytrue, scores)
  % Plot the ROC curve and AUC for binary-classifier scores.
  narginchk(2, 2);
  [fpr, tpr] = sklearn.metrics.roc_curve(ytrue, scores);
  auc = sklearn.metrics.roc_auc_score(ytrue, scores);
  h = figure();
  plot(fpr, tpr, 'b-', 'LineWidth', 2);
  hold('on');
  plot([0 1], [0 1], 'k--');
  xlabel('false positive rate');
  ylabel('true positive rate');
  title(sprintf('ROC curve (AUC = %.3f)', auc));
  legend('classifier', 'chance', 'Location', 'southeast');
  axis([0 1 0 1]);
end
%=============================================================================
