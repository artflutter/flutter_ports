// Original code, not ported from D3: Zoomable scatterplot (@d3/zoomable-scatterplot).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _ScatterPoint(
  final double x,
  final double y,
  final int cluster,
);

final List<_ScatterPoint> _scatterPoints = () {
  final rng = randomLcg(0.42);
  final normal = randomNormal.source(rng)();
  const centers = <(double, double)>[
    (2.5, 3.2),
    (7.2, 2.8),
    (4.6, 7.1),
    (8.1, 7.6),
  ];
  final pts = <_ScatterPoint>[];
  for (var c = 0; c < centers.length; c++) {
    final (cx, cy) = centers[c];
    for (var i = 0; i < 95; i++) {
      pts.add(
        _ScatterPoint(
          (cx + normal() * 0.9).clamp(0.4, 9.6),
          (cy + normal() * 0.9).clamp(0.4, 9.6),
          c,
        ),
      );
    }
  }
  return pts;
}();

/// Live miniature thumbnail for the Zoomable scatterplot gallery card.
class const ZoomableScatterplotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableScatterplotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ScatterThumbPainter(gridColor: scheme.outlineVariant),
    );
  }
}

class _ScatterThumbPainter({required final Color gridColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final x = scaleLinear(domain: [0, 10], range: [pad, size.width - pad]);
    final y = scaleLinear(domain: [0, 10], range: [size.height - pad, pad]);

    // One path for the grid and one dot path per cluster.
    final gridPath = Path();
    for (var t = 2; t <= 8; t += 2) {
      gridPath
        ..moveTo(x(t), pad)
        ..lineTo(x(t), size.height - pad)
        ..moveTo(pad, y(t))
        ..lineTo(size.width - pad, y(t));
    }
    canvas.drawPath(
      gridPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = gridColor.withValues(alpha: 0.65)
        ..strokeWidth = 0.8,
    );

    final dotPaths = <int, Path>{};
    for (var i = 0; i < _scatterPoints.length; i += 2) {
      final p = _scatterPoints[i];
      (dotPaths[p.cluster] ??= Path()).addOval(
        Rect.fromCircle(center: Offset(x(p.x), y(p.y)), radius: 2.3),
      );
    }
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: cluster, value: path) in dotPaths.entries) {
      dotPaint.color = _palette[cluster % _palette.length].withValues(
        alpha: 0.85,
      );
      canvas.drawPath(path, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterThumbPainter oldDelegate) =>
      gridColor != oldDelegate.gridColor;
}

/// Interactive Zoomable scatterplot (`@d3/zoomable-scatterplot`).
class const ZoomableScatterplotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableScatterplotPage].
  this;

  @override
  State<ZoomableScatterplotPage> createState() =>
      _ZoomableScatterplotPageState();
}

class _ZoomableScatterplotPageState()
    extends State<ZoomableScatterplotPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (0.5, 16)
    ..duration = 450;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  final AxisPaintCache _axisCache = AxisPaintCache();
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
    } else {
      _zoom.interrupt();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => _zoom.transform(zoomIdentity, animate: true),
            icon: const Icon(Icons.center_focus_strong, size: 16),
            label: const Text('Reset zoom'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1.5, animate: true),
            icon: const Icon(Icons.zoom_in, size: 16),
            label: const Text('Zoom in'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1 / 1.5, animate: true),
            icon: const Icon(Icons.zoom_out, size: 16),
            label: const Text('Zoom out'),
          ),
        ],
      ),
      readout: ValueListenableBuilder<ZoomTransform>(
        valueListenable: _zoom,
        builder: (context, t, _) => Text(
          'Scroll, pinch, or drag to pan & zoom · '
          'k = ${t.k.toStringAsFixed(2)}× · '
          'tx = ${t.x.toStringAsFixed(0)} · ty = ${t.y.toStringAsFixed(0)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      chart: D3ZoomView(
        controller: _zoom,
        child: CustomPaint(
          painter: _ZoomableScatterPainter(
            controller: _zoom,
            colorScheme: scheme,
            axisCache: _axisCache,
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView, '
          'ZoomTransform.rescaleX/Y), flutter_d3_scale_port, '
          'flutter_d3_axis_port, flutter_d3_random_port (randomNormal, '
          'randomLcg), and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _ZoomableScatterPainter({
  required final D3ZoomController controller,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: controller);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 48.0;
    const marginRight = 20.0;
    const marginTop = 20.0;
    const marginBottom = 36.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final baseX = scaleLinear(domain: [0, 10], range: [0, plotW]);
    final baseY = scaleLinear(domain: [0, 10], range: [plotH, 0]);
    final t = controller.value;

    final zx = t.rescaleX(baseX);
    final zy = t.rescaleY(baseY);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.linear(AxisOrientation.bottom, zx)
      ..ticksCount(math.max(4, (plotW / 90).floor()))
      ..tickSizeOuter = 0;
    final leftAxis = Axis.linear(AxisOrientation.left, zy)
      ..ticksCount(math.max(4, (plotH / 70).floor()))
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );
    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(marginLeft, marginTop, plotW, plotH))
      ..translate(marginLeft, marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.8);

    for (final p in _scatterPoints) {
      final px = zx(p.x);
      final py = zy(p.y);
      if (px < -10 || px > plotW + 10 || py < -10 || py > plotH + 10) continue;
      fillPaint.color = _palette[p.cluster % _palette.length].withValues(
        alpha: 0.85,
      );
      final center = Offset(px, py);
      canvas
        ..drawCircle(center, 4.5, fillPaint)
        ..drawCircle(center, 4.5, strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableScatterPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
