%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% <--PYTHON ENVIRONMENT REQUIRED-->
%=============================================================================
if ~ismodule('sklearn')
  run([fileparts(nfilename('fullpathext')), '/../loader.m']);
end
%=============================================================================
if ~sklearn.isavailable()
  skip_testsuite(true, 'scikit-learn not available in the Python environment.')
end
%=============================================================================
% Sparse input is passed to scikit-learn without densifying, and a sparse
% output comes back as a Nelson sparse matrix.
Xs = sparse([1 0 2; 0 3 0; 4 0 5]);
scaler = sklearn.preprocessing.MaxAbsScaler();
Y = fit_transform(scaler, Xs);
assert_istrue(issparse(Y));
assert_isequal(size(Y), [3, 3]);
assert_isapprox(full(Y), [0.25 0 0.4; 0 1 0; 1 0 1], 1e-12);
%=============================================================================
% A transformer configured with set_output('pandas') returns a Nelson table
% that keeps the feature names.
d = sklearn.datasets.load_iris();
scaler2 = sklearn.preprocessing.StandardScaler();
invoke(scaler2, 'set_output', 'transform', 'pandas');
fit(scaler2, d.data);
T = transform(scaler2, d.data);
assert_istrue(istable(T));
assert_isequal(numel(T.Properties.VariableNames), 4);
assert_isequal(size(T, 1), size(d.data, 1));
%=============================================================================
