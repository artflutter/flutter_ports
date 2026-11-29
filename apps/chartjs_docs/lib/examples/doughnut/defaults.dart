// Ported from Chart.js v4.6.1 docs/charts/doughnut.md (MIT, Chart.js Contributors).

import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// Sets a default for all doughnut charts that the app creates after this
/// call.
void cutoutInAllDoughnutCharts() {
  // #docregion doughnut-defaults
  defaults.override('doughnut', {'cutout': const PercentRadius(70)});
  // #enddocregion doughnut-defaults
}
