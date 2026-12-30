# scikit-learn for Nelson

Machine learning in Nelson with scikit-learn: estimators, metrics, datasets,
pipelines and model selection, through a simple, column-oriented API.

```matlab
d = sklearn.datasets.load_iris();
[Xtr, Xte, ytr, yte] = sklearn.model_selection.train_test_split(d.data, d.target, 'test_size', 0.3);
model = sklearn.svm.SVC('C', 1, 'kernel', 'rbf');
fit(model, Xtr, ytr);
accuracy = sklearn.metrics.accuracy_score(yte, predict(model, Xte))
```

This module is released under the LGPL-3.0-or-later license.

## Requirements

- Nelson >= 2.0.0 with the `python_engine` module.
- A Python environment (see `pyenv`) with **scikit-learn** (which pulls in
  **numpy**, **scipy** and **joblib** every dependency the toolbox uses).

### Python dependency handling

- **Without Python**: the toolbox never installs Python itself. The build and
  the first use raise `sklearn:PythonNotFound`; select an interpreter (3.10 or
  later) with `pyenv('Version', '<path to the python executable>')`.
- **At build time** (`builder.m`, also run by `nmm install <git-repo>`): the
  builder checks the Python environment and, if scikit-learn is missing,
  installs it automatically with pip before generating the wrappers. So a source
  install is self-sufficient as long as the Python environment allows pip.
- **When loading a distributed package** (`.nmz`): the module loads without
  needing Python (the wrappers are already generated inside the package). The
  Python environment is checked lazily on first use; if scikit-learn is not
  importable you get a clear `sklearn:NotAvailable` error telling you to run
  `sklearn.install()`. Loading never installs anything by itself.

### No write access to Python

When Python sits under `Program Files`, or is the system Python of Linux or
macOS, `sklearn.install()` installs scikit-learn, its dependencies and pandas into a
folder of your own (under `prefdir()`, about 330 MB). No administrator rights
are needed, and the Python environment is not modified. It needs `pip`.
`sklearn.remove_local_packages()` deletes that folder.

Check and install manually from Nelson at any time:

```matlab
sklearn.isavailable()   % true when ready
sklearn.install()       % installs scikit-learn, its dependencies and pandas with pip
sklearn.info()          % versions and diagnostics
```

## Install the module

From the Nelson package registry, then install scikit-learn if needed:

```matlab
nmm('install', 'sklearn', '1.1.1')
sklearn.install()
```

Or from the Git repository:

```matlab
nmm('install', 'https://github.com/NelsonModules/scikit-learn-nelson#main')
```

Or, from a local clone:

```matlab
run('builder.m')   % build the loader and the help
run('loader.m')    % load the module in the current session
```

## Usage

### Estimators

Every scikit-learn estimator has a generated wrapper that mirrors its dotted
name and returns a `sklearn.Estimator`:

```matlab
model = sklearn.linear_model.Ridge('alpha', 0.5);
fit(model, X, y);
yhat = predict(model, X);
coefficients = model.coef_;      % fitted attributes via dot access
model.alpha = 1.0;               % hyper-parameters via dot assignment
```

Common methods: `fit`, `predict`, `predict_proba`, `decision_function`,
`transform`, `fit_transform`, `fit_predict`, `inverse_transform`, `score`,
`get_params`, `set_params`, `attributes`, `methods`, `isfitted`, `invoke`,
`clone`. Discover objects with `sklearn.catalog(pattern)` and read their
docstrings with `sklearn.docstring(path)`, summarize one with
`sklearn.summary(model)`, and check the setup with `sklearn.doctor()`. Model
selection helpers return tables: `sklearn.cvtable`, `sklearn.crossvalidate`,
`sklearn.learningcurve`. After upgrading scikit-learn, run
`sklearn.rebuild()` to regenerate the wrappers for the new version.

### Functions

Metrics, datasets, model selection and preprocessing helpers are generated
function wrappers:

```matlab
acc = sklearn.metrics.accuracy_score(ytrue, ypred);
[Xtr, Xte, ytr, yte] = sklearn.model_selection.train_test_split(X, y, 'test_size', 0.25);
[X, y] = sklearn.datasets.make_blobs('n_samples', 300, 'centers', 3);
```

`sklearn.call('sklearn.<module>.<function>', ...)` calls any scikit-learn
function directly, and `sklearn.Estimator('sklearn.<module>.<Class>', ...)`
builds any estimator directly.

### Pipelines and model selection

```matlab
pipe = sklearn.pipeline.make_pipeline(sklearn.preprocessing.StandardScaler(), ...
                                      sklearn.linear_model.LogisticRegression('max_iter', 1000));
grid = struct(); grid.logisticregression__alpha = [10, 1, 0.1];
search = sklearn.model_selection.GridSearchCV(pipe, grid, 'cv', 5);
fit(search, X, y);
best = search.best_params_;
```

### Saving models

```matlab
sklearn.save(model, 'model.joblib');
model = sklearn.load('model.joblib');
% or the native Nelson save/load
save('model.nh5', 'model');
```

## Data conversion

Data is exchanged with a column-oriented convention: matrices keep their shape,
vectors come back as columns, integer-valued scalars are passed as Python
integers (except a `1` for a parameter whose default is a float), `[]` maps to `None`, dictionaries map to structs, lists of names map
to string arrays, sparse matrices stay sparse both ways, pandas DataFrames
(e.g. from `set_output('pandas')`) become Nelson tables with column names, and
cross-validation indices are 1-based. See the
*Data conversion* help page for the full tables.

## Coverage

The wrappers are generated from the installed scikit-learn by
`tools/generate.py` (currently 243 estimators and 289 functions from
scikit-learn 1.10.0). Re-run it after upgrading scikit-learn:

```bash
python tools/generate.py
```

## Examples

The `examples/` folder contains runnable scripts (see `examples/index.json`):
classification, clustering, model comparison, text classification, anomaly
detection, **plotting** examples (SVM decision boundary, PCA projection,
KMeans clusters, confusion-matrix heatmap, ROC curve, feature importances), a
custom SVM kernel computed in Nelson (`kernel='precomputed'`) and
**animations** that pre-compute their frames (getframe) and replay them
with `movie()` (`animate_kmeans.m`, `animate_sgd_boundary.m`,
`animate_svm_gamma.m`, `animate_learning_curve.m`), plus three showing
scikit-learn 1.10 features (`animate_iterative_imputer.m`,
`animate_categorical_forest.m`, `animate_elastic_net_path.m`). The plotting and animation examples need the
graphics module, so run them in the Nelson GUI (or `NelSon-adv-cli`), not in the
minimal `NelSon-cli`.

## Tests

```matlab
test_run('sklearn')
```

## Author

Allan CORNET (nelson.numerical.computation@gmail.com)
