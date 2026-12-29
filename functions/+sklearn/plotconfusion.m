%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function h = plotconfusion(ytrue, ypred)
  % Plot the confusion matrix of predictions as an annotated heatmap.
  narginchk(2, 2);
  C = sklearn.metrics.confusion_matrix(ytrue, ypred);
  h = figure();
  imagesc(C);
  colormap('hot');
  colorbar();
  axis('square');
  xlabel('predicted');
  ylabel('true');
  title('Confusion matrix');
  for i = 1:size(C, 1)
    for j = 1:size(C, 2)
      if C(i, j) > 0
        text(j, i, sprintf('%d', C(i, j)), 'HorizontalAlignment', 'center', ...
          'Color', [0.2 0.4 1.0]);
      end
    end
  end
end
%=============================================================================
