import os
from xml.sax.saxutils import escape

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "help", "en_US", "xml")


def page(keyword, short, syntax, params, out_name, out_desc, desc_paras, example, see_also, fname):
    P = ['<?xml version="1.0" encoding="UTF-8" ?>', "<xmldoc>",
         "  <copyright>SAME AS NELSON SOFTWARE</copyright>",
         "  <language>en_US</language>",
         "  <keyword>%s</keyword>" % keyword,
         "  <short_description>%s</short_description>" % escape(short),
         "  <syntax>"]
    for s in syntax:
        P.append("    <syntax_item>%s</syntax_item>" % escape(s))
    P.append("  </syntax>")
    P.append("  <param_input>")
    for nm, ds in params:
        P.append("    <param_input_item>")
        P.append("      <param_name>%s</param_name>" % escape(nm))
        P.append("      <param_description>%s</param_description>" % escape(ds))
        P.append("    </param_input_item>")
    P.append("  </param_input>")
    P.append("  <param_output>")
    P.append("    <param_output_item>")
    P.append("      <param_name>%s</param_name>" % escape(out_name))
    P.append("      <param_description>%s</param_description>" % escape(out_desc))
    P.append("    </param_output_item>")
    P.append("  </param_output>")
    P.append("  <description>")
    for para in desc_paras:
        P.append("    <p>%s</p>" % para)
    P.append("  </description>")
    P.append("  <used_function />")
    P.append("  <bibliography />")
    P.append("  <examples>")
    P.append("    <example_item>")
    P.append("      <example_item_type>nelson</example_item_type>")
    P.append("      <example_item_description />")
    P.append("      <example_item_data><![CDATA[%s]]></example_item_data>" % example)
    P.append("    </example_item>")
    P.append("  </examples>")
    P.append("  <see_also>")
    for lk, txt in see_also:
        P.append("    <see_also_item>")
        P.append('      <link linkend="%s">%s</link>' % (lk, txt))
        P.append("    </see_also_item>")
    P.append("  </see_also>")
    P.append("  <history>")
    P.append("    <history_item>")
    P.append("      <history_version>1.0.0</history_version>")
    P.append("      <history_description>initial version</history_description>")
    P.append("    </history_item>")
    P.append("  </history>")
    P.append("  <authors><author_item>Allan CORNET</author_item></authors>")
    P.append("</xmldoc>")
    with open(os.path.join(OUT, fname), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(P) + "\n")


page("sklearn.call", "Call a scikit-learn module-level function.",
     ["result = sklearn.call(functionPath, ...)",
      "[a, b, ...] = sklearn.call(functionPath, ...)"],
     [("functionPath", "the full dotted path of the function, e.g. 'sklearn.metrics.f1_score'."),
      ("...", "positional arguments and name/value pairs forwarded to the function.")],
     "result", "the converted result. Multiple outputs are supported (tuples are spread).",
     ["<b>sklearn.call</b> invokes any scikit-learn module-level function by its dotted path and converts the result to a Nelson value. Functions that return several values (such as <b>train_test_split</b> or <b>make_blobs</b>) fill several outputs. The generated function wrappers (e.g. <b>sklearn.metrics.accuracy_score</b>) forward here."],
     "acc = sklearn.call('sklearn.metrics.accuracy_score', [1;0;1], [1;0;0])",
     [("${sklearn}capture", "sklearn.capture"), ("${sklearn}Estimator", "sklearn.Estimator")],
     "call.xml")

page("sklearn.capture", "Call a scikit-learn function and capture its printed text.",
     ["text = sklearn.capture(functionPath, ...)"],
     [("functionPath", "the full dotted path of the function."),
      ("...", "arguments forwarded to the function.")],
     "text", "the text the function printed to standard output.",
     ["<b>sklearn.capture</b> runs a scikit-learn function that prints to standard output (for example <b>classification_report</b>) and returns the printed text as a character vector."],
     "% rep = sklearn.capture('sklearn.metrics.classification_report', ytrue, ypred)",
     [("${sklearn}call", "sklearn.call")],
     "capture.xml")

page("sklearn.version", "Version of scikit-learn used by the toolbox.",
     ["v = sklearn.version()"], [],
     "v", "the scikit-learn version string.",
     ["<b>sklearn.version</b> returns the version of scikit-learn installed in the Nelson Python environment."],
     "v = sklearn.version()",
     [("${sklearn}isavailable", "sklearn.isavailable"), ("${sklearn}install", "sklearn.install")],
     "version.xml")

