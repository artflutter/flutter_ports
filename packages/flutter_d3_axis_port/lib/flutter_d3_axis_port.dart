// Original code, not ported from d3-axis: the public library of the package.

/// A native, fully statically typed port of
/// [d3-axis](https://github.com/d3/d3-axis) 3.0.0 for Dart and Flutter.
///
/// Exports the pure-Dart `d3_axis.dart` layout engine (`axisTop`, `axisRight`,
/// `axisBottom`, `axisLeft`, `Axis`, `AxisScale`, `AxisOrientation`,
/// `AxisTick`, `AxisLayout`, `AxisTickSpec`) plus native Flutter `Canvas`
/// rendering (`paintAxis`, `AxisStyle`, `AxisPaintCache`, `D3AxisPainter`)
/// (ADR 0011, D3 ADR 0032).
library;

export 'package:flutter_d3_axis_port/d3_axis.dart';
export 'package:flutter_d3_axis_port/src/ui/axis_painter.dart';
