%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function summary(model)
  % Print a short summary of an estimator: class, path, parameters and, once
  % fitted, its fitted attributes.
  narginchk(1, 1);
  if isfitted(model)
    state = 'fitted';
  else
    state = 'unfitted';
  end
  fprintf('%s  [%s]\n', model.ClassName, state);
  fprintf('  path   : %s\n', model.Path);
  p = get_params(model, false);
  fn = fieldnames(p);
  fprintf('  params :\n');
  for k = 1:numel(fn)
    v = p.(fn{k});
    if isempty(v)
      sv = '[]';
    elseif ischar(v)
      sv = v;
    elseif isstring(v) && isscalar(v)
      sv = char(v);
    elseif isnumeric(v) || islogical(v)
      sv = mat2str(v);
    else
      sv = class(v);
    end
    fprintf('    %s = %s\n', fn{k}, sv);
  end
  if isfitted(model)
    a = attributes(model);
    fprintf('  fitted : %s\n', char(strjoin(string(a), ', ')));
  end
end
%=============================================================================
