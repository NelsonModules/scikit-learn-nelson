%=============================================================================
% Copyright (c) 2026-present Allan CORNET (Nelson)
%=============================================================================
% This file is part of the scikit-learn toolbox for Nelson.
%=============================================================================
% LICENCE_BLOCK_BEGIN
% SPDX-License-Identifier: LGPL-3.0-or-later
% LICENCE_BLOCK_END
%=============================================================================
% Text classification with TF-IDF features and a naive Bayes classifier.
% Shows how Nelson string arrays are passed to scikit-learn text tools.
%=============================================================================
documents = [ ...
  "the matrix determinant and eigenvalues"; ...
  "solve a linear system with gaussian elimination"; ...
  "numerical integration and differential equations"; ...
  "train a neural network on labelled samples"; ...
  "gradient descent optimizes the model weights"; ...
  "clustering groups unlabelled data points"];
% 0 = numerical linear algebra, 1 = machine learning
labels = [0; 0; 0; 1; 1; 1];
%=============================================================================
classifier = sklearn.pipeline.make_pipeline( ...
  sklearn.feature_extraction.text.TfidfVectorizer('stop_words', 'english'), ...
  sklearn.naive_bayes.MultinomialNB());
fit(classifier, documents, labels);
%=============================================================================
queries = [ ...
  "eigenvalues of a symmetric matrix"; ...
  "optimize weights with stochastic gradient descent"; ...
  "unsupervised clustering of vectors"];
predicted = predict(classifier, queries);
%=============================================================================
topics = ["linear algebra", "machine learning"];
for k = 1:numel(queries)
  fprintf('  "%s" -> %s\n', queries(k), topics(predicted(k) + 1));
end
%=============================================================================
