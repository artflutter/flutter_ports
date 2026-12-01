// Original code, not ported from D3: zero-rebuild interactive d3-zoom demo.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:d3_demo/demo_timer_clock.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3timer;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart';

/// Metadata for a synthetic scatter cluster in normalized `[0, 100]` space.
final class const _Cluster(
  final String name,
  final double cx,
  final double cy,
  final double targetScale,
  final Color color,
);

const List<_Cluster> _clusters = [
  _Cluster('Alpha', 22, 28, 4.5, Color(0xFF7C3AED)),
  _Cluster('Beta', 74, 30, 5, Color(0xFF06B6D4)),
  _Cluster('Gamma', 34, 74, 4.8, Color(0xFFF59E0B)),
  _Cluster('Delta', 78, 72, 5.5, Color(0xFFEC4899)),
];

const int _pointsPerCluster = 300;
const int _totalPoints = _pointsPerCluster * 4;

/// Pre-generated unboxed scatter coordinates in `[0, 100] × [0, 100]` domain.
final class _ScatterDataset() {
  final Float64List dataCoords = _generate();

  static Float64List _generate() {
    final rng = math.Random(2026);
    final coords = Float64List(_totalPoints * 2);
    var idx = 0;
    for (final c in _clusters) {
      for (var i = 0; i < _pointsPerCluster; i++) {
        // Box-Muller Gaussian sample around cluster center.
        final u1 = math.max(1e-7, rng.nextDouble());
        final u2 = rng.nextDouble();
        final r = math.sqrt(-2.0 * math.log(u1)) * 5.2;
        final theta = 2.0 * math.pi * u2;
        coords[idx++] = (c.cx + r * math.cos(theta)).clamp(2.0, 98.0);
        coords[idx++] = (c.cy + r * math.sin(theta)).clamp(2.0, 98.0);
      }
    }
    return coords;
  }
}

final _ScatterDataset _sharedDataset = _ScatterDataset();

/// Interactive `d3-zoom` 2D scatter plot & grid showcase.
///
/// The zoomable canvas renders through a `RepaintBoundary` +
/// `CustomPainter(repaint: controller)` with zero `setState` calls during pan,
/// pinch, wheel, or `interpolateZoom` flights.
class const ZoomDemoPage({
  /// Optional time source injected into `FlutterTimerClock` for deterministic
  /// frame-by-frame testing.
  final d3timer.TimerClock? timeSource,
  super.key,
}) extends StatefulWidget {
  /// Creates the `d3-zoom` demo page.
  this;

  @override
  State<ZoomDemoPage> createState() => _ZoomDemoPageState();
}

