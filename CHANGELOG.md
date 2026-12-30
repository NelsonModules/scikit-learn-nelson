# Changelog

All notable changes to the scikit-learn toolbox for Nelson are documented here.

## [Unreleased]

### Fixed

- Nelson 2.0: a virtual environment selected with `pyenv` is now used at run
  time, so the packages installed by `sklearn.install()` are found. Nelson 2.1.0
  and later need no workaround.

## [1.1.1] - 2026-12-30

### Added

- `sklearn.remove_local_packages()`.
- `sklearn.install()` also installs pandas, used by `set_output` and DataFrame
  inputs.

### Changed

- When the Python environment cannot be written to, `sklearn.install()` puts
  scikit-learn and its dependencies in a folder of the user, without
  administrator rights.

### Fixed

- `module.json`: authors and repository are now carried into the registry entry.

## [1.1.0] - 2026-12-29

### Added

- Support for scikit-learn 1.10.0: `sklearn.impute.IterativeImputer` wrapper,
  `categorical_features` from plain Nelson arrays, help page and tests.
- Animations `animate_iterative_imputer.m`, `animate_categorical_forest.m` and
  `animate_elastic_net_path.m`.

### Changed

- A double `1` follows a float parameter default (use `int32(1)` for the
  integer), and a scalar `X` is one sample with one feature.
- Examples use `alpha` instead of the deprecated `C` of `LogisticRegression`.
- ONNX export needs `skl2onnx` 1.21.0 or later with scikit-learn 1.10.

### Removed

- `PassiveAggressiveClassifier` and `PassiveAggressiveRegressor`, removed by
  scikit-learn 1.10.

### Fixed

- Integer parameter grids and `validation_curve` ranges.
- Regenerating the wrappers deletes the ones that no longer exist.
- Repository URLs.
- A missing Python is reported as such (`sklearn:PythonNotFound`) by the build,
  the first use, `sklearn.install`, `sklearn.rebuild` and the diagnostics.

## [1.0.0] - 2026-08-23

### Added

- Initial release of the scikit-learn toolbox for Nelson, built on the Nelson
  Python engine and classdef.
