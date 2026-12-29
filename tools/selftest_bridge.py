# =============================================================================
# Copyright (c) 2026-present Allan CORNET (Nelson)
# =============================================================================
# This file is part of the scikit-learn toolbox for Nelson.
# =============================================================================
# LICENCE_BLOCK_BEGIN
# SPDX-License-Identifier: LGPL-3.0-or-later
# LICENCE_BLOCK_END
# =============================================================================
"""Standalone self-test of the Python bridge.

Runs without Nelson so it can guard the conversion logic in CI. It simulates
the values Nelson marshals (tagged arrays, cells) and checks the round-trips
and a real scikit-learn call.
"""
import array
import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                                "resources", "python"))
import nelson_sklearn_bridge as b  # noqa: E402


def wrap(values, shape):
    return {b.ARRAY_TAG: 1, "data": array.array("d", list(values)), "shape": array.array("d", shape)}


def check(name, cond):
    if not cond:
        raise AssertionError("FAILED: " + name)
    print("ok:", name)


def main():
    # column-major flatten of [[1,2],[3,4],[5,6]]
    X = wrap([1, 3, 5, 2, 4, 6], [3, 2])
    a = b.convert_in(X, "X")
    check("X shape", a.shape == (3, 2))
    check("X values", np.allclose(a, [[1, 2], [3, 4], [5, 6]]))

    y = wrap([1, 2, 3], [3, 1])
    check("y is 1-D", b.convert_in(y, "y").shape == (3,))

    check("integral scalar -> int", isinstance(b.convert_in(2.0, "any"), int))
    rf = "sklearn.ensemble.RandomForestRegressor"
    f = b.construct(rf, ["max_features", 1.0])
    check("float default keeps 1.0", isinstance(f.max_features, float))
    b.set_params(f, ["max_features", 1])
    check("integer stays integer", isinstance(f.max_features, int))
    check("scalar X is 2-D", b.convert_in(4.0, "X").shape == (1, 1))
    knn = b.construct("sklearn.neighbors.KNeighborsClassifier", [])
    g = b.construct("sklearn.model_selection.GridSearchCV",
                    [knn, {"n_neighbors": wrap([3, 5], [1, 2])}])
    check("integral grid -> ints",
          [type(v) for v in g.param_grid["n_neighbors"]] == [int, int])
    g = b.construct("sklearn.model_selection.GridSearchCV",
                    [f, [{"max_features": wrap([1, 5], [1, 2])}, {"n_estimators": 3.0}]])
    check("grid 1.0 follows float default",
          [type(v) for v in g.param_grid[0]["max_features"]] == [float, int])
    check("1-element grid -> list", g.param_grid[1]["n_estimators"] == [3])
    check("empty -> None", b.convert_in(array.array("d", []), "any") is None)

    # a real estimator lifecycle
    m = b.construct("sklearn.linear_model.LinearRegression", [])
    m = b.call_method_self(m, "fit", [X, y])
    coef = b.get_attribute(m, "coef_")
    check("coef is fortran ndarray", isinstance(coef, np.ndarray) and coef.flags["F_CONTIGUOUS"])
    check("coef values", np.allclose(np.asarray(coef).ravel(), [0.25, 0.25]))
    check("class_path", b.class_path(m) == "sklearn.linear_model.LinearRegression")

    # multi-output spread
    out = b.call_n("sklearn.model_selection.train_test_split",
                   [X, y, "test_size", 0.34, "random_state", 0], 4)
    check("spread 4 outputs", len(out) == 4)

    # metric
    acc = b.call("sklearn.metrics.accuracy_score",
                 [wrap([1, 0, 1], [3, 1]), wrap([1, 0, 0], [3, 1])])
    check("accuracy", abs(acc - 2 / 3) < 1e-9)

    # KMeans integer coercion
    k = b.construct("sklearn.cluster.KMeans",
                    ["n_clusters", 2.0, "n_init", 10.0, "random_state", 0.0])
    check("kmeans constructed", k.get_params()["n_clusters"] == 2)

    # split -> 1-based indices
    kf = b.construct("sklearn.model_selection.KFold", ["n_splits", 3.0])
    folds = b.split(kf, [wrap(list(range(6)), [6, 1])])
    allidx = np.sort(np.concatenate([np.asarray(f["test"]).ravel() for f in folds]))
    check("1-based split", allidx.min() == 1 and allidx.max() == 6)

    # raising call surfaces the real error (not swallowed)
    try:
        b.construct("sklearn.linear_model.DoesNotExist", [])
        raise SystemExit("expected an error for a bad path")
    except AttributeError:
        print("ok: bad path raises AttributeError")

    print("\nAll bridge self-tests passed (scikit-learn %s)." % b.sklearn_version())


if __name__ == "__main__":
    main()
