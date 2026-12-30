%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function tf = importable(executable, folder)
  % True when what sklearn.install() installs can be imported, with 'folder'
  % first on the Python path.
  code = 'import sklearn, numpy, pandas';
  argument = '';
  if ~isempty(folder)
    code = ['import sys; sys.path.insert(0, sys.argv[1]); ', code];
    argument = [' "', folder, '"'];
  end
  [status, ~] = system(['"', executable, '" -c "', code, '"', argument]);
  tf = (status == 0);
end
%=============================================================================
