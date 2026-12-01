// Original code, not ported from d3-axis: native Flutter Canvas rendering.

/// Native Flutter [Canvas] painting for [AxisLayout]: [AxisStyle],
/// [AxisPaintCache], [paintAxis], and [D3AxisPainter] (D3 ADR 0032).
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/rendering.dart';
import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart';

/// Visual styling options for [paintAxis] and [D3AxisPainter].
@immutable
final class const AxisStyle({
  /// Stroke color for the domain path (default opaque black).
  final Color domainColor = const Color(0xFF000000),

  /// Stroke width for the domain path (default `1.0`).
  final double domainStrokeWidth = 1.0,

  /// Whether to draw the domain spine and outer tick caps (default `true`).
  final bool showDomain = true,

  /// Stroke color for inner tick marks; defaults to [domainColor] when `null`.
  final Color? tickColor,

  /// Stroke width for inner tick marks; defaults to [domainStrokeWidth] when
  /// `null`.
  final double? tickStrokeWidth,

  /// Whether to draw inner tick marks (default `true`).
  final bool showTicks = true,

  /// Text style for tick labels (defaults to 10px sans-serif black, matching
  /// upstream `d3-axis`).
  final TextStyle labelStyle = const TextStyle(
    color: Color(0xFF000000),
    fontSize: 10,
    fontFamily: 'sans-serif',
  ),

  /// Whether to draw tick labels (default `true`).
  final bool showLabels = true,

  /// Text direction used when laying out tick labels (default
  /// [TextDirection.ltr]).
  final TextDirection textDirection = TextDirection.ltr,

  /// Optional clockwise rotation in radians applied around each tick label's
  /// anchor point (default `0.0`).
  final double labelRotation = 0.0,

  /// Optional stroke color for gridlines extending opposite the ticks into the
  /// plot frame; gridlines are drawn only when both [gridColor] is non-null
  /// and [gridLength] > 0.
  final Color? gridColor,

  /// Stroke width for optional gridlines (default `1.0`).
  final double gridStrokeWidth = 1.0,

  /// Length of optional gridlines extending inward (`-direction * gridLength`)
  /// across the plot area (default `0.0`).
  final double gridLength = 0.0,
}) {
  /// Creates an immutable [AxisStyle].
  this;

  /// Effective inner tick stroke color.
  Color get effectiveTickColor => tickColor ?? domainColor;

  /// Effective inner tick stroke width.
  double get effectiveTickStrokeWidth => tickStrokeWidth ?? domainStrokeWidth;

  /// Returns a copy of this style with the given fields overridden.
  AxisStyle copyWith({
    Color? domainColor,
    double? domainStrokeWidth,
    bool? showDomain,
    Color? tickColor,
    double? tickStrokeWidth,
    bool? showTicks,
    TextStyle? labelStyle,
    bool? showLabels,
    TextDirection? textDirection,
    double? labelRotation,
    Color? gridColor,
    double? gridStrokeWidth,
    double? gridLength,
  }) => AxisStyle(
    domainColor: domainColor ?? this.domainColor,
    domainStrokeWidth: domainStrokeWidth ?? this.domainStrokeWidth,
    showDomain: showDomain ?? this.showDomain,
    tickColor: tickColor ?? this.tickColor,
    tickStrokeWidth: tickStrokeWidth ?? this.tickStrokeWidth,
    showTicks: showTicks ?? this.showTicks,
    labelStyle: labelStyle ?? this.labelStyle,
    showLabels: showLabels ?? this.showLabels,
    textDirection: textDirection ?? this.textDirection,
    labelRotation: labelRotation ?? this.labelRotation,
    gridColor: gridColor ?? this.gridColor,
    gridStrokeWidth: gridStrokeWidth ?? this.gridStrokeWidth,
    gridLength: gridLength ?? this.gridLength,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AxisStyle &&
          other.domainColor == domainColor &&
          other.domainStrokeWidth == domainStrokeWidth &&
          other.showDomain == showDomain &&
          other.tickColor == tickColor &&
          other.tickStrokeWidth == tickStrokeWidth &&
          other.showTicks == showTicks &&
          other.labelStyle == labelStyle &&
          other.showLabels == showLabels &&
          other.textDirection == textDirection &&
          other.labelRotation == labelRotation &&
          other.gridColor == gridColor &&
          other.gridStrokeWidth == gridStrokeWidth &&
          other.gridLength == gridLength;

  @override
  int get hashCode => Object.hash(
    domainColor,
    domainStrokeWidth,
    showDomain,
    tickColor,
    tickStrokeWidth,
    showTicks,
    labelStyle,
    showLabels,
    textDirection,
    labelRotation,
    gridColor,
    gridStrokeWidth,
    gridLength,
  );
}

/// Reusable rendering cache for [paintAxis] and [D3AxisPainter].
///
/// Pre-allocates [Paint], [UiPathContext], and [ui.Path] objects and caches
/// laid-out [TextPainter] instances keyed by `(label, TextStyle,
/// TextDirection)` so steady-state frames incur zero redundant text layout or
/// path allocations.
final class AxisPaintCache({
  /// Maximum number of cached [TextPainter] entries before evicting on miss.
  final int maxTextCacheEntries = 256,
}) {
  /// Creates a reusable paint cache.
  this;

  /// Reused stroke paint for the domain path (and batched ticks when styled
  /// identically).
  final Paint domainPaint = Paint()..style = PaintingStyle.stroke;

  /// Reused stroke paint for inner tick marks when styled differently from the
  /// domain path.
  final Paint tickPaint = Paint()..style = PaintingStyle.stroke;

  /// Reused stroke paint for optional gridlines.
  final Paint gridPaint = Paint()..style = PaintingStyle.stroke;

  /// Reused [UiPathContext] for batching domain and tick segments into a
  /// single [ui.Path].
  final UiPathContext pathContext = UiPathContext();

  /// Reused [ui.Path] for optional gridline segments.
  final ui.Path gridPath = ui.Path();

  final Map<String, TextPainter> _textPainters = <String, TextPainter>{};
  TextStyle? _cachedStyle;
  TextDirection? _cachedTextDirection;
  int _layoutCount = 0;

  /// Number of currently cached tick label [TextPainter] entries.
  int get cachedLabelCount => _textPainters.length;

  /// Cumulative number of [TextPainter.layout] calls performed by this cache.
  int get textLayoutCount => _layoutCount;

  /// Returns a laid-out [TextPainter] for [label] with [style] and
  /// [textDirection], reusing the cached instance on hit.
  TextPainter textPainterFor(
    String label,
    TextStyle style,
    TextDirection textDirection,
  ) {
    if (_cachedStyle != style || _cachedTextDirection != textDirection) {
      _textPainters.clear();
      _cachedStyle = style;
      _cachedTextDirection = textDirection;
    }
    var tp = _textPainters[label];
    if (tp != null) return tp;
    if (_textPainters.length >= maxTextCacheEntries) {
      _textPainters.clear();
    }
    tp = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: textDirection,
      maxLines: 1,
    )..layout();
    _layoutCount++;
    _textPainters[label] = tp;
    return tp;
  }

  /// Clears all cached [TextPainter] instances.
  void clear() {
    _textPainters.clear();
    _cachedStyle = null;
    _cachedTextDirection = null;
  }
}