page("sklearn.isavailable", "Check whether scikit-learn is available.",
     ["tf = sklearn.isavailable()"], [],
     "tf", "true if scikit-learn can be imported in the Python environment.",
     ["<b>sklearn.isavailable</b> returns true when scikit-learn (and numpy) can be imported through the Nelson Python engine, and false otherwise."],
     "tf = sklearn.isavailable()",
     [("${sklearn}install", "sklearn.install"), ("${sklearn}version", "sklearn.version")],
     "isavailable.xml")

page("sklearn.install", "Install scikit-learn in the Python environment.",
     ["sklearn.install()", "sklearn.install(pipFlag, ...)"],
     [("pipFlag", "optional extra flags forwarded to pip, e.g. '--upgrade'.")],
     "none", "installs or upgrades scikit-learn with pip.",
     ["<b>sklearn.install</b> installs (or upgrades) scikit-learn, its dependencies and pandas with pip, using the interpreter reported by <b>pyenv</b>. When that Python cannot be written to, the packages go to a folder of your own, under the Nelson preferences folder; <b>sklearn.remove_local_packages</b> deletes it. Restart Nelson if scikit-learn was already imported."],
     "% sklearn.install()",
     [("${sklearn}isavailable", "sklearn.isavailable")],
     "install.xml")

page("sklearn.save", "Save a fitted estimator to disk.",
     ["sklearn.save(model, filename)"],
     [("model", "a sklearn.Estimator."), ("filename", "destination file name.")],
     "none", "writes the estimator to disk (joblib if available, otherwise pickle).",
     ["<b>sklearn.save</b> serialises a fitted estimator to a file. A sklearn.Estimator can also be saved with the native Nelson <b>save</b> function."],
     "% sklearn.save(model, 'model.joblib')",
     [("${sklearn}load", "sklearn.load")],
     "save.xml")

page("sklearn.load", "Load an estimator from disk.",
     ["model = sklearn.load(filename)"],
     [("filename", "a file written by sklearn.save.")],
     "model", "the loaded sklearn.Estimator.",
     ["<b>sklearn.load</b> loads an estimator previously written with <b>sklearn.save</b>."],
     "% model = sklearn.load('model.joblib')",
     [("${sklearn}save", "sklearn.save")],
     "load.xml")

page("sklearn.clone", "Clone an estimator.",
     ["c = sklearn.clone(model)"],
     [("model", "a sklearn.Estimator.")],
     "c", "an unfitted clone of the estimator, with the same hyper-parameters.",
     ["<b>sklearn.clone</b> returns an unfitted copy of an estimator with the same hyper-parameters, using <b>sklearn.base.clone</b>."],
     "% c = sklearn.clone(model)",
     [("${sklearn}Estimator", "sklearn.Estimator")],
     "clone.xml")

page("sklearn.info", "Diagnostic information about the toolbox and its environment.",
     ["sklearn.info()", "s = sklearn.info()"], [],
     "s", "a struct with the scikit-learn, numpy, scipy and python versions and the wrapper counts.",
     ["<b>sklearn.info</b> prints (or returns as a struct) the versions of scikit-learn, numpy and scipy, the Python executable in use, and the number of generated estimator and function wrappers. Useful when reporting an issue."],
     "sklearn.info()",
     [("${sklearn}version", "sklearn.version"), ("${sklearn}catalog", "sklearn.catalog")],
     "info.xml")

page("sklearn.catalog", "List the available scikit-learn wrappers.",
     ["names = sklearn.catalog()", "names = sklearn.catalog(pattern)", "names = sklearn.catalog(pattern, kind)"],
     [("pattern", "optional case-insensitive substring to filter the dotted paths."),
      ("kind", "'all' (default), 'estimators' or 'functions'.")],
     "names", "a string array of matching dotted paths (sorted).",
     ["<b>sklearn.catalog</b> returns the dotted paths of the generated wrappers, optionally filtered by a substring and by kind. Use it to discover the available estimators and functions, e.g. <b>sklearn.catalog('Forest')</b> or <b>sklearn.catalog('roc', 'functions')</b>."],
     "sklearn.catalog('Ridge')",
     [("${sklearn}info", "sklearn.info"), ("${sklearn}Estimator", "sklearn.Estimator")],
     "catalog.xml")

