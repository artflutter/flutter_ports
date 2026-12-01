// Original code, not ported from d3-axis: frozen baseline axis implementation.

/// Frozen faithful translation of `third_party/d3-axis/src/axis.js` prior to
/// hot-path optimizations (calls `scale.copy()`, allocates per-call position
/// closures, builds growable tick lists, and builds SVG domain path strings).
///
/// Used by `faster_forms_test.dart` and the benchmark suite to measure
/// baseline vs optimized performance.
library;

import 'dart:math' as math;

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/d3_path.dart';

double Function(D) _baselineNumber<D>(AxisScale<D> scale) =>
    (d) => scale(d) ?? double.nan;

double Function(D) _baselineCenter<D>(AxisScale<D> scale, double offset) {
  var shift = math.max<double>(0, (scale.bandwidth ?? 0) - offset * 2) / 2;
  if (scale.round) shift = (shift + 0.5).floorToDouble();
  return (d) => (scale(d) ?? double.nan) + shift;
}

String _baselineIdentity<D>(D value) => '${axisIdentity<D>(value)}';

/// Frozen baseline axis layout matching the unoptimized upstream translation.
AxisLayout<D> baselineAxisLayout<D>(Axis<D> axis) {
  final s = axis.scale;
  final spec = axis.ticksSpec;
  final values = axis.tickValues ?? (s.ticks(spec) ?? s.domain);
  final format = axis.tickFormat ?? s.tickFormat(spec) ?? _baselineIdentity;
  final spacing = math.max<double>(axis.tickSizeInner, 0) + axis.tickPadding;
  final r = s.range;
  final off = axis.offset;
  final range0 = (r.isEmpty ? double.nan : r.first) + off;
  final range1 = (r.isEmpty ? double.nan : r.last) + off;
  final position = s.bandwidth != null
      ? _baselineCenter<D>(s.copy(), off)
      : _baselineNumber<D>(s.copy());
  final ticks = <AxisTick<D>>[];
  for (final d in values) {
    ticks.add(
      AxisTick<D>(value: d, position: position(d) + off, label: format(d)),
    );
  }
  return AxisLayout<D>(
    orientation: axis.orientation,
    range0: range0,
    range1: range1,
    offset: off,
    tickSizeInner: axis.tickSizeInner,
    tickSizeOuter: axis.tickSizeOuter,
    tickPadding: axis.tickPadding,
    spacing: spacing,
    ticks: ticks,
  );
}

/// Frozen baseline tick position computation (allocates full [AxisLayout]
/// first).
List<double> baselineTickPositions<D>(Axis<D> axis) => <double>[
  for (final tick in baselineAxisLayout<D>(axis).ticks) tick.position,
];

/// Frozen baseline SVG + path drawing (computes full layout and SVG string,
/// then draws domain + ticks separately).
String baselineRenderPath<D>(Axis<D> axis, CanvasPath context) {
  final layout = baselineAxisLayout<D>(axis);
  final d = layout.domainPath();
  layout
    ..drawDomain(context)
    ..drawTicks(context);
  return d;
}
