// Original code, not ported from D3: Predator and prey (@mbostock/predator-and-prey).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _OdeSample(
  final double t,
  final double prey,
  final double predator,
);

/// Integrates the classic Lotka–Volterra coupled ODE using 4th-order
/// Runge–Kutta so closed phase-space orbits stay energy-conserving:
///   dx/dt = alpha * x - beta * x * y   (Snowshoe hare / prey)
///   dy/dt = delta * x * y - gamma * y  (Canada lynx / predator)
List<_OdeSample> _integrateLotkaVolterra({
  required double alpha,
  required double beta,
  required double gamma,
  double delta = 0.02,
  double x0 = 40,
  double y0 = 14,
  double tMax = 30,
  int steps = 360,
}) {
  final dt = tMax / steps;
  final out = <_OdeSample>[];
  var x = x0;
  var y = y0;

  double dx(double px, double py) => alpha * px - beta * px * py;
  double dy(double px, double py) => delta * px * py - gamma * py;

  for (var i = 0; i <= steps; i++) {
    out.add(_OdeSample(i * dt, x, y));
    final k1x = dx(x, y);
    final k1y = dy(x, y);
    final k2x = dx(x + 0.5 * dt * k1x, y + 0.5 * dt * k1y);
    final k2y = dy(x + 0.5 * dt * k1x, y + 0.5 * dt * k1y);
    final k3x = dx(x + 0.5 * dt * k2x, y + 0.5 * dt * k2y);
    final k3y = dy(x + 0.5 * dt * k2x, y + 0.5 * dt * k2y);
    final k4x = dx(x + dt * k3x, y + dt * k3y);
    final k4y = dy(x + dt * k3x, y + dt * k3y);
    x = math.max(0.1, x + (dt / 6) * (k1x + 2 * k2x + 2 * k3x + k4x));
    y = math.max(0.1, y + (dt / 6) * (k1y + 2 * k2y + 2 * k3y + k4y));
  }
  return out;
}

final List<_OdeSample> _thumbSamples = _integrateLotkaVolterra(
  alpha: 0.65,
  beta: 0.032,
  gamma: 0.55,
  steps: 220,
);

/// Live miniature thumbnail for the Predator and prey gallery card.
class const PredatorAndPreyThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PredatorAndPreyThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PredatorPreyPainter(
        samples: _thumbSamples,
        eqPrey: 0.55 / 0.02,
        eqPredator: 0.65 / 0.032,
        phaseIndex: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
    );
  }
}

/// Interactive Lotka–Volterra Predator and prey dynamics essay
/// (`@mbostock/predator-and-prey`).
class const PredatorAndPreyPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PredatorAndPreyPage].
  this;

  @override
  State<PredatorAndPreyPage> createState() => _PredatorAndPreyPageState();
}

