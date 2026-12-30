%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
function add_venv_packages(executable)
  % Put the packages of a virtual environment first on the Python path.
  % Only for Nelson older than 2.1.0, which ignores the environment at run time.
  folder = fileparts(executable);
  if ~isfile([folder, '/pyvenv.cfg']) && ~isfile([fileparts(folder), '/pyvenv.cfg'])
    return
  end
  % -X utf8: keep non-ASCII characters of the path.
  [status, msg] = system(['"', executable, '" -X utf8 -c "import sysconfig; print(sysconfig.get_paths()[''purelib''])"']);
  if status ~= 0
    return
  end
  pyrun("import sys as __nelson_sys__");
  pyrun("if __nelson_venv__ not in __nelson_sys__.path: __nelson_sys__.path.insert(0, __nelson_venv__)", ...
    '__nelson_venv__', strtrim(msg));
end
%=============================================================================
