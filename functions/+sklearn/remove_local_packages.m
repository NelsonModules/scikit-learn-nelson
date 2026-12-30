%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function remove_local_packages()
  % Delete the packages that sklearn.install() put in your own folder.
  %
  %   sklearn.remove_local_packages()
  %
  % The Python environment itself is not touched.
  folder = [prefdir(), '/sklearn-python'];
  if ~isdir(folder)
    disp(_('There is no local Python package to remove.'));
    return
  end
  loaded = false;
  try
    loaded = logical(pyrun("import sys as __s__; __v__ = any(n in __s__.modules for n in ('numpy', 'scipy', 'sklearn'))", "__v__"));
  catch
  end
  if loaded
    error('sklearn:RestartRequired', '%s', ...
      _('scikit-learn is in use. Restart Nelson, then run this command before using the toolbox.'));
  end
  [status, msg] = rmdir(folder, 's');
  if ~status
    error('sklearn:RemoveFailed', '%s', [_('Could not remove the folder. Restart Nelson and try again.'), char(10), ...
      '  ', folder, char(10), msg]);
  end
  disp([_('Removed: '), folder]);
end
%=============================================================================