class _ZoomDemoPageState()
    extends State<ZoomDemoPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _controller = D3ZoomController()
    ..scaleExtent = const (0.5, 16)
    ..duration = 550;
  late final d3timer.FlutterTimerClock _clock = d3timer.FlutterTimerClock(
    this,
    timeSource: widget.timeSource,
  );
  late final _ZoomScatterPainter _painter = _ZoomScatterPainter(
    controller: _controller,
    dataset: _sharedDataset,
  );

  bool _tickerActive = false;
  bool _lockScaleExtent = true;
  bool _lockTranslateExtent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      DemoTimerClockCoordinator.activate(_clock);
    } else {
      _controller.interrupt();
      DemoTimerClockCoordinator.deactivate(_clock);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    if (_tickerActive) {
      _tickerActive = false;
      DemoTimerClockCoordinator.deactivate(_clock);
    }
    _painter.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _applyConstraints() {
    _controller.scaleExtent = _lockScaleExtent
        ? const (0.5, 16)
        : const (0.1, 64);
    final ((ex0, ey0), (ex1, ey1)) = _controller.extent;
    if (_lockTranslateExtent && ex1 > ex0 && ey1 > ey0) {
      _controller.translateExtent = (
        (ex0 - 40, ey0 - 40),
        (ex1 + 40, ey1 + 40),
      );
    } else {
      _controller.translateExtent = defaultTranslateExtent;
    }
  }

  void _flyToCluster(_Cluster cluster) {
    final ((ex0, ey0), (ex1, ey1)) = _controller.extent;
    final width = ex1 - ex0;
    final height = ey1 - ey0;
    if (width <= 0 || height <= 0) return;

    final sx = _painter.dataToCanvasX(cluster.cx, width);
    final sy = _painter.dataToCanvasY(cluster.cy, height);
    final k = cluster.targetScale;
    final cx = (ex0 + ex1) * 0.5;
    final cy = (ey0 + ey1) * 0.5;
    final raw = ZoomTransform(k, cx - sx * k, cy - sy * k);
    final target = _controller.behavior.constrain(
      raw,
      _controller.extent,
      _controller.translateExtent,
    );
    _controller.transform(target, animate: true, duration: 600);
  }

  void _resetZoom() {
    _controller.reset(duration: 500);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    _painter.updateTheme(colorScheme);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pan, Zoom & Smooth Flights',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          const Text(
            '1,200 scatter points · drag to pan · mouse wheel or pinch around '
            'cursor · double-tap to zoom · smooth interpolateZoom flights',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                key: const ValueKey('zoom.reset'),
                onPressed: _resetZoom,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('Reset'),
              ),
              for (final cluster in _clusters)
                OutlinedButton(
                  key: ValueKey('zoom.fly.${cluster.name.toLowerCase()}'),
                  onPressed: () => _flyToCluster(cluster),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: cluster.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('Fly to ${cluster.name}'),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                key: const ValueKey('zoom.lockScale'),
                label: const Text('Lock scaleExtent (0.5×–16×)'),
                selected: _lockScaleExtent,
                onSelected: (selected) {
                  setState(() {
                    _lockScaleExtent = selected;
                    _applyConstraints();
                  });
                },
              ),
              FilterChip(
                key: const ValueKey('zoom.lockTranslate'),
                label: const Text('Lock translateExtent (bounds)'),
                selected: _lockTranslateExtent,
                onSelected: (selected) {
                  setState(() {
                    _lockTranslateExtent = selected;
                    _applyConstraints();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Narrow ValueListenableBuilder isolates live k/x/y text updates so
          // the page, buttons, and chips rebuild 0 times during zoom/pan.
          ValueListenableBuilder<ZoomTransform>(
            valueListenable: _controller,
            builder: (context, t, _) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'k = ${t.k.toStringAsFixed(2)}×   ·   '
                'x = ${t.x.toStringAsFixed(1)} px   ·   '
                'y = ${t.y.toStringAsFixed(1)} px',
                key: const ValueKey('zoom.readout'),
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 440,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: D3ZoomView(
                  key: const ValueKey('zoom.viewport'),
                  controller: _controller,
                  child: RepaintBoundary(
                    key: const ValueKey('zoom.canvas'),
                    child: CustomPaint(painter: _painter, size: Size.infinite),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ZoomScatterPainter({
  required final D3ZoomController controller,
  required final _ScatterDataset dataset,
}) extends CustomPainter {
  this : super(repaint: controller);

  static const double _padLeft = 46;
  static const double _padBottom = 28;
  static const double _padTop = 14;
  static const double _padRight = 14;

  // Retained scales updated via zero-copy rescaleXInto / rescaleYInto.
  final ScaleLinear<double> _baseX = scaleLinear(
    domain: const [0, 100],
    range: const [0, 1],
  );
  final ScaleLinear<double> _baseY = scaleLinear(
    domain: const [0, 100],
    range: const [1, 0],
  );
  final ScaleLinear<double> _rescaledX = scaleLinear(
    domain: const [0, 100],
    range: const [0, 1],
  );
  final ScaleLinear<double> _rescaledY = scaleLinear(
    domain: const [0, 100],
    range: const [1, 0],
  );

  double _cachedWidth = -1;
  double _cachedHeight = -1;

  // Unboxed base canvas coordinates for current viewport size (Float64List)
  // and per-cluster Float32List screen point buffers for drawRawPoints.
  final Float64List _canvasCoords = Float64List(_totalPoints * 2);
  final Float64List _transformed = Float64List(_totalPoints * 2);
  final List<Float32List> _clusterDrawBufs = [
    for (var i = 0; i < _clusters.length; i++)
      Float32List(_pointsPerCluster * 2),
  ];

  // Pre-allocated Paint objects (zero allocations in paint()).
  final Paint _gridPaint = Paint()..strokeWidth = 1;
  final Paint _axisPaint = Paint()..strokeWidth = 1.25;
  final Paint _axisBgPaint = Paint();
  final Paint _crosshairPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.25;
  final List<Paint> _clusterPaints = [
    for (final c in _clusters)
      Paint()
        ..color = c.color.withValues(alpha: 0.84)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6.5,
  ];
  final List<Paint> _clusterRingPaints = [
    for (final c in _clusters)
      Paint()
        ..color = c.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
  ];

  Color _labelColor = const Color(0xFF475569);
  final Map<String, TextPainter> _labelCache = <String, TextPainter>{};

  void _clearLabels() {
    for (final tp in _labelCache.values) {
      tp.dispose();
    }
    _labelCache.clear();
  }

  void dispose() => _clearLabels();

  void updateTheme(ColorScheme scheme) {
    _gridPaint.color = scheme.outlineVariant.withValues(alpha: 0.45);
    _axisPaint.color = scheme.outline.withValues(alpha: 0.7);
    _axisBgPaint.color = scheme.surfaceContainerLowest.withValues(alpha: 0.92);
    _crosshairPaint.color = scheme.onSurface.withValues(alpha: 0.25);
    final nextLabel = scheme.onSurfaceVariant;
    if (nextLabel != _labelColor) {
      _labelColor = nextLabel;
      _clearLabels();
    }
  }

  double dataToCanvasX(double x, double width) =>
      _padLeft + (x / 100.0) * math.max(1.0, width - _padLeft - _padRight);

  double dataToCanvasY(double y, double height) =>
      _padTop +
      (1.0 - y / 100.0) * math.max(1.0, height - _padTop - _padBottom);

  void _syncLayout(Size size) {
    if (size.width == _cachedWidth && size.height == _cachedHeight) return;
    _cachedWidth = size.width;
    _cachedHeight = size.height;
    const x0 = _padLeft;
    final x1 = math.max(_padLeft + 1, size.width - _padRight);
    final y0 = math.max(_padTop + 1, size.height - _padBottom);
    const y1 = _padTop;
    _baseX.range = [x0, x1];
    _rescaledX.range = [x0, x1];
    _baseY.range = [y0, y1];
    _rescaledY.range = [y0, y1];

    final src = dataset.dataCoords;
    final dst = _canvasCoords;
    final sx = (x1 - x0) / 100.0;
    final sy = (y1 - y0) / 100.0;
    for (var i = 0; i < src.length; i += 2) {
      dst[i] = x0 + src[i] * sx;
      dst[i + 1] = y0 + src[i + 1] * sy;
    }
  }

  TextPainter _cachedLabel(String text) {
    final existing = _labelCache[text];
    if (existing != null) return existing;
    if (_labelCache.length > 160) {
      _clearLabels();
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: _labelColor,
          fontSize: 11,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _labelCache[text] = tp;
    return tp;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _syncLayout(size);

    controller.value
      ..rescaleXInto(_baseX, _rescaledX)
      ..rescaleYInto(_baseY, _rescaledY)
      ..applyInto(_canvasCoords, _transformed);
    final t = controller.value;

    const plotLeft = _padLeft;
    final plotRight = size.width - _padRight;
    const plotTop = _padTop;
    final plotBottom = size.height - _padBottom;

    // 1. Rescaled gridlines clipped to plot region.
    final xTicks = _rescaledX.ticks(8);
    final yTicks = _rescaledY.ticks(6);
    final xFmt = _rescaledX.tickFormat(8);
    final yFmt = _rescaledY.tickFormat(6);

    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(plotLeft, plotTop, plotRight, plotBottom));

    for (final v in xTicks) {
      final px = _rescaledX(v);
      if (px >= plotLeft && px <= plotRight) {
        canvas.drawLine(
          Offset(px, plotTop),
          Offset(px, plotBottom),
          _gridPaint,
        );
      }
    }
    for (final v in yTicks) {
      final py = _rescaledY(v);
      if (py >= plotTop && py <= plotBottom) {
        canvas.drawLine(
          Offset(plotLeft, py),
          Offset(plotRight, py),
          _gridPaint,
        );
      }
    }

    // 2. Scatter points with constant-pixel radius via batch Float32List
    // drawRawPoints (4 GPU draw calls total for 1,200 points).
    for (var c = 0; c < _clusters.length; c++) {
      final buf = _clusterDrawBufs[c];
      final baseOffset = c * _pointsPerCluster * 2;
      var out = 0;
      for (var i = 0; i < _pointsPerCluster * 2; i += 2) {
        final px = _transformed[baseOffset + i];
        final py = _transformed[baseOffset + i + 1];
        // Cull points outside visible plot bounds.
        if (px >= plotLeft - 8 &&
            px <= plotRight + 8 &&
            py >= plotTop - 8 &&
            py <= plotBottom + 8) {
          buf[out++] = px;
          buf[out++] = py;
        }
      }
      if (out > 0) {
        final view = out == buf.length
            ? buf
            : Float32List.sublistView(buf, 0, out);
        canvas.drawRawPoints(PointMode.points, view, _clusterPaints[c]);
      }
    }

    // 3. Cluster centroids & labels (constant-pixel rings).
    for (var c = 0; c < _clusters.length; c++) {
      final cluster = _clusters[c];
      final cx = t.applyX(dataToCanvasX(cluster.cx, size.width));
      final cy = t.applyY(dataToCanvasY(cluster.cy, size.height));
      if (cx >= plotLeft - 24 &&
          cx <= plotRight + 24 &&
          cy >= plotTop - 24 &&
          cy <= plotBottom + 24) {
        canvas
          ..drawCircle(Offset(cx, cy), 12, _clusterRingPaints[c])
          ..drawLine(Offset(cx - 16, cy), Offset(cx + 16, cy), _crosshairPaint)
          ..drawLine(Offset(cx, cy - 16), Offset(cx, cy + 16), _crosshairPaint);
        final label = _cachedLabel(cluster.name);
        label.paint(canvas, Offset(cx + 14, cy - label.height * 0.5));
      }
    }

    canvas
      ..restore()
      // 4. Crisp axis borders & cached rescaled tick labels.
      ..drawRect(Rect.fromLTRB(0, 0, plotLeft, size.height), _axisBgPaint)
      ..drawRect(
        Rect.fromLTRB(0, plotBottom, size.width, size.height),
        _axisBgPaint,
      )
      ..drawLine(
        const Offset(plotLeft, plotTop),
        Offset(plotLeft, plotBottom),
        _axisPaint,
      )
      ..drawLine(
        Offset(plotLeft, plotBottom),
        Offset(plotRight, plotBottom),
        _axisPaint,
      );

    for (final v in xTicks) {
      final px = _rescaledX(v);
      if (px >= plotLeft + 4 && px <= plotRight - 4) {
        canvas.drawLine(
          Offset(px, plotBottom),
          Offset(px, plotBottom + 4),
          _axisPaint,
        );
        final tp = _cachedLabel(xFmt(v));
        tp.paint(canvas, Offset(px - tp.width * 0.5, plotBottom + 6));
      }
    }
    for (final v in yTicks) {
      final py = _rescaledY(v);
      if (py >= plotTop + 4 && py <= plotBottom - 4) {
        canvas.drawLine(
          Offset(plotLeft - 4, py),
          Offset(plotLeft, py),
          _axisPaint,
        );
        final tp = _cachedLabel(yFmt(v));
        tp.paint(canvas, Offset(plotLeft - tp.width - 7, py - tp.height * 0.5));
      }
    }
  }

  @override
  bool shouldRepaint(_ZoomScatterPainter oldDelegate) =>
      oldDelegate.controller != controller;
}
