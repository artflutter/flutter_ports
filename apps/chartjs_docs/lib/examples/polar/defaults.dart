// Ported from Chart.js v4.6.1 docs/charts/polar.md (MIT, Chart.js Contributors).

import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// Sets a default for all polar area charts that the app creates after this
/// call.
void noScaleAnimationInAllPolarAreaCharts() {
  // #docregion polar-defaults
  defaults.override('polarArea', {
    'animation': {'animateScale': false},
  });
  // #enddocregion polar-defaults
}