page("sklearn.docstring", "Return the scikit-learn docstring of an object.",
     ["s = sklearn.docstring(path)"],
     [("path", "the full dotted path of an estimator or function.")],
     "s", "the docstring as a character vector.",
     ["<b>sklearn.docstring</b> returns the scikit-learn docstring of an estimator or function, for quick reference from Nelson."],
     "s = sklearn.docstring('sklearn.svm.SVC')",
     [("${sklearn}catalog", "sklearn.catalog"), ("${sklearn}info", "sklearn.info")],
     "docstring.xml")

page("sklearn.remove_local_packages", "Delete the Python packages installed in your own folder.",
     ["sklearn.remove_local_packages()"], [],
     "none", "deletes the folder filled by sklearn.install().",
     ["<b>sklearn.remove_local_packages</b> deletes the packages that <b>sklearn.install</b> put in your own folder. The Python environment is not touched. Restart Nelson first if scikit-learn was already imported."],
     "% sklearn.remove_local_packages()",
     [("${sklearn}install", "sklearn.install")],
     "remove_local_packages.xml")

page("sklearn.rebuild", "Regenerate the wrappers for the installed scikit-learn.",
     ["sklearn.rebuild()"], [],
     "none", "regenerates the estimator and function wrappers on disk.",
     ["<b>sklearn.rebuild</b> regenerates the wrappers against the scikit-learn currently installed in the Python environment. Use it after upgrading scikit-learn, or on a distributed package whose wrappers were generated for another version. Run <b>clear classes</b> afterwards to pick up new estimators."],
     "sklearn.rebuild()",
     [("${sklearn}info", "sklearn.info"), ("${sklearn}install", "sklearn.install")],
     "rebuild.xml")

page("sklearn.lasttraceback", "Full Python traceback of the last error.",
     ["s = sklearn.lasttraceback()"], [],
     "s", "the full traceback text of the last scikit-learn error.",
     ["<b>sklearn.lasttraceback</b> returns the complete Python traceback of the last error raised through the toolbox; the visible error message keeps only its last line."],
     "s = sklearn.lasttraceback()",
     [("${sklearn}info", "sklearn.info")],
     "lasttraceback.xml")

page("sklearn.cvtable", "Cross-validation results of a search as a table.",
     ["T = sklearn.cvtable(search)"],
     [("search", "a fitted GridSearchCV or RandomizedSearchCV estimator.")],
     "T", "a Nelson table of the cv_results_, sorted by rank.",
     ["<b>sklearn.cvtable</b> returns the cross-validation results of a fitted search estimator as a Nelson table (one row per parameter combination), sorted by rank."],
     "T = sklearn.cvtable(search)",
     [("${sklearn}scorer", "sklearn.scorer")],
     "cvtable.xml")

page("sklearn.scorer", "Build a scorer for the 'scoring' argument.",
     ["sc = sklearn.scorer(metricPath, name, value, ...)",
      "sc = sklearn.scorer(@(ytrue, ypred) score)"],
     [("metricPath", "dotted path of a metric, e.g. 'sklearn.metrics.f1_score'."),
      ("@(ytrue, ypred) score", "a Nelson function computing the score (n_jobs = 1 only)."),
      ("name, value", "extra arguments forwarded to make_scorer / the metric.")],
     "sc", "a scorer object to pass as the 'scoring' argument.",
     ["<b>sklearn.scorer</b> builds a scorer for the 'scoring' argument of GridSearchCV, cross_validate, ... from either a scikit-learn metric path or a Nelson function handle @(ytrue, ypred) -> score. A Nelson metric is called back by scikit-learn during scoring (Python -> Nelson callback), which requires single-threaded execution (n_jobs = 1)."],
     "sc = sklearn.scorer(@(yt, yp) mean(yt == yp))",
     [("${sklearn}cvtable", "sklearn.cvtable"), ("${sklearn}functiontransformer", "sklearn.functiontransformer")],
     "scorer.xml")

