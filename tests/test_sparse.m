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
% A transformer that returns a scipy sparse matrix comes back as a Nelson
% sparse matrix (exercises the sparse conversion branch of the bridge).
%=============================================================================
% OneHotEncoder returns a sparse matrix by default.
categories = [0; 1; 2; 1; 0];   % 5 samples, one categorical feature
enc = sklearn.preprocessing.OneHotEncoder();
S = fit_transform(enc, categories);
assert_istrue(issparse(S));
assert_isequal(size(S), [5, 3]);
% exactly one active category per row
assert_isequal(full(sum(S, 2)), ones(5, 1));
% the dense one-hot encoding is as expected
expected = [1 0 0; 0 1 0; 0 0 1; 0 1 0; 1 0 0];
assert_isequal(full(S), expected);
%=============================================================================
% A dense request (sparse_output = false) returns a dense matrix instead.
encDense = sklearn.preprocessing.OneHotEncoder('sparse_output', false);
D = fit_transform(encDense, categories);
assert_isfalse(issparse(D));
assert_isequal(D, expected);
%=============================================================================
% TfidfVectorizer.transform also returns a sparse matrix.
docs = ["the quick brown fox"; "the lazy dog"; "quick brown dog"];
vec = sklearn.feature_extraction.text.TfidfVectorizer();
fit(vec, docs);
T = transform(vec, docs);
assert_istrue(issparse(T));
assert_isequal(size(T, 1), 3);
assert_istrue(nnz(T) > 0);
%=============================================================================
