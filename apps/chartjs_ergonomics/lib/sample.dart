// Original code, not ported from Chart.js: one sample of the page.

import 'package:flutter/widgets.dart';

/// One feature of the API: a chart, and the code that makes it.
class const Sample({
  /// The name of the source file in the folder of the samples, with no
  /// extension. The card shows its region `sample`.
  required final String file,

  /// The title of the card.
  required final String title,

  /// One sentence on the feature.
  required final String note,

  /// The chart, or a widget with the chart.
  required final Widget child,

  /// Whether the review accepted the API of the sample. The page shows an
  /// accepted sample as a closed panel.
  final bool accepted = false,
}) {
  /// Creates a sample.
  this;
}

/// One chart type of the page: its samples, in one tab.
class const SampleSection({
  /// The name of the tab.
  required final String title,

  /// The asset folder of the source files of [samples]. Its `data.dart`
  /// has the shared data.
  required final String folder,

  /// The samples, in the order of the tab.
  required final List<Sample> samples,
}) {
  /// Creates a section.
  this;
}
