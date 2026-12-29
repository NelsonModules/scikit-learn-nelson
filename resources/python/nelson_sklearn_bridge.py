# =============================================================================
# Copyright (c) 2026-present Allan CORNET (Nelson)
# =============================================================================
# This file is part of the scikit-learn toolbox for Nelson.
# =============================================================================
# LICENCE_BLOCK_BEGIN
# SPDX-License-Identifier: LGPL-3.0-or-later
# LICENCE_BLOCK_END
# =============================================================================
"""Bridge between Nelson and scikit-learn.

Nelson passes arrays through the buffer protocol, which drops vector shape (a
1xN row and an Nx1 column both arrive as a 1-D buffer). Non-scalar arrays are
wrapped in a dict tagged `nelsonArray` that carries the original size. This
module rebuilds the numpy arrays, calls scikit-learn, and converts results back
with a column-oriented Nelson convention. Called from +sklearn/+internal.
"""
import array as _array
import importlib
import inspect
import io
import numbers
import pickle

import numpy as np

ARRAY_TAG = "nelsonArray"
SPARSE_TAG = "nelsonSparse"

try:
    import scipy.sparse as _sp
except Exception:  # pragma: no cover - scipy ships with scikit-learn
    _sp = None


# -----------------------------------------------------------------------------
# resolution helpers
# -----------------------------------------------------------------------------
def resolve(path):
    """Resolve a dotted path such as sklearn.linear_model.Ridge.

    Import the longest importable prefix, then walk the remaining attributes.
    """
    parts = path.split(".")
    last_error = None
    for k in range(len(parts), 0, -1):
        module_name = ".".join(parts[:k])
        try:
            obj = importlib.import_module(module_name)
        except ImportError as exc:
            last_error = exc
            continue
        for attr in parts[k:]:
            obj = getattr(obj, attr)
        return obj
    if last_error is not None:
        raise last_error
    raise ImportError("cannot resolve '%s'" % path)


def is_estimator(obj):
    """True for a wrappable scikit-learn object.

    Any non-class instance with get_params: estimators, transformers, splitters
    and Gaussian-process kernels (including composites from * and +).
    """
    if inspect.isclass(obj):
        return False
    return callable(getattr(obj, "get_params", None))


def binop(name, a, b):
    """Apply a Python binary operator (used for composing kernels)."""
    import operator

    return getattr(operator, name)(a, b)


def sklearn_version():
    import sklearn

    return sklearn.__version__


# -----------------------------------------------------------------------------
# Nelson -> Python
# -----------------------------------------------------------------------------
def _is_buffer(value):
    return isinstance(value, (memoryview, _array.array))


def _coerce_scalar(value):
    """Map a Nelson scalar double to a Python scalar.

    scikit-learn rejects float hyper-parameters that must be int (n_clusters,
    random_state, ...), so an integral double is passed as int.
    """
    if isinstance(value, bool):
        return value
    if isinstance(value, float):
        if np.isnan(value) or np.isinf(value):
            return value
        if value.is_integer() and abs(value) < 2 ** 53:
            return int(value)
    return value


def _float_defaults(func):
    """Names of the parameters of func whose default value is a float."""
    try:
        params = inspect.signature(func).parameters.values()
    except (TypeError, ValueError):
        return set()
    return {p.name for p in params if isinstance(p.default, float)}


def _convert_param(value, name, float_names):
    """Convert the value of the parameter called name.

    Nelson cannot tell 1.0 from 1, and scikit-learn can: max_features=1.0 means
    all features, max_features=1 means one. A double 1 therefore follows the
    type of the default value. Nelson integers (int32(1)) stay integers.
    """
    if isinstance(value, float) and value == 1.0 and name in float_names:
        return value
    converted = convert_in(value, "X" if _looks_like_matrix(name) else "any")
    if name == "categorical_features":
        return _column_selector(converted)
    return converted


def _column_selector(value):
    """Columns given as Nelson values: 0-based indices, a logical mask, names.

    Doubles are not accepted by scikit-learn as indices, and a 1-element array
    arrives as a scalar.
    """
    if value is None or (isinstance(value, str) and value == "from_dtype"):
        return value
    a = np.atleast_1d(np.asarray(value))
    if a.dtype.kind == "f" and np.all(a == np.round(a)):
        a = a.astype(int)
    return a


def _float_names_for(estimator, key):
    """Float-default names of the object owning estimator parameter key.

    "step__name" belongs to the nested estimator "step".
    """
    prefix = key.rpartition("__")[0]
    if prefix:
        get_params = getattr(estimator, "get_params", None)
        estimator = get_params(deep=True).get(prefix) if get_params else None
    return _float_defaults(type(estimator))