page("sklearn.functiontransformer", "Transformer whose transform is a Nelson function.",
     ["t = sklearn.functiontransformer(@(X) newX, name, value, ...)"],
     [("@(X) newX", "a Nelson function transforming the matrix X (n_jobs = 1 only)."),
      ("name, value", "extra arguments forwarded to FunctionTransformer.")],
     "t", "a sklearn.Estimator (FunctionTransformer) usable in a pipeline.",
     ["<b>sklearn.functiontransformer</b> builds a scikit-learn FunctionTransformer whose transform is a Nelson function @(X) -> newX. The function is called back by scikit-learn (Python -> Nelson), so it requires single-threaded execution (n_jobs = 1)."],
     "t = sklearn.functiontransformer(@(X) log1p(X))",
     [("${sklearn}scorer", "sklearn.scorer")],
     "functiontransformer.xml")

page("sklearn.summary", "Print a short summary of an estimator.",
     ["sklearn.summary(model)"],
     [("model", "a sklearn.Estimator.")],
     "none", "prints class, path, parameters and fitted attributes.",
     ["<b>sklearn.summary</b> prints a short summary of an estimator: its class, dotted path, hyper-parameters and, once fitted, its fitted attributes."],
     "sklearn.summary(model)",
     [("${sklearn}Estimator", "sklearn.Estimator")],
     "summary.xml")

page("sklearn.doctor", "Diagnose the toolbox setup.",
     ["sklearn.doctor()"], [],
     "none", "prints the Python environment, versions and wrapper status.",
     ["<b>sklearn.doctor</b> reports the Python environment, the scikit-learn, numpy and scipy versions, the number of wrappers, and whether the wrappers match the installed scikit-learn (suggesting sklearn.rebuild() otherwise)."],
     "sklearn.doctor()",
     [("${sklearn}info", "sklearn.info"), ("${sklearn}rebuild", "sklearn.rebuild")],
     "doctor.xml")

page("sklearn.learningcurve", "Learning curve as a table.",
     ["T = sklearn.learningcurve(estimator, X, y, ...)"],
     [("estimator", "a sklearn.Estimator."), ("X, y", "training data and target."),
      ("...", "extra name/value pairs forwarded to learning_curve.")],
     "T", "a table with train_size and the mean/std of the train and validation scores.",
     ["<b>sklearn.learningcurve</b> computes a learning curve and returns it as a Nelson table (train size, mean and std of the training and validation scores)."],
     "T = sklearn.learningcurve(model, X, y, 'cv', 5)",
     [("${sklearn}crossvalidate", "sklearn.crossvalidate")],
     "learningcurve.xml")

page("sklearn.crossvalidate", "Cross-validate an estimator into a table.",
     ["T = sklearn.crossvalidate(estimator, X, y, ...)"],
     [("estimator", "a sklearn.Estimator."), ("X, y", "data and target."),
      ("...", "extra name/value pairs forwarded to cross_validate.")],
     "T", "a table with one row per fold and one column per metric and timing.",
     ["<b>sklearn.crossvalidate</b> runs cross_validate and returns the results as a Nelson table (one row per fold; columns for each score and timing)."],
     "T = sklearn.crossvalidate(model, X, y, 'cv', 5, 'scoring', {'accuracy', 'f1_macro'})",
     [("${sklearn}learningcurve", "sklearn.learningcurve")],
     "crossvalidate.xml")

page("sklearn.to_onnx", "Export a fitted estimator to ONNX.",
     ["bytes = sklearn.to_onnx(model, X)"],
     [("model", "a fitted sklearn.Estimator."), ("X", "a representative input used to infer the input type.")],
     "bytes", "the ONNX model as a uint8 vector.",
     ["<b>sklearn.to_onnx</b> serialises a fitted estimator to ONNX bytes for deployment outside Nelson. It requires the skl2onnx package (pip install skl2onnx onnx)."],
     "% bytes = sklearn.to_onnx(model, X(1, :))",
     [("${sklearn}save", "sklearn.save")],
     "to_onnx.xml")

page("sklearn.set_config", "Set the global scikit-learn configuration.",
     ["sklearn.set_config(name, value, ...)"],
     [("name, value", "configuration name/value pairs, e.g. 'display', 'diagram'.")],
     "none", "updates the global scikit-learn configuration.",
     ["<b>sklearn.set_config</b> sets global scikit-learn options such as the display mode or the array output backend."],
     "sklearn.set_config('display', 'diagram')",
     [("${sklearn}get_config", "sklearn.get_config")],
     "set_config.xml")

