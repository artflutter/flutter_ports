// Original code, not ported from d3-zoom: frozen baseline port for twins.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';

/// Frozen first literal port of `ZoomTransform` before faster-forms
/// optimizations (no hoisted `1 / k` batch loops, no `prefer-inline` pragmas).
final class const BaselineZoomTransform(
  final double k,
  final double x,
  final double y,
) {
  /// Creates a [BaselineZoomTransform].
  this;

  /// Literal `scale(k)`.
  BaselineZoomTransform scale(double k) =>
      k == 1 ? this : BaselineZoomTransform(this.k * k, x, y);

  /// Literal `translate(x, y)`.
  BaselineZoomTransform translate(double x, double y) => x == 0 && y == 0
      ? this
      : BaselineZoomTransform(k, this.x + k * x, this.y + k * y);

  /// Literal `apply(point)`.
  (double, double) apply((double, double) point) =>
      (point.$1 * k + x, point.$2 * k + y);

  /// Literal `applyX(x)`.
  double applyX(double x) => x * k + this.x;

  /// Literal `applyY(y)`.
  double applyY(double y) => y * k + this.y;

  /// Literal `invert(location)`.
  (double, double) invert((double, double) location) =>
      ((location.$1 - x) / k, (location.$2 - y) / k);

  /// Literal `invertX(x)`.
  double invertX(double x) => (x - this.x) / k;

  /// Literal `invertY(y)`.
  double invertY(double y) => (y - this.y) / k;

  /// Literal point-by-point `applyInto` via record `apply`.
  void applyInto(Float64List src, Float64List dst, [int? pointCount]) {
    final n = pointCount ?? (src.length >> 1);
    for (var i = 0; i < n; i++) {
      final (px, py) = apply((src[i * 2], src[i * 2 + 1]));
      dst[i * 2] = px;
      dst[i * 2 + 1] = py;
    }
  }

  /// Literal point-by-point `invertInto` via record `invert`.
  void invertInto(Float64List src, Float64List dst, [int? pointCount]) {
    final n = pointCount ?? (src.length >> 1);
    for (var i = 0; i < n; i++) {
      final (px, py) = invert((src[i * 2], src[i * 2 + 1]));
      dst[i * 2] = px;
      dst[i * 2 + 1] = py;
    }
  }

  /// Literal `rescaleX` via `range.map(invertX).map(x.invert)`.
  S rescaleX<S extends ContinuousScale<Object, num>>(S x) {
    final copy = x.copy() as S;
    final range = x.range;
    if (copy is ContinuousScale<num, num> && x is ContinuousScale<num, num>) {
      copy.domain = range
          .map((r) => invertX(r.toDouble()))
          .map(x.invert)
          .toList();
    } else if (copy is ContinuousScale<DateTime, num> &&
        x is ContinuousScale<DateTime, num>) {
      copy.domain = range
          .map((r) => invertX(r.toDouble()))
          .map(x.invert)
          .toList();
    } else {
      throw UnsupportedError('Unsupported continuous scale type: $S');
    }
    return copy;
  }

  /// Literal `rescaleY` via `range.map(invertY).map(y.invert)`.
  S rescaleY<S extends ContinuousScale<Object, num>>(S y) {
    final copy = y.copy() as S;
    final range = y.range;
    if (copy is ContinuousScale<num, num> && y is ContinuousScale<num, num>) {
      copy.domain = range
          .map((r) => invertY(r.toDouble()))
          .map(y.invert)
          .toList();
    } else if (copy is ContinuousScale<DateTime, num> &&
        y is ContinuousScale<DateTime, num>) {
      copy.domain = range
          .map((r) => invertY(r.toDouble()))
          .map(y.invert)
          .toList();
    } else {
      throw UnsupportedError('Unsupported continuous scale type: $S');
    }
    return copy;
  }
}

/// Frozen literal `defaultConstrain` matching upstream `src/zoom.js:42-51`.
BaselineZoomTransform baselineDefaultConstrain(
  BaselineZoomTransform transform,
  ZoomExtent extent,
  ZoomExtent translateExtent,
) {
  final dx0 = transform.invertX(extent.$1.$1) - translateExtent.$1.$1;
  final dx1 = transform.invertX(extent.$2.$1) - translateExtent.$2.$1;
  final dy0 = transform.invertY(extent.$1.$2) - translateExtent.$1.$2;
  final dy1 = transform.invertY(extent.$2.$2) - translateExtent.$2.$2;
  final dx = dx1 > dx0
      ? (dx0 + dx1) / 2
      : (dx0 < 0 ? dx0 : (dx1 > 0 ? dx1 : (dx1.isNaN ? double.nan : 0.0)));
  final dy = dy1 > dy0
      ? (dy0 + dy1) / 2
      : (dy0 < 0 ? dy0 : (dy1 > 0 ? dy1 : (dy1.isNaN ? double.nan : 0.0)));
  return transform.translate(dx, dy);
}

/// Frozen literal wheel delta step matching upstream `src/zoom.js:238-262`.
BaselineZoomTransform baselineWheelStep(
  BaselineZoomTransform t,
  ZoomWheelEvent event,
  ZoomPoint point,
  ZoomExtent extent,
  ZoomScaleExtent scaleExtent,
  ZoomExtent translateExtent,
) {
  final delta = defaultWheelDelta(event);
  final k = math.max(
    scaleExtent.$1,
    math.min(scaleExtent.$2, t.k * math.pow(2, delta).toDouble()),
  );
  final p1 = t.invert(point);
  final scaled = k == t.k ? t : BaselineZoomTransform(k, t.x, t.y);
  final x = point.$1 - p1.$1 * scaled.k;
  final y = point.$2 - p1.$2 * scaled.k;
  final translated = x == scaled.x && y == scaled.y
      ? scaled
      : BaselineZoomTransform(scaled.k, x, y);
  return baselineDefaultConstrain(translated, extent, translateExtent);
}

/// Frozen literal two-pointer pinch step matching upstream `src/zoom.js:353-365`.
BaselineZoomTransform baselinePinchStep(
  BaselineZoomTransform t,
  ZoomPoint p0,
  ZoomPoint l0,
  ZoomPoint p1,
  ZoomPoint l1,
  ZoomExtent extent,
  ZoomScaleExtent scaleExtent,
  ZoomExtent translateExtent,
) {
  final dpx = p1.$1 - p0.$1;
  final dpy = p1.$2 - p0.$2;
  final dp = dpx * dpx + dpy * dpy;
  final dlx = l1.$1 - l0.$1;
  final dly = l1.$2 - l0.$2;
  final dl = dlx * dlx + dly * dly;
  final k = dl > 0
      ? math.max(scaleExtent.$1, math.min(scaleExtent.$2, math.sqrt(dp / dl)))
      : t.k;
  final scaled = k == t.k ? t : BaselineZoomTransform(k, t.x, t.y);
  final p = ((p0.$1 + p1.$1) / 2, (p0.$2 + p1.$2) / 2);
  final l = ((l0.$1 + l1.$1) / 2, (l0.$2 + l1.$2) / 2);
  final x = p.$1 - l.$1 * scaled.k;
  final y = p.$2 - l.$2 * scaled.k;
  final translated = x == scaled.x && y == scaled.y
      ? scaled
      : BaselineZoomTransform(scaled.k, x, y);
  return baselineDefaultConstrain(translated, extent, translateExtent);
}