final AxisPaintCache _defaultPaintCache = AxisPaintCache(
  maxTextCacheEntries: 128,
);

/// Paints an [AxisLayout] directly onto a Flutter [Canvas].
///
/// Batches domain and tick strokes into a single [ui.Path] via [UiPathContext]
/// when they share color and stroke width, draws optional inward gridlines,
/// and paints aligned tick labels using cached [TextPainter] instances.
void paintAxis<D>(
  Canvas canvas,
  AxisLayout<D> layout, {
  AxisStyle style = const AxisStyle(),
  Offset origin = Offset.zero,
  AxisPaintCache? cache,
}) {
  final c = cache ?? _defaultPaintCache;
  final hasOrigin = origin != Offset.zero;
  if (hasOrigin) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy);
  }

  final orientation = layout.orientation;
  final isVertical = orientation.isVertical;
  final k = layout.direction;
  final positions = layout.tickPositions;
  final tickCount = positions.length;

  // 1. Optional gridlines extending opposite the ticks into the chart frame.
  final gridColor = style.gridColor;
  if (gridColor != null && style.gridLength > 0 && tickCount > 0) {
    final gridPath = c.gridPath..reset();
    final gridEnd = -k * style.gridLength;
    if (isVertical) {
      for (var i = 0; i < tickCount; ++i) {
        final pos = positions[i];
        if (!pos.isFinite) continue;
        gridPath
          ..moveTo(0, pos)
          ..lineTo(gridEnd, pos);
      }
    } else {
      for (var i = 0; i < tickCount; ++i) {
        final pos = positions[i];
        if (!pos.isFinite) continue;
        gridPath
          ..moveTo(pos, 0)
          ..lineTo(pos, gridEnd);
      }
    }
    c.gridPaint
      ..color = gridColor
      ..strokeWidth = style.gridStrokeWidth;
    canvas.drawPath(gridPath, c.gridPaint);
  }

  // 2. Domain spine and inner tick marks (batched into one drawPath call when
  //    they share color and stroke width).
  final tickColor = style.effectiveTickColor;
  final tickWidth = style.effectiveTickStrokeWidth;
  final sameStroke =
      style.showDomain &&
      style.showTicks &&
      tickColor == style.domainColor &&
      tickWidth == style.domainStrokeWidth;

  if (sameStroke) {
    c.pathContext.reset();
    layout.draw(c.pathContext);
    c.domainPaint
      ..color = style.domainColor
      ..strokeWidth = style.domainStrokeWidth;
    canvas.drawPath(c.pathContext.path, c.domainPaint);
  } else {
    if (style.showDomain) {
      c.pathContext.reset();
      layout.drawDomain(c.pathContext);
      c.domainPaint
        ..color = style.domainColor
        ..strokeWidth = style.domainStrokeWidth;
      canvas.drawPath(c.pathContext.path, c.domainPaint);
    }
    if (style.showTicks && tickCount > 0) {
      c.pathContext.reset();
      layout.drawTicks(c.pathContext);
      c.tickPaint
        ..color = tickColor
        ..strokeWidth = tickWidth;
      canvas.drawPath(c.pathContext.path, c.tickPaint);
    }
  }

  // 3. Tick labels aligned to match upstream SVG text-anchor and dy.
  if (style.showLabels && tickCount > 0) {
    final ticks = layout.ticks;
    final spacing = layout.spacing;
    final labelStyle = style.labelStyle;
    final textDirection = style.textDirection;
    final rotation = style.labelRotation;

    for (var i = 0; i < tickCount; ++i) {
      final tick = ticks[i];
      final pos = tick.position;
      if (!pos.isFinite) continue;
      final label = tick.label;
      if (label.isEmpty) continue;

      final tp = c.textPainterFor(label, labelStyle, textDirection);
      final double dx;
      final double dy;
      switch (orientation) {
        case AxisOrientation.top:
          dx = pos - tp.width * 0.5;
          dy = -spacing - tp.height;
        case AxisOrientation.bottom:
          dx = pos - tp.width * 0.5;
          dy = spacing;
        case AxisOrientation.left:
          dx = -spacing - tp.width;
          dy = pos - tp.height * 0.5;
        case AxisOrientation.right:
          dx = spacing;
          dy = pos - tp.height * 0.5;
      }

      if (rotation == 0.0) {
        tp.paint(canvas, Offset(dx, dy));
      } else {
        final anchorX = isVertical ? k * spacing : pos;
        final anchorY = isVertical ? pos : k * spacing;
        canvas
          ..save()
          ..translate(anchorX, anchorY)
          ..rotate(rotation)
          ..translate(-anchorX, -anchorY);
        tp.paint(canvas, Offset(dx, dy));
        canvas.restore();
      }
    }
  }

  if (hasOrigin) {
    canvas.restore();
  }
}

/// A Flutter [CustomPainter] that paints an [AxisLayout] using [paintAxis]
/// with a reusable [AxisPaintCache].
final class D3AxisPainter<D>({
  /// The precomputed axis layout to paint.
  required final AxisLayout<D> layout,

  /// Visual styling for domain, ticks, gridlines, and labels.
  final AxisStyle style = const AxisStyle(),

  /// Origin offset in the canvas coordinate space where the axis baseline sits.
  final Offset origin = Offset.zero,

  /// Optional reusable paint cache (a dedicated cache is created when omitted).
  AxisPaintCache? cache,

  /// Optional repaint listenable forwarded to [CustomPainter].
  super.repaint,
}) extends CustomPainter {
  /// Creates a [D3AxisPainter] for [layout].
  this;

  final AxisPaintCache _cache = cache ?? AxisPaintCache();

  /// The paint cache used by this painter.
  AxisPaintCache get cache => _cache;

  @override
  void paint(Canvas canvas, Size size) {
    paintAxis<D>(canvas, layout, style: style, origin: origin, cache: _cache);
  }

  @override
  bool shouldRepaint(covariant D3AxisPainter<D> oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.style != style ||
      oldDelegate.origin != origin;
}