page("sklearn.get_config", "Get the global scikit-learn configuration.",
     ["c = sklearn.get_config()"], [],
     "c", "a struct with the current scikit-learn configuration.",
     ["<b>sklearn.get_config</b> returns the current global scikit-learn configuration as a struct."],
     "c = sklearn.get_config()",
     [("${sklearn}set_config", "sklearn.set_config")],
     "get_config.xml")

page("sklearn.modules", "List the available scikit-learn submodules.",
     ["m = sklearn.modules()"], [],
     "m", "a string array of the submodules that have wrappers.",
     ["<b>sklearn.modules</b> lists the scikit-learn submodules that have generated wrappers (linear_model, metrics, svm, ...). Use <b>sklearn.catalog</b> to list the objects inside them."],
     "m = sklearn.modules()",
     [("${sklearn}catalog", "sklearn.catalog")],
     "modules.xml")

page("sklearn.kernel", "Use a Nelson kernel with a support vector machine.",
     ["k = sklearn.kernel(@(X, Y) gram)"],
     [("@(X, Y) gram", "a Nelson function returning the kernel (Gram) matrix (n_jobs = 1 only).")],
     "k", "a callable to pass as the SVM 'kernel' argument.",
     ["<b>sklearn.kernel</b> wraps a Nelson kernel function @(X, Y) -> Gram so it can be passed to a support vector machine (SVC/SVR) as a callable kernel. scikit-learn calls it back during fit/predict (single-threaded). For large problems a precomputed kernel is faster."],
     "m = sklearn.svm.SVC('kernel', sklearn.kernel(@(X, Y) X * Y'))",
     [("${sklearn}scorer", "sklearn.scorer"), ("${sklearn}functiontransformer", "sklearn.functiontransformer")],
     "kernel.xml")

page("sklearn.plotconfusion", "Plot a confusion matrix.",
     ["h = sklearn.plotconfusion(ytrue, ypred)"],
     [("ytrue, ypred", "true and predicted labels.")],
     "h", "the figure handle.",
     ["<b>sklearn.plotconfusion</b> plots the confusion matrix of predictions as an annotated heatmap. Requires the graphics module."],
     "% sklearn.plotconfusion(ytest, predict(model, Xtest))",
     [("${sklearn}plotroc", "sklearn.plotroc")],
     "plotconfusion.xml")

page("sklearn.plotroc", "Plot a ROC curve.",
     ["h = sklearn.plotroc(ytrue, scores)"],
     [("ytrue", "true binary labels."), ("scores", "predicted scores or probabilities of the positive class.")],
     "h", "the figure handle.",
     ["<b>sklearn.plotroc</b> plots the ROC curve and its AUC for a binary classifier. Requires the graphics module."],
     "% proba = predict_proba(model, Xtest); sklearn.plotroc(ytest, proba(:, 2))",
     [("${sklearn}plotconfusion", "sklearn.plotconfusion")],
     "plotroc.xml")

print("manual API pages written to", OUT)

page("scikit-learn 1.10", "What the toolbox gains and loses with scikit-learn 1.10.",
     ["model = sklearn.impute.IterativeImputer()",
      "model = sklearn.ensemble.RandomForestClassifier('categorical_features', columns)",
      "model = sklearn.linear_model.PoissonRegressor('l1_ratio', r)"],
     [("columns", "categorical columns: 0-based indices, logical mask or 'from_dtype'."),
      ("r", "elastic-net mixing between 0 (L2) and 1 (L1).")],
     "model", "a sklearn.Estimator.",
     ["<b>IterativeImputer</b> is now stable and has its own wrapper.",
      "Trees and forests split natively on categorical features with <b>categorical_features</b>.",
      "Poisson, Gamma and Tweedie regressors accept <b>l1_ratio</b>.",
      "<b>LogisticRegression</b> takes <b>alpha</b> (equal to 1/C); <b>C</b> is deprecated.",
      "<b>PassiveAggressiveClassifier</b> and <b>PassiveAggressiveRegressor</b> were removed by scikit-learn; use <b>SGDClassifier</b> or <b>SGDRegressor</b>.",
      "ONNX export needs <b>skl2onnx</b> 1.21.0 or later."],
     """model = sklearn.tree.DecisionTreeClassifier('categorical_features', 0);
fit(model, [0; 1; 2; 3; 0; 1], [1; 0; 1; 0; 1; 0]);
predict(model, [0; 1; 2])""",
     [("${sklearn}Estimator", "sklearn.Estimator")], "4_whats_new_1_10.xml")