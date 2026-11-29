// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).

import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// Sets a default for all bubble charts that the app creates after this call.
void hoverRadiusInAllBubbleCharts() {
  // #docregion bubble-defaults
  defaults.override('bubble', {'hoverRadius': 8});
  // #enddocregion bubble-defaults
}
