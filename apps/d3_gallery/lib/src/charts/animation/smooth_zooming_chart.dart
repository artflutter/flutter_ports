// Original code, not ported from D3: Smooth zooming (@d3/smooth-zooming).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const double _worldWidth = 960;
const double _worldHeight = 540;
const double _dotRadius = 6;
const double _step = _dotRadius * 2;
const int _dotCount = 240;

final class const _PhylloPoint({
  required final int index,
  required final double x,
  required final double y,
  required final Color color,
});

final List<_PhylloPoint> _points = _buildPoints();

List<_PhylloPoint> _buildPoints() {
  final rainbow = interpolateRainbow.toUiColorInterpolator();
  final theta = math.pi * (3 - math.sqrt(5));
  const cx = _worldWidth * 0.5;
  const cy = _worldHeight * 0.5;
  return List<_PhylloPoint>.generate(_dotCount, (i) {
    final r = _step * math.sqrt(i + 0.5);
    final a = theta * i;
    return _PhylloPoint(
      index: i,
      x: cx + r * math.cos(a),
      y: cy + r * math.sin(a),
      color: rainbow(i / _dotCount),
    );
  });
}

/// Curated tour order visiting varied distances across the phyllotaxis spiral.
const List<int> _tourStops = <int>[
  0,
  148,
  42,
  215,
  86,
  174,
  19,
  232,
  112,
  64,
  196,
  8,
];

const ZoomView _overviewView = (_worldWidth * 0.5, _worldHeight * 0.5, 420);

enum _RhoPreset(final String label, final double value) {
  flat('ρ = 1.0', 1),
  standard('ρ = √2', math.sqrt2),
  highArc('ρ = 2.0', 2),
}

/// Live miniature thumbnail for the Smooth zooming gallery card.
class const SmoothZoomingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SmoothZoomingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SmoothZoomingPainter(
        view: const (_worldWidth * 0.5, _worldHeight * 0.5, 360),
        targetIndex: 42,
        flightFrom: (_points[0].x, _points[0].y),
        flightTo: (_points[42].x, _points[42].y),
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive van Wijk & Nuij smooth zooming animation (`@d3/smooth-zooming`).
class const SmoothZoomingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SmoothZoomingPage].
  this;

  @override
  State<SmoothZoomingPage> createState() => _SmoothZoomingPageState();
}

