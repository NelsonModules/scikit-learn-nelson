%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
classdef Estimator < handle
  % sklearn.Estimator  Nelson wrapper around a scikit-learn estimator.
  %
  % An Estimator holds a live Python estimator object and exposes a Nelson
  % interface: fit(model, X, y), predict(model, X), transform(model, X), ...
  % Fitted attributes are read with dot access (model.coef_, model.labels_) and
  % hyper-parameters are set with dot assignment (model.alpha = 0.5).
  %
  % Create one with a generated wrapper (recommended) or directly:
  %   m = sklearn.linear_model.Ridge('alpha', 0.5);
  %   m = sklearn.Estimator('sklearn.svm.SVC', 'C', 1, 'kernel', 'rbf');
  %
  % See also: sklearn.call, sklearn.save, sklearn.load.
  properties (SetAccess = private)
    PyObject   % the underlying Python estimator object (py.* handle)
  end
  properties (Dependent)
    Path       % full dotted path, e.g. 'sklearn.linear_model.Ridge'
    ClassName  % leaf class name, e.g. 'Ridge'
  end

  methods
    function obj = Estimator(pathOrPyObject, varargin)
      if nargin == 0
        error('sklearn:InvalidArgumentEstimatorPathPythonObject', 'An estimator path or Python object is required.');
      end
      if ischar(pathOrPyObject) || (isstring(pathOrPyObject) && isscalar(pathOrPyObject))
        args = sklearn.internal.args_topy(varargin);
        obj.PyObject = sklearn.internal.dispatch('construct', char(pathOrPyObject), args);
      else
        % Wrap an existing Python estimator object.
        obj.PyObject = pathOrPyObject;
        if ~isempty(varargin)
          error('sklearn:InvalidArgumentNoExtraArgumentsAllowed', 'No extra arguments allowed when wrapping a Python object.');
        end
      end
    end

    % --- dependent properties -------------------------------------------------
    function value = get.Path(obj)
      value = char(sklearn.internal.dispatch('class_path', obj.PyObject));
    end

    function value = get.ClassName(obj)
      p = obj.Path;
      parts = strsplit(p, '.');
      value = parts{end};
    end

    % --- estimator API --------------------------------------------------------
    function obj = fit(obj, varargin)
      % Train in place: fit(model, X) or fit(model, X, y).
      obj.callSelf('fit', varargin);
    end

    function obj = partial_fit(obj, varargin)
      obj.callSelf('partial_fit', varargin);
    end

    function varargout = predict(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('predict', varargin{:});
    end

    function varargout = predict_proba(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('predict_proba', varargin{:});
    end

    function varargout = predict_log_proba(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('predict_log_proba', varargin{:});
    end

    function varargout = decision_function(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('decision_function', varargin{:});
    end

    function varargout = transform(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('transform', varargin{:});
    end

    function varargout = inverse_transform(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('inverse_transform', varargin{:});
    end

    function varargout = fit_transform(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('fit_transform', varargin{:});
    end

    function varargout = fit_predict(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('fit_predict', varargin{:});
    end

    function varargout = score(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('score', varargin{:});
    end

    function varargout = score_samples(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('score_samples', varargin{:});
    end

    function varargout = get_feature_names_out(obj, varargin)
      [varargout{1:nargout}] = obj.invoke('get_feature_names_out', varargin{:});
    end

    function splits = split(obj, varargin)
      % Run a CV splitter. Returns a struct array with 1-based 'train' and
      % 'test' index columns.
      args = sklearn.internal.args_topy(varargin);
      res = sklearn.internal.dispatch('split', obj.PyObject, args);
      resCell = res.cell();
      n = numel(resCell);
      trainField = cell(n, 1);
      testField = cell(n, 1);
      for k = 1:n
        s = sklearn.internal.frompy(resCell{k});
        trainField{k} = s.train;
        testField{k} = s.test;
      end
      splits = struct('train', trainField, 'test', testField);
    end

    function params = get_params(obj, varargin)
      % Struct of hyper-parameters.
      deep = true;
      if ~isempty(varargin)
        deep = logical(varargin{1});
      end
      res = sklearn.internal.dispatch('get_params', obj.PyObject, deep);
      params = sklearn.internal.frompy(res);
    end

    function obj = set_params(obj, varargin)
      % Update hyper-parameters from name/value pairs.
      args = sklearn.internal.args_topy(varargin);
      sklearn.internal.dispatch('set_params', obj.PyObject, args);
    end

    function varargout = invoke(obj, methodName, varargin)
      % Call any estimator method by name.
      args = sklearn.internal.args_topy(varargin);
      no = max(nargout, 1);
      res = sklearn.internal.dispatch('call_method_n', obj.PyObject, char(methodName), args, int32(no));
      resCell = res.cell();
      varargout = cell(1, no);
      for k = 1:no
        varargout{k} = sklearn.internal.frompy(resCell{k});
      end
    end

    function tf = isfitted(obj)
      % True once the estimator has been fitted.
      tf = logical(sklearn.internal.dispatch('is_fitted', obj.PyObject));
    end

    function names = attributes(obj)
      % Names of fitted attributes (ending with '_').
      names = sklearn.internal.frompy(sklearn.internal.dispatch('attribute_names', obj.PyObject));
    end

    function names = methods(obj)
      % Names of the estimator's callable methods.
      names = sklearn.internal.frompy(sklearn.internal.dispatch('method_names', obj.PyObject));
    end

    function tf = hasattr(obj, name)
      tf = logical(sklearn.internal.dispatch('has_attribute', obj.PyObject, char(name)));
    end

    function value = getattr(obj, name)
      % Read any Python attribute, converted to a Nelson value.
      obj.checkExists(name);
      res = sklearn.internal.dispatch('get_attribute', obj.PyObject, char(name));
      value = sklearn.internal.frompy(res);
    end

    function c = clone(obj)
      % Unfitted clone (sklearn.base.clone). Self-contained so a qualified
      % sklearn.clone(model) does not recurse into this method.
      newObj = sklearn.internal.dispatch('clone', obj.PyObject);
      c = sklearn.Estimator(newObj);
    end

    function c = copy(obj)
      c = obj.clone();
    end

    function r = char(obj)
      r = char(sklearn.internal.dispatch('repr_of', obj.PyObject));
    end

    function disp(obj)
      if isscalar(obj)
        state = ' (unfitted)';
        try
          if obj.isfitted()
            state = ' (fitted)';
          end
        catch
          state = '';
        end
        fprintf('  sklearn.Estimator%s : %s\n\n', state, obj.char());
      else
        fprintf('  %s array of sklearn.Estimator\n\n', mat2str(size(obj)));
      end
    end

    function display(obj, name)
      if nargin > 1 && ~isempty(name)
        fprintf('\n%s =\n\n', name);
      end
      disp(obj);
    end

    % --- operators (compose Gaussian-process kernels) ---
    function r = mtimes(a, b)
      % Product of two kernels (or a scalar and a kernel).
      r = sklearn.internal.binop('mul', a, b);
    end

    function r = plus(a, b)
      % Sum of two kernels.
      r = sklearn.internal.binop('add', a, b);
    end

    function r = mpower(a, b)
      % Kernel raised to a scalar power.
      r = sklearn.internal.binop('pow', a, b);
    end

    function r = power(a, b)
      % Kernel raised to a scalar power.
      r = sklearn.internal.binop('pow', a, b);
    end

    % --- dot indexing hooks ---------------------------------------------------
    function value = dotReference(obj, name)
      % Read a fitted attribute or hyper-parameter as model.name.
      value = obj.getattr(name);
    end

    function dotAssign(obj, name, value)
      % Assign a hyper-parameter as model.name = value.
      obj.set_params(char(name), value);
    end

    % --- persistence (save/load) ---------------------------------------------
    function data = saveObjectImpl(obj)
      % Serialise to bytes so a plain Nelson save() keeps the fitted model.
      raw = sklearn.internal.dispatch('pickle_dumps', obj.PyObject);
      data = struct('pickle', uint8(raw));
    end
  end

  methods (Static)
    function obj = loadObjectImpl(data)
      pyObj = sklearn.internal.dispatch('pickle_loads', uint8(data.pickle));
      obj = sklearn.Estimator(pyObj);
    end
  end

  methods (Access = private)
    function callSelf(obj, methodName, argsCell)
      args = sklearn.internal.args_topy(argsCell);
      sklearn.internal.dispatch('call_method_self', obj.PyObject, methodName, args);
    end

    function checkExists(obj, name)
      if ~obj.hasattr(name)
        error('sklearn:UnknownAttribute', ...
          sprintf(_('''%s'' has no attribute or parameter ''%s''. It may require fitting first.'), ...
          obj.ClassName, char(name)));
      end
    end
  end
end
%=============================================================================
