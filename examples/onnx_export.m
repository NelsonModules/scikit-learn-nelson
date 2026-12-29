%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Export a fitted model to ONNX for deployment outside Nelson.
% Requires the skl2onnx package (pip install skl2onnx onnx).
d = sklearn.datasets.load_iris();
model = sklearn.pipeline.make_pipeline(sklearn.preprocessing.StandardScaler(), ...
  sklearn.linear_model.LogisticRegression('max_iter', 1000));
fit(model, d.data, d.target);
%=============================================================================
try
  onnxBytes = sklearn.to_onnx(model, d.data(1, :));
  outFile = [tempdir(), 'iris_pipeline.onnx'];
  fid = fopen(outFile, 'wb');
  fwrite(fid, onnxBytes, 'uint8');
  fclose(fid);
  fprintf('Exported %d bytes to %s\n', numel(onnxBytes), outFile);
catch ex
  fprintf('ONNX export unavailable: %s\n', ex.message);
end
%=============================================================================