class _SmoothZoomingPageState()
    extends State<SmoothZoomingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..addListener(_onTick)
    ..addStatusListener(_onStatus);

  final ValueNotifier<ZoomView> _view = ValueNotifier<ZoomView>(_overviewView);

  _RhoPreset _rhoPreset = _RhoPreset.standard;
  bool _playing = true;
  int _tourCursor = 0;
  int? _targetIndex = _tourStops[0];
  ZoomInterpolator? _interpolator;
  (double, double)? _flightFrom;
  (double, double)? _flightTo;

  @override
  void initState() {
    super.initState();
    _flyToPoint(_tourStops[0]);
  }

  void _flyToView(ZoomView target, {int? targetIndex}) {
    final from = _view.value;
    final interp = interpolateZoom.rho(_rhoPreset.value)(from, target);
    _interpolator = interp;
    _flightFrom = (from.$1, from.$2);
    _flightTo = (target.$1, target.$2);
    _targetIndex = targetIndex;

    final ms = interp.duration.isFinite
        ? interp.duration.clamp(550.0, 3200.0).round()
        : 1200;
    _controller
      ..stop()
      ..duration = Duration(milliseconds: ms)
      ..value = 0
      ..forward();
  }

  void _flyToPoint(int index) {
    final p = _points[index];
    _flyToView((p.x, p.y, _dotRadius * 2 + 28), targetIndex: index);
  }

  void _onTick() {
    final interp = _interpolator;
    if (interp == null) return;
    final t = easeCubicInOut(_controller.value);
    _view.value = interp(t);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _playing) {
      _tourCursor = (_tourCursor + 1) % _tourStops.length;
      final nextIndex = _tourStops[_tourCursor];
      setState(() {});
      _flyToPoint(nextIndex);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      if (_controller.isAnimating) return;
      if (_controller.value > 0 && _controller.value < 1) {
        _controller.forward();
      } else {
        _tourCursor = (_tourCursor + 1) % _tourStops.length;
        _flyToPoint(_tourStops[_tourCursor]);
      }
    }
  }

  void _resetOverview() {
    setState(() => _playing = false);
    _flyToView(_overviewView);
  }

  void _handleTap(Offset localPosition, Size size) {
    final view = _view.value;
    final minDim = math.min(size.width, size.height);
    if (minDim <= 0) return;
    final k = minDim / view.$3;
    final wx = (localPosition.dx - size.width * 0.5) / k + view.$1;
    final wy = (localPosition.dy - size.height * 0.5) / k + view.$2;

    var bestIdx = -1;
    var bestD2 = (_dotRadius + 10 / k) * (_dotRadius + 10 / k);
    for (final p in _points) {
      final dx = wx - p.x;
      final dy = wy - p.y;
      final d2 = dx * dx + dy * dy;
      if (d2 <= bestD2) {
        bestD2 = d2;
        bestIdx = p.index;
      }
    }

    if (bestIdx >= 0) {
      setState(() => _playing = false);
      _flyToPoint(bestIdx);
    } else {
      _resetOverview();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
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
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _playing = false);
              _tourCursor = (_tourCursor + 1) % _tourStops.length;
              _flyToPoint(_tourStops[_tourCursor]);
            },
            icon: const Icon(Icons.skip_next, size: 18),
            label: const Text('Next Stop'),
          ),
          FilledButton.tonalIcon(
            onPressed: _resetOverview,
            icon: const Icon(Icons.zoom_out_map, size: 16),
            label: const Text('Overview'),
          ),
          const SizedBox(width: 4),
          Text(
            'Curvature',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final preset in _RhoPreset.values)
            ChoiceChip(
              label: Text(preset.label),
              selected: _rhoPreset == preset,
              onSelected: (_) {
                setState(() => _rhoPreset = preset);
                final idx = _targetIndex;
                if (idx != null) {
                  _flyToPoint(idx);
                }
              },
            ),
        ],
      ),
      readout: ValueListenableBuilder<ZoomView>(
        valueListenable: _view,
        builder: (context, view, _) {
          final zoomFactor = _overviewView.$3 / math.max(1e-3, view.$3);
          final targetLabel = _targetIndex == null
              ? 'Overview'
              : 'Dot #${_targetIndex! + 1}';
          return Text(
            'Target: $targetLabel · '
            'Zoom: ${zoomFactor.toStringAsFixed(2)}× · '
            'w = ${view.$3.toStringAsFixed(1)} · '
            '${_rhoPreset.label} · Click any dot to fly there',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (d) => _handleTap(d.localPosition, size),
              child: ClipRect(
                child: ValueListenableBuilder<ZoomView>(
                  valueListenable: _view,
                  builder: (context, view, _) => CustomPaint(
                    size: size,
                    painter: _SmoothZoomingPainter(
                      view: view,
                      targetIndex: _targetIndex,
                      flightFrom: _flightFrom,
                      flightTo: _flightTo,
                      colorScheme: scheme,
                      compact: false,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_interpolate_port (interpolateZoom, '
          'InterpolateZoom.rho), flutter_d3_ease_port (easeCubicInOut), and '
          'flutter_d3_scale_chromatic_port (interpolateRainbow). Follows the '
          'van Wijk & Nuij hyperbolic zoom-pan trajectory.',
    );
  }
}

class _SmoothZoomingPainter({
  required final ZoomView view,
  required final int? targetIndex,
  required final (double, double)? flightFrom,
  required final (double, double)? flightTo,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view, for the alpha of the thumbnail
  /// hairlines.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final minDim = math.min(size.width, size.height);
    if (minDim <= 0) return;

    final dark = colorScheme.brightness == Brightness.dark;
    final bgColor = dark ? const Color(0xFF0E131D) : const Color(0xFFFAFBFD);
    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    final (ux, uy, w) = view;
    final k = minDim / math.max(1e-3, w);

    canvas
      ..save()
      ..translate(size.width * 0.5, size.height * 0.5)
      ..scale(k)
      ..translate(-ux, -uy);

    // A thumbnail draws its thin strokes as hairlines (width 0, one device
    // pixel): the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    double ink(double alpha, double width) =>
        (alpha * width * devicePixelRatio).clamp(0.0, 1.0);

    // Draw subtle spiral guide rings.
    final ringAlpha = dark ? 0.16 : 0.25;
    final ringPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(
        alpha: compact ? ink(ringAlpha, 0.6) : ringAlpha,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 0.9 / k;
    const center = Offset(_worldWidth * 0.5, _worldHeight * 0.5);
    for (var r = 60.0; r <= 200.0; r += 70.0) {
      canvas.drawCircle(center, r, ringPaint);
    }

    // Draw subtle trajectory chord between previous and current focus.
    final from = flightFrom;
    final to = flightTo;
    if (from != null && to != null) {
      final dx = to.$1 - from.$1;
      final dy = to.$2 - from.$2;
      if (dx * dx + dy * dy > 1) {
        canvas.drawLine(
          Offset(from.$1, from.$2),
          Offset(to.$1, to.$2),
          Paint()
            ..color = colorScheme.primary.withValues(
              alpha: compact ? ink(0.35, 1) : 0.28,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 0 : 1.4 / k,
        );
      }
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.2 / k
      ..color = colorScheme.surface.withValues(
        alpha: compact ? ink(0.7, 0.6) : 0.7,
      );

    for (final p in _points) {
      final pos = Offset(p.x, p.y);
      fillPaint.color = p.color;
      canvas.drawCircle(pos, _dotRadius, fillPaint);
      if (p.index == targetIndex) {
        canvas
          ..drawCircle(
            pos,
            _dotRadius + 2.6,
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.85)
              ..style = PaintingStyle.stroke
              ..strokeWidth = (compact ? 1.2 : 1.8) / k,
          )
          ..drawCircle(pos, _dotRadius, strokePaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SmoothZoomingPainter oldDelegate) =>
      view != oldDelegate.view ||
      targetIndex != oldDelegate.targetIndex ||
      flightFrom != oldDelegate.flightFrom ||
      flightTo != oldDelegate.flightTo ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
