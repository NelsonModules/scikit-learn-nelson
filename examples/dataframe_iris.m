%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Load a dataset as a DataFrame and get a Nelson table with column names.
d = sklearn.datasets.load_iris('as_frame', true);
featureTable = d.data;
fprintf('Feature table: %d rows x %d columns\n', size(featureTable, 1), size(featureTable, 2));
disp('Columns:');
disp(featureTable.Properties.VariableNames);
disp('First rows:');
disp(featureTable(1:5, :));
%=============================================================================