def _convert_values(value, key, estimator):
    """Convert the candidate values of one hyper-parameter (grid, range).

    Nelson arrays are doubles: integral ones are passed as integers, each value
    following the same rule as a single parameter.
    """
    name = key.rpartition("__")[2]
    float_names = _float_names_for(estimator, key)
    if isinstance(value, (list, tuple)):
        return [_convert_param(v, name, float_names) for v in value]
    if isinstance(value, (str, numbers.Number)):
        # A 1-element array reaches Python as a scalar.
        return [_convert_param(value, name, float_names)]
    converted = convert_in(value, "any")
    if (
        isinstance(converted, np.ndarray)
        and converted.ndim == 1
        and converted.dtype.kind == "f"
        and np.all(np.isfinite(converted))
        and np.all(converted == np.round(converted))
    ):
        return [_convert_param(float(v), name, float_names) for v in converted]
    return converted


def _convert_grid(value, estimator):
    """Convert param_grid / param_distributions: a dict or a list of dicts."""
    if isinstance(value, (list, tuple)):
        return [_convert_grid(v, estimator) for v in value]
    if isinstance(value, dict):
        return {k: _convert_values(v, k, estimator) for k, v in value.items()}
    return convert_in(value, "any")


def convert_in(value, kind="any"):
    """Convert one value from Nelson.

    kind: 'X' keeps at least 2-D; 'y'/'any' collapse vectors to 1-D and turn
    integral scalars into ints.
    """
    if isinstance(value, dict):
        if ARRAY_TAG in value:
            return _unwrap_array(value, kind)
        if SPARSE_TAG in value:
            return _unwrap_sparse(value)
        return {k: convert_in(v, "any") for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [convert_in(v, "any") for v in value]
    if _is_buffer(value):
        a = np.asarray(value)
        if kind == "X":
            return np.atleast_2d(a)
        if a.size == 0:
            return None
        return a
    if isinstance(value, np.ndarray):
        if kind == "X":
            return np.atleast_2d(value)
        return value
    if isinstance(value, numbers.Number):
        if kind == "X":
            # One sample with one feature: predict(model, 4).
            return np.atleast_2d(value)
        return _coerce_scalar(value)
    return value


def _unwrap_array(wrapped, kind):
    data = wrapped["data"]
    shape = tuple(int(s) for s in np.atleast_1d(np.asarray(wrapped["shape"])))
    if isinstance(data, (list, tuple)):
        a = np.asarray(data, dtype=object if _has_str(data) else None)
    else:
        a = np.asarray(data)
    # Nelson serialises column-major; rebuild with Fortran order then let the
    # caller decide the final orientation.
    if a.size == int(np.prod(shape)) and a.size > 0:
        a = a.reshape(shape, order="F")
    elif a.size != int(np.prod(shape)):
        a = a.reshape(-1)
    if kind == "X":
        if a.ndim < 2:
            a = np.atleast_2d(a)
        return a
    # 'y' / 'any': collapse row/column vectors to 1-D
    if a.ndim == 2 and (shape[0] == 1 or shape[1] == 1):
        return a.reshape(-1)
    if a.size == 0:
        return None
    return a


def _has_str(seq):
    return any(isinstance(x, str) for x in seq)


def _unwrap_sparse(wrapped):
    """Rebuild a scipy sparse matrix from a Nelson sparse (1-based i/j/v)."""
    i = np.asarray(wrapped["i"], dtype=np.int64).ravel() - 1
    j = np.asarray(wrapped["j"], dtype=np.int64).ravel() - 1
    v = np.asarray(wrapped["v"]).ravel()
    m = int(wrapped["m"])
    n = int(wrapped["n"])
    if _sp is not None:
        return _sp.coo_matrix((v, (i, j)), shape=(m, n)).tocsr()
    dense = np.zeros((m, n), dtype=v.dtype if v.size else float)
    dense[i, j] = v
    return dense


def _param_names(func):
    try:
        sig = inspect.signature(func)
    except (TypeError, ValueError):
        return None, True
    names = []
    var_kw = False
    for p in sig.parameters.values():
        if p.kind is inspect.Parameter.VAR_KEYWORD:
            var_kw = True
        elif p.kind is inspect.Parameter.VAR_POSITIONAL:
            continue
        else:
            names.append(p.name)
    return names, var_kw


def _looks_like_matrix(param_name):
    return param_name in ("X", "Y") or param_name.startswith("X")


def split_args(func, args):
    """Split a flat argument list into positionals and name/value pairs.

    Leading values are positional. Parsing switches to name/value mode at the
    first string that names a keyword parameter of func.
    """
    args = list(args)
    names, var_kw = _param_names(func)
    known = set(names) if names is not None else set()
    positional = []
    i = 0
    n = len(args)
    while i < n:
        a = args[i]
        if isinstance(a, str) and (n - i) % 2 == 0:
            is_name = a in known or (var_kw and a.isidentifier())
            if is_name:
                break
        positional.append(a)
        i += 1
    kwargs = {}
    while i < n:
        key = args[i]
        if not isinstance(key, str):
            raise TypeError("name/value pairs expected after positional arguments.")
        kwargs[key] = args[i + 1]
        i += 2
    return positional, kwargs, names


def _convert_call_args(func, args):
    positional, kwargs, names = split_args(func, args)
    float_names = _float_defaults(func)
    # Arguments by name, to find the estimator a grid or a range applies to.
    named = dict(zip(names or [], positional))
    named.update(kwargs)

    def convert(name, value):
        if name in ("param_grid", "param_distributions"):
            return _convert_grid(value, named.get("estimator"))
        if name == "param_range" and isinstance(named.get("param_name"), str):
            return _convert_values(value, named["param_name"], named.get("estimator"))
        return _convert_param(value, name, float_names)

    converted = []
    for idx, value in enumerate(positional):
        if names is not None and idx < len(names):
            converted.append(convert(names[idx], value))
        else:
            converted.append(convert_in(value, "any"))
    ckwargs = {}
    for key, value in kwargs.items():
        ckwargs[key] = convert(key, value)
    return converted, ckwargs


# -----------------------------------------------------------------------------
# Python -> Nelson
# -----------------------------------------------------------------------------
def _is_pandas(value):
    t = type(value)
    return t.__module__.split(".")[0] == "pandas" and t.__name__ in ("DataFrame", "Series")


def convert_out(value, depth=0):
    """Convert a scikit-learn result into a value Nelson can decode."""
    if value is None or isinstance(value, (bool, int, float, complex, str, bytes)):
        return value
    if _is_pandas(value):
        # Keep DataFrame/Series objects; Nelson converts them with table().
        return value
    if isinstance(value, (memoryview, _array.array)):
        # A Nelson array returned by a pyfunction callback comes back as a
        # buffer; treat it as a numpy array.
        value = np.asarray(value)
    if isinstance(value, np.generic):
        return value.item()
    if isinstance(value, np.ndarray):
        if value.dtype == object:
            return [convert_out(v, depth + 1) for v in value.tolist()]
        if value.dtype.kind in "biufc":
            # A 1-D array is delivered as an N-by-1 column so the Nelson side
            # needs a single method conversion (no shape query). Nelson reads
            # buffers column-major, hence the Fortran-ordered copy.
            if value.ndim == 1:
                value = value.reshape(-1, 1)
            if value.dtype.kind == "b":
                return np.asfortranarray(value, dtype=np.bool_)
            return np.asfortranarray(value)
        if value.dtype.kind in "US":
            return [str(v) for v in value.ravel(order="F").tolist()]
        if value.ndim == 0:
            return convert_out(value.item(), depth + 1)
        return [convert_out(v, depth + 1) for v in value.tolist()]
    if _sp is not None and _sp.issparse(value):
        coo = value.tocoo()
        return {
            SPARSE_TAG: True,
            "i": np.asfortranarray(np.asarray(coo.row, dtype=np.float64) + 1.0),
            "j": np.asfortranarray(np.asarray(coo.col, dtype=np.float64) + 1.0),
            "v": np.asfortranarray(np.asarray(coo.data, dtype=np.float64)),
            "m": int(coo.shape[0]),
            "n": int(coo.shape[1]),
        }
    if is_estimator(value):
        return value
    if isinstance(value, dict):
        return {str(k): convert_out(v, depth + 1) for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [convert_out(v, depth + 1) for v in value]
    if inspect.isgenerator(value):
        return [convert_out(v, depth + 1) for v in value]
    if hasattr(value, "keys") and hasattr(value, "__getitem__"):
        try:
            return {str(k): convert_out(value[k], depth + 1) for k in value.keys()}
        except Exception:
            return value
    return value


# -----------------------------------------------------------------------------
# single dispatch entry point used by Nelson (+sklearn/+internal)
# -----------------------------------------------------------------------------
def route(spec):
    """Single entry point taking one container argument [op, arg1, ...].

    One positional argument avoids a python_engine quirk where a raising call is
    retried with a leading string promoted to a keyword, masking the real error.
    """
    spec = list(spec)
    op = spec[0]
    a = spec[1:]
    handlers = {
        "sklearn_version": lambda: sklearn_version(),
        "is_estimator": lambda: is_estimator(a[0]),
        "binop": lambda: binop(a[0], a[1], a[2]),
        "construct": lambda: construct(a[0], a[1]),
        "call": lambda: call(a[0], a[1]),
        "call_n": lambda: call_n(a[0], a[1], int(a[2])),
        "call_method": lambda: call_method(a[0], a[1], a[2]),
        "call_method_n": lambda: call_method_n(a[0], a[1], a[2], int(a[3])),
        "call_method_self": lambda: call_method_self(a[0], a[1], a[2]),
        "get_attribute": lambda: get_attribute(a[0], a[1]),
        "has_attribute": lambda: has_attribute(a[0], a[1]),
        "attribute_names": lambda: attribute_names(a[0]),
        "method_names": lambda: method_names(a[0]),
        "set_params": lambda: set_params(a[0], a[1]),
        "get_params": lambda: get_params(a[0], a[1] if len(a) > 1 else True),
        "is_fitted": lambda: is_fitted(a[0]),
        "repr_of": lambda: repr_of(a[0]),
        "class_path": lambda: class_path(a[0]),
        "split": lambda: split(a[0], a[1]),
        "clone": lambda: clone(a[0]),
        "pickle_dumps": lambda: pickle_dumps(a[0]),
        "pickle_loads": lambda: pickle_loads(a[0]),
        "save_file": lambda: save_file(a[0], a[1]),
        "load_file": lambda: load_file(a[0]),
        "capture_print": lambda: capture_print(a[0], a[1]),
        "doc": lambda: doc(a[0]),
        "cv_results": lambda: cv_results(a[0]),
        "make_scorer": lambda: make_scorer(a[0], a[1]),
        "make_scorer_callable": lambda: make_scorer_callable(a[0], a[1]),
        "to_onnx": lambda: to_onnx(a[0], a[1]),
        "all_estimators": lambda: all_estimators(a[0] if a else None),
    }
    if op not in handlers:
        raise ValueError("unknown bridge op: %r" % (op,))
    return handlers[op]()


# -----------------------------------------------------------------------------
# implementation functions
# -----------------------------------------------------------------------------
def call(path, args):
    """Call a module-level function and convert the result."""
    func = resolve(path)
    positional, kwargs = _convert_call_args(func, args)
    return convert_out(func(*positional, **kwargs))


def call_n(path, args, nargout):
    """Call a function and return nargout converted outputs.

    A returned tuple/list is spread across the outputs (train_test_split,
    make_blobs); a single value fills the first.
    """
    func = resolve(path)
    positional, kwargs = _convert_call_args(func, args)
    result = func(*positional, **kwargs)
    return _spread(result, nargout)


def _spread(result, nargout):
    nargout = int(nargout)
    if nargout <= 1:
        # A single requested output takes the first value of a multi-value
        # (tuple) return, e.g. X = make_blobs(...).
        if isinstance(result, tuple) and len(result) >= 1:
            return [convert_out(result[0])]
        return [convert_out(result)]
    if isinstance(result, tuple) and len(result) >= nargout:
        return [convert_out(result[k]) for k in range(nargout)]
    if isinstance(result, (list,)) and len(result) >= nargout:
        return [convert_out(result[k]) for k in range(nargout)]
    # not enough values: pad, first output holds the whole result
    out = [convert_out(result)]
    out.extend([None] * (nargout - 1))
    return out


def construct(path, args):
    """Instantiate an estimator/transformer/splitter class (no conversion)."""
    cls = resolve(path)
    positional, kwargs = _convert_call_args(cls, args)
    return cls(*positional, **kwargs)


def call_method(obj, name, args):
    method = getattr(obj, name)
    positional, kwargs = _convert_call_args(method, args)
    return convert_out(method(*positional, **kwargs))


def call_method_n(obj, name, args, nargout):
    method = getattr(obj, name)
    positional, kwargs = _convert_call_args(method, args)
    return _spread(method(*positional, **kwargs), nargout)


def call_method_self(obj, name, args):
    """Call a mutating method (fit, partial_fit) and return obj."""
    method = getattr(obj, name)
    positional, kwargs = _convert_call_args(method, args)
    method(*positional, **kwargs)
    return obj


def get_attribute(obj, name):
    return convert_out(getattr(obj, name))


def has_attribute(obj, name):
    return hasattr(obj, name)


def attribute_names(obj):
    """Public fitted-attribute names (public, trailing underscore)."""
    names = []
    for name in sorted(vars(obj)):
        if name.endswith("_") and not name.startswith("_"):
            names.append(name)
    return names


def method_names(obj):
    names = []
    for name in dir(type(obj)):
        if name.startswith("_"):
            continue
        attr = getattr(type(obj), name, None)
        if callable(attr):
            names.append(name)
    return names


def set_params(obj, args):
    # set_params(**params) declares no names: take the defaults from the class
    # that owns each parameter ("step__name" belongs to a nested estimator).
    _, raw, _ = split_args(obj.set_params, args)
    kwargs = {}
    for key, value in raw.items():
        name = key.rpartition("__")[2]
        kwargs[key] = _convert_param(value, name, _float_names_for(obj, key))
    obj.set_params(**kwargs)
    return obj


def get_params(obj, deep=True):
    return convert_out(obj.get_params(deep=bool(deep)))


def is_fitted(obj):
    try:
        from sklearn.utils.validation import check_is_fitted

        check_is_fitted(obj)
        return True
    except Exception:
        return False


def repr_of(obj):
    return repr(obj)


def class_path(obj):
    """Public dotted path of an object's type (skips private modules)."""
    t = type(obj)
    parts = [p for p in t.__module__.split(".") if not p.startswith("_")]
    return ".".join(parts + [t.__name__])


def split(obj, args):
    """Run a cross-validation splitter, returning 1-based index pairs."""
    positional, kwargs = _convert_call_args(obj.split, args)
    out = []
    for train, test in obj.split(*positional, **kwargs):
        out.append(
            convert_out(
                {
                    "train": np.asarray(train, dtype=np.float64) + 1.0,
                    "test": np.asarray(test, dtype=np.float64) + 1.0,
                }
            )
        )
    return out


def clone(obj):
    from sklearn.base import clone as _clone

    return _clone(obj)


def pickle_dumps(obj):
    return pickle.dumps(obj)


def pickle_loads(data):
    return pickle.loads(bytes(data))


def save_file(obj, filename):
    try:
        import joblib

        joblib.dump(obj, filename)
    except ImportError:
        with open(filename, "wb") as f:
            pickle.dump(obj, f)


def load_file(filename):
    try:
        import joblib

        return joblib.load(filename)
    except ImportError:
        with open(filename, "rb") as f:
            return pickle.load(f)


def capture_print(path, args):
    """Call a function that prints (``classification_report`` ...), return text."""
    import contextlib

    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        result = call(path, args)
    text = buf.getvalue()
    return text if text else result


def cv_results(obj):
    """cv_results_ of a fitted search estimator as a pandas DataFrame."""
    import pandas as pd

    df = pd.DataFrame(obj.cv_results_)
    if "params" in df.columns:
        df = df.drop(columns=["params"])
    return df


def make_scorer(metric_path, args):
    """Wrap a scikit-learn metric into a scorer for `scoring=`."""
    from sklearn.metrics import make_scorer as _make_scorer

    func = resolve(metric_path)
    _, kwargs = _convert_call_args(_make_scorer, args)
    return _make_scorer(func, **kwargs)


def make_scorer_callable(func, args):
    """Wrap a Nelson pyfunction into a scorer.

    The pyfunction is a signature-less builtin, so it is wrapped in a real
    Python metric(y_true, y_pred) that scikit-learn can introspect.
    """
    from sklearn.metrics import make_scorer as _make_scorer

    def metric(y_true, y_pred):
        return func(y_true, y_pred)

    _, kwargs = _convert_call_args(_make_scorer, args)
    return _make_scorer(metric, **kwargs)


def to_onnx(obj, args):
    """Serialise a fitted estimator to ONNX bytes (needs skl2onnx)."""
    from skl2onnx import to_onnx as _to_onnx

    positional, kwargs = _convert_call_args(_to_onnx, args)
    X = positional[0] if positional else kwargs.pop("X", None)
    model = _to_onnx(obj, X)
    return model.SerializeToString()


def doc(path):
    obj = resolve(path)
    return inspect.getdoc(obj) or ""


def all_estimators(type_filter=None):
    from sklearn.utils import all_estimators as _all

    tf = type_filter if type_filter else None
    return [[name, class_path_of_type(cls)] for name, cls in _all(type_filter=tf)]


def class_path_of_type(cls):
    parts = [p for p in cls.__module__.split(".") if not p.startswith("_")]
    return ".".join(parts + [cls.__name__])