class _PredatorAndPreyPageState()
    extends State<PredatorAndPreyPage>
    with SingleTickerProviderStateMixin {
  double _alpha = 0.65; // prey growth rate
  double _beta = 0.032; // predation rate
  double _gamma = 0.55; // predator mortality rate
  static const double _delta = 0.02; // predator reproduction per prey

  bool _playing = true;
  late List<_OdeSample> _samples = _recompute();
  final ValueNotifier<int> _phaseIndex = ValueNotifier<int>(0);
  final AxisPaintCache _axisCache = AxisPaintCache();
  late final AnimationController _ticker;

  static final d3fmt.NumberFormat _numFmt = d3fmt.format('.1f');

  List<_OdeSample> _recompute() =>
      _integrateLotkaVolterra(alpha: _alpha, beta: _beta, gamma: _gamma);

  @override
  void initState() {
    super.initState();
    _ticker =
        AnimationController(vsync: this, duration: const Duration(seconds: 9))
          ..addListener(() {
            final idx = (_ticker.value * (_samples.length - 1)).round();
            if (_phaseIndex.value != idx) {
              _phaseIndex.value = idx;
            }
          })
          ..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _phaseIndex.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _playing = !_playing;
      if (_playing) {
        _ticker.repeat();
      } else {
        _ticker.stop();
      }
    });
  }

  void _updateParams({double? alpha, double? beta, double? gamma}) {
    setState(() {
      if (alpha != null) _alpha = alpha;
      if (beta != null) _beta = beta;
      if (gamma != null) _gamma = gamma;
      _samples = _recompute();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final eqPrey = _gamma / _delta;
    final eqPred = _alpha / _beta;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          _ParamSlider(
            label: 'Prey growth α',
            value: _alpha,
            min: 0.35,
            max: 1.10,
            fmt: _alpha.toStringAsFixed(2),
            onChanged: (v) => _updateParams(alpha: v),
          ),
          _ParamSlider(
            label: 'Predation β',
            value: _beta,
            min: 0.018,
            max: 0.055,
            fmt: _beta.toStringAsFixed(3),
            onChanged: (v) => _updateParams(beta: v),
          ),
          _ParamSlider(
            label: 'Lynx decay γ',
            value: _gamma,
            min: 0.30,
            max: 0.95,
            fmt: _gamma.toStringAsFixed(2),
            onChanged: (v) => _updateParams(gamma: v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _phaseIndex,
        builder: (context, idx, _) {
          final s = _samples[idx.clamp(0, _samples.length - 1)];
          return Text(
            't = ${_numFmt(s.t)} yr · Hare (prey) = ${_numFmt(s.prey)} · '
            'Lynx (predator) = ${_numFmt(s.predator)} · '
            'Equilibrium (${_numFmt(eqPrey)}, ${_numFmt(eqPred)})',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          void scrub(Offset pos) {
            final leftW = size.width * 0.56;
            if (pos.dx <= leftW) {
              const mL = 48.0;
              const mR = 16.0;
              final plotW = math.max<double>(20, leftW - mL - mR);
              final t = ((pos.dx - mL) / plotW).clamp(0.0, 1.0);
              final idx = (t * (_samples.length - 1)).round();
              if (_playing) {
                _ticker.stop();
                setState(() => _playing = false);
              }
              _phaseIndex.value = idx;
            }
          }

          return MouseRegion(
            onHover: (e) {
              if (!_playing) scrub(e.localPosition);
            },
            child: GestureDetector(
              onTapDown: (d) => scrub(d.localPosition),
              onPanUpdate: (d) => scrub(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _PredatorPreyPainter(
                  samples: _samples,
                  eqPrey: eqPrey,
                  eqPredator: eqPred,
                  phaseIndex: _phaseIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with 4th-order Runge–Kutta Lotka–Volterra integration, '
          'flutter_d3_scale_port, flutter_d3_axis_port, '
          'flutter_d3_shape_port (line), and flutter_d3_format_port.',
    );
  }
}

class const _ParamSlider({
  required final String label,
  required final double value,
  required final double min,
  required final double max,
  required final String fmt,
  required final ValueChanged<double> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      SizedBox(
        width: 94,
        child: Slider(value: value, min: min, max: max, onChanged: onChanged),
      ),
      Text(
        fmt,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(fontFamily: 'monospace'),
      ),
    ],
  );
}

class _PredatorPreyPainter({
  required final List<_OdeSample> samples,
  required final double eqPrey,
  required final double eqPredator,
  required final ValueNotifier<int>? phaseIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: phaseIndex);

  static const Color _hareColor = Color(0xFF0EA5E9);
  static const Color _lynxColor = Color(0xFFF97316);

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;

    var maxPrey = 0.0;
    var maxPred = 0.0;
    for (final s in samples) {
      if (s.prey > maxPrey) maxPrey = s.prey;
      if (s.predator > maxPred) maxPred = s.predator;
    }
    final maxPop = math.max(maxPrey, maxPred) * 1.12;
    final activeIdx = (phaseIndex?.value ?? 0).clamp(0, samples.length - 1);
    final current = samples[activeIdx];

    final splitX = size.width * 0.56;

    // ── Left panel: Time-series oscillation ──────────────────────────────
    {
      final mL = compact ? 6.0 : 48.0;
      final mR = compact ? 6.0 : 18.0;
      final mT = compact ? 10.0 : 36.0;
      final mB = compact ? 10.0 : 38.0;
      final plotW = math.max<double>(16, splitX - mL - mR);
      final plotH = math.max<double>(16, size.height - mT - mB);

      final x = scaleLinear(
        domain: [samples.first.t, samples.last.t],
        range: [0, plotW],
      );
      final y = scaleLinear(domain: [0, maxPop], range: [plotH, 0]);

      if (!compact) {
        _paintTitle(canvas, 'Populations over time', Offset(mL, 10));
        _paintLegendDot(
          canvas,
          Offset(mL + plotW - 134, 15),
          _hareColor,
          'Hare',
        );
        _paintLegendDot(
          canvas,
          Offset(mL + plotW - 68, 15),
          _lynxColor,
          'Lynx',
        );

        final yAxis = Axis.linear(AxisOrientation.left, y)
          ..ticksCount(5)
          ..tickSizeOuter = 0
          ..tickFormat = (v) => '${v.round()}';
        paintAxis(
          canvas,
          yAxis.layout(),
          origin: Offset(mL, mT),
          cache: axisCache,
          style: AxisStyle(
            showDomain: false,
            showTicks: false,
            gridColor: colorScheme.outlineVariant.withValues(alpha: 0.4),
            gridLength: plotW,
            labelStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        );

        final xAxis = Axis.linear(AxisOrientation.bottom, x)
          ..ticksCount(6)
          ..tickSizeOuter = 0
          ..tickFormat = (v) => '${v.round()}y';
        paintAxis(
          canvas,
          xAxis.layout(),
          origin: Offset(mL, mT + plotH),
          cache: axisCache,
          style: AxisStyle(
            domainColor: colorScheme.outlineVariant,
            labelStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        );
      }

      final hareLine = line<_OdeSample>()
        ..x = ((d, _, _) => x(d.t))
        ..y = ((d, _, _) => y(d.prey));
      final lynxLine = line<_OdeSample>()
        ..x = ((d, _, _) => x(d.t))
        ..y = ((d, _, _) => y(d.predator));

      canvas
        ..save()
        ..translate(mL, mT)
        ..drawPath(
          hareLine.toUiPath(samples),
          Paint()
            ..color = _hareColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 1.4 : 2.2,
        )
        ..drawPath(
          lynxLine.toUiPath(samples),
          Paint()
            ..color = _lynxColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 1.4 : 2.2,
        );

      if (!compact) {
        final cx = x(current.t);
        canvas
          ..drawLine(
            Offset(cx, 0),
            Offset(cx, plotH),
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.28)
              ..strokeWidth = 1.0,
          )
          ..drawCircle(
            Offset(cx, y(current.prey)),
            4.5,
            Paint()..color = _hareColor,
          )
          ..drawCircle(
            Offset(cx, y(current.predator)),
            4.5,
            Paint()..color = _lynxColor,
          );
      }
      canvas.restore();
    }

    // Panel divider.
    canvas.drawLine(
      Offset(splitX, compact ? 6 : 16),
      Offset(splitX, size.height - (compact ? 6 : 16)),
      Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.65)
        ..strokeWidth = 1.0,
    );

    // ── Right panel: Phase-space orbit (Prey vs Predator) ────────────────
    {
      final mL = compact ? 8.0 : 48.0;
      final mR = compact ? 8.0 : 22.0;
      final mT = compact ? 10.0 : 36.0;
      final mB = compact ? 10.0 : 38.0;
      final panelW = size.width - splitX;
      final plotW = math.max<double>(16, panelW - mL - mR);
      final plotH = math.max<double>(16, size.height - mT - mB);

      final px = scaleLinear(domain: [0, maxPrey * 1.12], range: [0, plotW]);
      final py = scaleLinear(domain: [0, maxPred * 1.15], range: [plotH, 0]);

      if (!compact) {
        _paintTitle(
          canvas,
          'Phase-space orbit (Hare × Lynx)',
          Offset(splitX + mL, 10),
        );

        final yAxis = Axis.linear(AxisOrientation.left, py)
          ..ticksCount(5)
          ..tickSizeOuter = 0
          ..tickFormat = (v) => '${v.round()}';
        paintAxis(
          canvas,
          yAxis.layout(),
          origin: Offset(splitX + mL, mT),
          cache: axisCache,
          style: AxisStyle(
            domainColor: colorScheme.outlineVariant,
            gridColor: colorScheme.outlineVariant.withValues(alpha: 0.35),
            gridLength: plotW,
            labelStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        );

        final xAxis = Axis.linear(AxisOrientation.bottom, px)
          ..ticksCount(5)
          ..tickSizeOuter = 0
          ..tickFormat = (v) => '${v.round()}';
        paintAxis(
          canvas,
          xAxis.layout(),
          origin: Offset(splitX + mL, mT + plotH),
          cache: axisCache,
          style: AxisStyle(
            domainColor: colorScheme.outlineVariant,
            labelStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
        );
      }

      final orbitLine = line<_OdeSample>()
        ..x = ((d, _, _) => px(d.prey))
        ..y = ((d, _, _) => py(d.predator));

      canvas
        ..save()
        ..translate(splitX + mL, mT);

      // Equilibrium crosshair.
      final ex = px(eqPrey);
      final ey = py(eqPredator);
      canvas
        ..drawLine(
          Offset(ex - 6, ey),
          Offset(ex + 6, ey),
          Paint()
            ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
            ..strokeWidth = 1.2,
        )
        ..drawLine(
          Offset(ex, ey - 6),
          Offset(ex, ey + 6),
          Paint()
            ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
            ..strokeWidth = 1.2,
        )
        ..drawPath(
          orbitLine.toUiPath(samples),
          Paint()
            ..color = colorScheme.primary.withValues(
              alpha: compact ? 0.85 : 0.78,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 1.5 : 2.1,
        );

      // Directional arrowheads along the orbit to show cycle orientation.
      if (!compact && samples.length > 60) {
        final arrowPaint = Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.fill;
        for (final frac in const [0.12, 0.37, 0.62, 0.87]) {
          final i = (frac * (samples.length - 2)).round();
          final a = samples[i];
          final b = samples[i + 1];
          final x0 = px(a.prey);
          final y0 = py(a.predator);
          final angle = math.atan2(py(b.predator) - y0, px(b.prey) - x0);
          canvas
            ..save()
            ..translate(x0, y0)
            ..rotate(angle);
          final tri = Path()
            ..moveTo(5, 0)
            ..lineTo(-4, -3.5)
            ..lineTo(-4, 3.5)
            ..close();
          canvas
            ..drawPath(tri, arrowPaint)
            ..restore();
        }

        // Current synchronized state point on the orbit.
        final sx = px(current.prey);
        final sy = py(current.predator);
        canvas
          ..drawCircle(
            Offset(sx, sy),
            6.5,
            Paint()..color = colorScheme.primary.withValues(alpha: 0.25),
          )
          ..drawCircle(
            Offset(sx, sy),
            4.2,
            Paint()..color = colorScheme.primary,
          );
      }

      canvas.restore();
    }
  }

  void _paintTitle(Canvas canvas, String text, Offset origin) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, origin);
  }

  void _paintLegendDot(Canvas canvas, Offset center, Color color, String text) {
    canvas.drawCircle(center, 4, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx + 8, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PredatorPreyPainter oldDelegate) =>
      samples != oldDelegate.samples ||
      eqPrey != oldDelegate.eqPrey ||
      eqPredator != oldDelegate.eqPredator ||
      colorScheme != oldDelegate.colorScheme;
}
