// Original code, not ported from D3: Scatterplot Tour (@d3/scatterplot-tour).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _TourPoint(
  final int id,
  final double x,
  final double y,
  final int cluster,
);

final class const _ClusterStop(
  final String label,
  final int? clusterIndex,
  final ZoomView view,
);

const List<(String, double, double, double, double)> _clusterSpecs = [
  ('Alpha', -18, 14, 3.8, 3.4),
  ('Beta', 22, 16, 4.4, 3.2),
  ('Gamma', -12, -16, 3.6, 3.8),
  ('Delta', 20, -14, 4.0, 3.5),
];

List<_TourPoint> _buildClusterData() {
  final rng = randomNormal.source(randomLcg(0.314159));
  final points = <_TourPoint>[];
  var id = 0;
  for (var c = 0; c < _clusterSpecs.length; c++) {
    final (_, cx, cy, sx, sy) = _clusterSpecs[c];
    final genX = rng(cx, sx);
    final genY = rng(cy, sy);
    for (var i = 0; i < 68; i++) {
      points.add(_TourPoint(id++, genX(), genY(), c));
    }
  }
  return points;
}

final List<_TourPoint> _tourPoints = _buildClusterData();

final List<_ClusterStop> _tourStops = [
  const _ClusterStop('Overview', null, (2, 0, 82)),
  for (var i = 0; i < _clusterSpecs.length; i++)
    _ClusterStop(_clusterSpecs[i].$1, i, (
      _clusterSpecs[i].$2,
      _clusterSpecs[i].$3,
      24,
    )),
];

/// Converts a data-space point `(dx, dy)` to canvas coordinates for camera
/// [view] `(ux, uy, spanX)`.
Offset _projectView(double dx, double dy, ZoomView view, Rect plotRect) {
  final (ux, uy, spanX) = view;
  final scale = plotRect.width / spanX;
  final cx = plotRect.left + plotRect.width * 0.5;
  final cy = plotRect.top + plotRect.height * 0.5;
  return Offset(cx + (dx - ux) * scale, cy - (dy - uy) * scale);
}

/// Static miniature thumbnail for the Scatterplot Tour gallery card.
class const ScatterplotTourThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ScatterplotTourThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ScatterplotTourPainter(
        view: _tourStops.first.view,
        activeStopIndex: 0,
        hoveredPoint: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Scatterplot Tour visualization (`@d3/scatterplot-tour`).
class const ScatterplotTourPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ScatterplotTourPage].
  this;

  @override
  State<ScatterplotTourPage> createState() => _ScatterplotTourPageState();
}

