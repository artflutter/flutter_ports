// Ported from d3-axis v3.0.0 test/snapshots.js (ISC, Mike Bostock).

/// Native DOM-free equivalents of upstream `test/snapshots.js` builders.
library;

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

/// `snapshots.js:5` `axisLeft(scaleLinear())`.
AxisLayout<num> axisLeftScaleLinear() =>
    axisLeft(scaleLinear().toAxisScale()).layout();

/// `snapshots.js:11` `axisLeft(scaleLinear().range([0, "500"]))`.
///
/// Typed Dart scales accept numeric ranges (`[0, 500]`) rather than string
/// coercion (`[0, "500"]`) (D3 ADR 0032).
// DIVERGES(d3-axis): adapt-axis-typed-api, numeric range replaces string "500".
AxisLayout<num> axisLeftScaleLinearNonNumericRange() =>
    axisLeft(scaleLinear(range: [0, 500]).toAxisScale()).layout();