class _ScatterplotTourPageState()
    extends State<ScatterplotTourPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final ValueNotifier<ZoomView> _view = ValueNotifier<ZoomView>(
    _tourStops.first.view,
  );
  final ValueNotifier<_TourPoint?> _hovered = ValueNotifier<_TourPoint?>(null);

  ZoomInterpolator _interpolator = interpolateZoom(
    _tourStops.first.view,
    _tourStops[1].view,
  );
  int _targetStop = 0;
  bool _playing = true;
  bool _dwelling = false;

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1400),
          )
          ..addListener(_onTick)
          ..addStatusListener(_onStatus);
    _flyTo(1);
  }

  void _flyTo(int stopIndex, {bool keepPlaying = true}) {
    final from = _view.value;
    final to = _tourStops[stopIndex].view;
    _interpolator = interpolateZoom(from, to);
    final ms = _interpolator.duration.round().clamp(650, 2600);
    _targetStop = stopIndex;
    _dwelling = false;
    _playing = keepPlaying;
    _controller
      ..duration = Duration(milliseconds: ms)
      ..forward(from: 0);
  }

  void _onTick() {
    if (_dwelling) return;
    final eased = easeCubicInOut(_controller.value);
    _view.value = _interpolator(eased);
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!_dwelling) {
      _view.value = _tourStops[_targetStop].view;
      if (_playing) {
        _dwelling = true;
        _controller
          ..duration = const Duration(milliseconds: 950)
          ..forward(from: 0);
      }
    } else if (_playing) {
      final next = (_targetStop + 1) % _tourStops.length;
      setState(() => _flyTo(next));
    }
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      final next = (_targetStop + 1) % _tourStops.length;
      setState(() => _flyTo(next));
    }
  }

  void _selectStop(int index) {
    setState(() => _flyTo(index, keepPlaying: false));
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _view.dispose();
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause Tour' : 'Play Tour'),
          ),
          const SizedBox(width: 4),
          for (var i = 0; i < _tourStops.length; i++)
            ChoiceChip(
              avatar: i == 0
                  ? null
                  : Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _palette[(i - 1) % _palette.length],
                        shape: BoxShape.circle,
                      ),
                    ),
              label: Text(_tourStops[i].label),
              selected: _targetStop == i,
              onSelected: (_) => _selectStop(i),
            ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_view, _hovered]),
        builder: (context, _) {
          final hovered = _hovered.value;
          final (ux, uy, w) = _view.value;
          if (hovered == null) {
            return Text(
              'Camera: ${_tourStops[_targetStop].label} · '
              'center (${ux.toStringAsFixed(1)}, ${uy.toStringAsFixed(1)}) · '
              'span ${w.toStringAsFixed(1)} · Hover any dot to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Point #${hovered.id + 1}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                'Cluster ${_clusterSpecs[hovered.cluster].$1}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: _palette[hovered.cluster % _palette.length],
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'x = ${hovered.x.toStringAsFixed(2)}, '
                'y = ${hovered.y.toStringAsFixed(2)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 48.0;
          const marginRight = 20.0;
          const marginTop = 20.0;
          const marginBottom = 36.0;
          final plotRect = Rect.fromLTWH(
            marginLeft,
            marginTop,
            math.max(40, size.width - marginLeft - marginRight),
            math.max(40, size.height - marginTop - marginBottom),
          );

          void hitTest(Offset local) {
            if (!plotRect.contains(local)) {
              _hovered.value = null;
              return;
            }
            final view = _view.value;
            _TourPoint? best;
            var bestD2 = 16.0 * 16.0;
            for (final p in _tourPoints) {
              final pt = _projectView(p.x, p.y, view, plotRect);
              final dx = pt.dx - local.dx;
              final dy = pt.dy - local.dy;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestD2) {
                bestD2 = d2;
                best = p;
              }
            }
            _hovered.value = best;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: ListenableBuilder(
                listenable: Listenable.merge([_view, _hovered]),
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _ScatterplotTourPainter(
                    view: _view.value,
                    activeStopIndex: _targetStop,
                    hoveredPoint: _hovered.value,
                    colorScheme: scheme,
                    compact: false,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_interpolate_port (interpolateZoom, '
          'van Wijk & Nuij smooth zoom-and-pan trajectories), '
          'flutter_d3_ease_port (easeCubicInOut), flutter_d3_random_port '
          '(randomLcg, randomNormal), flutter_d3_scale_port (scaleLinear), '
          'and flutter_d3_scale_chromatic_port (schemeTableau10).',
    );
  }
}

class _ScatterplotTourPainter({
  required final ZoomView view,
  required final int activeStopIndex,
  required final _TourPoint? hoveredPoint,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 8.0 : 48.0;
    final marginRight = compact ? 8.0 : 20.0;
    final marginTop = compact ? 8.0 : 20.0;
    final marginBottom = compact ? 8.0 : 36.0;

    final plotRect = Rect.fromLTWH(
      marginLeft,
      marginTop,
      math.max(24, size.width - marginLeft - marginRight),
      math.max(24, size.height - marginTop - marginBottom),
    );

    final (ux, uy, spanX) = view;
    final spanY = spanX * (plotRect.height / plotRect.width);
    final xScale = scaleLinear(
      domain: [ux - spanX * 0.5, ux + spanX * 0.5],
      range: [plotRect.left, plotRect.right],
    );
    final yScale = scaleLinear(
      domain: [uy - spanY * 0.5, uy + spanY * 0.5],
      range: [plotRect.bottom, plotRect.top],
    );

    // Paint dynamic gridlines and tick labels outside clip.
    if (!compact) {
      final gridPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.4)
        ..strokeWidth = 1;
      final labelStyle = TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontSize: 10.5,
        fontFamily: 'monospace',
      );

      for (final tx in xScale.ticks(7)) {
        final gx = xScale(tx);
        if (gx < plotRect.left || gx > plotRect.right) continue;
        canvas.drawLine(
          Offset(gx, plotRect.top),
          Offset(gx, plotRect.bottom),
          gridPaint,
        );
        final tp = TextPainter(
          text: TextSpan(text: tx.toStringAsFixed(0), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(gx - tp.width * 0.5, plotRect.bottom + 8));
      }

      for (final ty in yScale.ticks(5)) {
        final gy = yScale(ty);
        if (gy < plotRect.top || gy > plotRect.bottom) continue;
        canvas.drawLine(
          Offset(plotRect.left, gy),
          Offset(plotRect.right, gy),
          gridPaint,
        );
        final tp = TextPainter(
          text: TextSpan(text: ty.toStringAsFixed(0), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(plotRect.left - tp.width - 8, gy - tp.height * 0.5),
        );
      }

      // Plot frame border.
      canvas.drawRect(
        plotRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colorScheme.outlineVariant,
      );
    }

    // Clip to plot area for points and cluster halos.
    canvas
      ..save()
      ..clipRect(plotRect);

    // Subtle cluster target rings.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.0 : 1.4;
    for (var i = 0; i < _clusterSpecs.length; i++) {
      final (name, cx, cy, sx, _) = _clusterSpecs[i];
      final center = _projectView(cx, cy, view, plotRect);
      final ringR = (sx * 2.5) * (plotRect.width / spanX);
      final color = _palette[i % _palette.length];
      final isFocused = !compact && activeStopIndex == i + 1;
      ringPaint.color = color.withValues(alpha: isFocused ? 0.45 : 0.16);
      canvas.drawCircle(center, ringR, ringPaint);

      if (!compact) {
        final tp = TextPainter(
          text: TextSpan(
            text: name,
            style: TextStyle(
              color: color.withValues(alpha: isFocused ? 0.95 : 0.55),
              fontSize: isFocused ? 13 : 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(center.dx - tp.width * 0.5, center.dy - ringR - 16),
        );
      }
    }

    // Draw points.
    final zoomFactor = (82.0 / spanX).clamp(0.8, 3.4);
    final baseR = compact ? 2.1 : (3.8 + zoomFactor * 1.1);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.4 : 1.1;

    for (final p in _tourPoints) {
      final pt = _projectView(p.x, p.y, view, plotRect);
      if (!plotRect.inflate(16).contains(pt)) continue;
      final isHovered = !compact && hoveredPoint?.id == p.id;
      final color = _palette[p.cluster % _palette.length];
      final r = isHovered ? baseR + 3.0 : baseR;
      fillPaint.color = color.withValues(alpha: isHovered ? 1.0 : 0.82);
      strokePaint.color = isHovered
          ? colorScheme.onSurface
          : colorScheme.surface.withValues(alpha: 0.75);
      canvas
        ..drawCircle(pt, r, fillPaint)
        ..drawCircle(pt, r, strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScatterplotTourPainter oldDelegate) =>
      view != oldDelegate.view ||
      activeStopIndex != oldDelegate.activeStopIndex ||
      hoveredPoint != oldDelegate.hoveredPoint ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
