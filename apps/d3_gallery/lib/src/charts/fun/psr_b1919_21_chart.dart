// Original code, not ported from D3: PSR B1919+21 Pulsar Plot (@d3/psr-b1919-21).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const int _pulseCount = 80;
const int _sampleCount = 120;
const double _pulsarPeriodSeconds = 1.3373;

final class _PulseTrace(
  final int pulseNumber,
  final List<double> samples,
  final double peakIntensity,
  final double peakPhase,
);

/// Synthesizes 80 consecutive radio-pulse traces modeled after Harold Craft's
/// 1970 Arecibo observations of pulsar CP 1919 (PSR B1919+21), featuring
/// characteristic drifting sub-pulses, bimodal peaks, and receiver noise.
List<_PulseTrace> _buildPulsarData(int count, int samples) {
  final rng = randomLcg(0.191921);
  final normal = randomNormal.source(rng)();
  final traces = <_PulseTrace>[];

  for (var r = 0; r < count; r++) {
    final rowT = r / math.max(1, count - 1);
    final values = List<double>.filled(samples, 0);

    // Slow macro envelope so top & bottom rows frame the iconic silhouette.
    final macro =
        0.52 +
        0.48 * math.sin(rowT * math.pi) +
        0.18 * math.cos(rowT * math.pi * 5.2 + 0.6);

    // Drifting sub-pulse band (PSR B1919+21's famous marching sub-pulses).
    final driftCycle = (r * 0.23) % 1.0;
    final primaryCenter = 0.34 + 0.24 * (1.0 - driftCycle) + normal() * 0.018;
    final secondaryCenter =
        0.44 + 0.16 * math.sin(r * 0.31 + 1.2) + normal() * 0.02;
    final tertiaryCenter = 0.29 + 0.34 * ((r * 0.17 + 0.4) % 1.0);

    final primaryAmp =
        (0.45 + 0.72 * rng().clamp(0.1, 1.0)) *
        macro *
        (r % 11 == 3 ? 1.48 : 1.0);
    final secondaryAmp = (0.30 + 0.55 * rng()) * macro;
    final tertiaryAmp = (0.18 + 0.42 * rng()) * macro;

    final w1 = 0.022 + rng() * 0.022;
    final w2 = 0.028 + rng() * 0.026;
    final w3 = 0.018 + rng() * 0.018;

    var maxVal = 0.0;
    var maxIdx = samples ~/ 2;

    for (var s = 0; s < samples; s++) {
      final u = s / (samples - 1);
      // Central pulse window tapers smoothly to quiet receiver baseline.
      final window = math.exp(-math.pow((u - 0.5) / 0.24, 4));
      final p1 = primaryAmp * math.exp(-math.pow((u - primaryCenter) / w1, 2));
      final p2 =
          secondaryAmp * math.exp(-math.pow((u - secondaryCenter) / w2, 2));
      final p3 =
          tertiaryAmp * math.exp(-math.pow((u - tertiaryCenter) / w3, 2));

      // Fine-grain scintillation + receiver baseline jitter.
      final ripple =
          0.09 *
          window *
          (0.5 + 0.5 * math.sin(u * 48 + r * 1.7)) *
          (0.4 + 0.6 * rng());
      final baselineNoise = (0.018 + 0.025 * rng()) * (0.45 + 0.55 * window);

      final v = math.max<double>(
        0,
        (p1 + p2 + p3) * window + ripple + baselineNoise,
      );
      values[s] = v;
      if (v > maxVal) {
        maxVal = v;
        maxIdx = s;
      }
    }

    traces.add(
      _PulseTrace(r + 1, values, maxVal, (maxIdx / (samples - 1) - 0.5) * 0.09),
    );
  }
  return traces;
}

final List<_PulseTrace> _pulsarTraces = _buildPulsarData(
  _pulseCount,
  _sampleCount,
);
final List<_PulseTrace> _thumbPulsarTraces = _buildPulsarData(26, 64);

/// Static miniature thumbnail for the PSR B1919+21 gallery card.
class const PsrB191921Thumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PsrB191921Thumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PulsarPainter(
        traces: _thumbPulsarTraces,
        amplitude: 1.25,
        overlap: 4.2,
        classicBlack: true,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive PSR B1919+21 pulsar radio-pulse ridgeline plot
/// (`@d3/psr-b1919-21`).
class const PsrB191921Page({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PsrB191921Page].
  this;

  @override
  State<PsrB191921Page> createState() => _PsrB191921PageState();
}

class _PsrB191921PageState() extends State<PsrB191921Page> {
  double _amplitude = 1.2;
  double _overlap = 4.2;
  bool _classicBlack = true;
  final ValueNotifier<int?> _hoveredRow = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredRow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Amplitude',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 128,
                child: Slider(
                  value: _amplitude,
                  min: 0.5,
                  max: 2.2,
                  divisions: 17,
                  onChanged: (v) => setState(() => _amplitude = v),
                ),
              ),
              Text(
                '${_amplitude.toStringAsFixed(1)}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Overlap',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 128,
                child: Slider(
                  value: _overlap,
                  min: 1.5,
                  max: 7,
                  divisions: 22,
                  onChanged: (v) => setState(() => _overlap = v),
                ),
              ),
              Text(
                '${_overlap.toStringAsFixed(1)}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          ChoiceChip(
            label: const Text('Classic Black'),
            selected: _classicBlack,
            onSelected: (_) => setState(() => _classicBlack = true),
          ),
          ChoiceChip(
            label: const Text('Adaptive Theme'),
            selected: !_classicBlack,
            onSelected: (_) => setState(() => _classicBlack = false),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredRow,
        builder: (context, row, _) {
          if (row == null || row < 0 || row >= _pulsarTraces.length) {
            return Text(
              'PSR B1919+21 (CP 1919) · 80 stacked radio pulses · '
              'Period ${_pulsarPeriodSeconds.toStringAsFixed(4)} s · '
              'Hover or tap any trace to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final trace = _pulsarTraces[row];
          final elapsed = (trace.pulseNumber - 1) * _pulsarPeriodSeconds;
          final peakMjy = (trace.peakIntensity * 240).round();
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Pulse #${trace.pulseNumber.toString().padLeft(2, '0')} / '
                '$_pulseCount',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
              Text(
                't = +${elapsed.toStringAsFixed(2)} s',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurface,
                ),
              ),
              Text(
                'Peak ~$peakMjy mJy',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Phase ${trace.peakPhase >= 0 ? '+' : ''}'
                '${(trace.peakPhase * 1000).toStringAsFixed(1)} ms',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const padTop = 44.0;
          const padBottom = 26.0;
          final spanY = math.max<double>(1, size.height - padTop - padBottom);

          void locate(Offset local) {
            final t = ((local.dy - padTop) / spanY).clamp(0.0, 1.0);
            final idx = (t * (_pulsarTraces.length - 1)).round();
            if (_hoveredRow.value != idx) {
              _hoveredRow.value = idx;
            }
          }

          return MouseRegion(
            cursor: SystemMouseCursors.precise,
            onHover: (e) => locate(e.localPosition),
            onExit: (_) => _hoveredRow.value = null,
            child: GestureDetector(
              onTapDown: (d) => locate(d.localPosition),
              onPanUpdate: (d) => locate(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _PulsarPainter(
                  traces: _pulsarTraces,
                  amplitude: _amplitude,
                  overlap: _overlap,
                  classicBlack: _classicBlack,
                  colorScheme: scheme,
                  compact: false,
                ),
                foregroundPainter: _PulsarHoverPainter(
                  traces: _pulsarTraces,
                  amplitude: _amplitude,
                  overlap: _overlap,
                  classicBlack: _classicBlack,
                  hoveredRow: _hoveredRow,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Stacked occluded radio-pulse ridgelines inspired by Harold Craft '
          "(1970) and Joy Division's Unknown Pleasures. Built with "
          'flutter_d3_shape_port (area, line, curveMonotoneX), '
          'flutter_d3_scale_port (scaleLinear), and flutter_d3_random_port.',
    );
  }
}

/// Pre-built mask and ridge paths of one pulsar layout.
final class _PulsarGeometry(
  final List<Path> masks,
  final List<Path> lines,
  final int reach,
);

final Map<(List<_PulseTrace>, Size, double, double, bool), _PulsarGeometry>
_pulsarGeometryCache = {};

/// Builds (or reuses) the paths of [traces] for one size and setting, so a
/// hover or a scroll repaint issues draws only.
_PulsarGeometry _pulsarGeometry(
  List<_PulseTrace> traces,
  Size size,
  double amplitude,
  double overlap, {
  required bool compact,
}) {
  final key = (traces, size, amplitude, overlap, compact);
  final cached = _pulsarGeometryCache.remove(key);
  if (cached != null) return _pulsarGeometryCache[key] = cached;

  final padX = compact ? 10.0 : math.max<double>(36, size.width * 0.14);
  final padTop = compact ? 14.0 : 44.0;
  final padBottom = compact ? 8.0 : 26.0;
  final n = traces.length;
  final samples = traces.first.samples.length;
  final xScale = scaleLinear(
    domain: [0, samples - 1],
    range: [padX, size.width - padX],
  );
  final rowStep = (size.height - padTop - padBottom) / math.max(1, n - 1);
  final peakHeight = rowStep * overlap * amplitude;
  // Thumbnails trace straight segments: the cubic detail is invisible there.
  final curve = compact ? curveLinear : curveMonotoneX;

  final masks = <Path>[];
  final lines = <Path>[];
  var maxValue = 0.0;
  for (var r = 0; r < n; r++) {
    final baseline = padTop + r * rowStep;
    final rowSamples = traces[r].samples;
    for (final v in rowSamples) {
      if (v > maxValue) maxValue = v;
    }

    final areaGen = area<double>()
      ..x = ((_, i, _) => xScale(i))
      ..y0Const(baseline + 1.5)
      ..y1 = ((v, _, _) => baseline - v * peakHeight)
      ..curve = curve;

    final lineGen = line<double>()
      ..x = ((_, i, _) => xScale(i))
      ..y = ((v, _, _) => baseline - v * peakHeight)
      ..curve = curve;

    masks.add(areaGen.toUiPath(rowSamples));
    lines.add(lineGen.toUiPath(rowSamples));
  }
  // Rows below a trace that can occlude it: the highest peak plus the stroke.
  final reach = rowStep > 0
      ? ((maxValue * peakHeight + 4) / rowStep).ceil() + 1
      : n;

  if (_pulsarGeometryCache.length >= 8) {
    _pulsarGeometryCache.remove(_pulsarGeometryCache.keys.first);
  }
  return _pulsarGeometryCache[key] = _PulsarGeometry(masks, lines, reach);
}

/// The background, ridge and highlight colors of one palette.
(Color, Color, Color) _pulsarColors(
  ColorScheme colorScheme, {
  required bool classicBlack,
}) => classicBlack
    ? (
        const Color(0xFF0A0B0E),
        const Color(0xFFF3F4F6),
        const Color(0xFF5EEAD4),
      )
    : (
        colorScheme.surfaceContainerLowest,
        colorScheme.onSurface,
        colorScheme.primary,
      );

/// The occluding mask of one row. Its top edge lies under the ridge stroke,
/// so it needs no anti-aliasing.
Paint _pulsarMaskPaint(Color bgColor) => Paint()
  ..color = bgColor
  ..style = PaintingStyle.fill
  ..isAntiAlias = false;

/// The ridge stroke. In a thumbnail it is a hairline (width 0, one device
/// pixel), the cheapest stroke on the web renderer; the alpha scaled by
/// width * [devicePixelRatio] keeps the ink of the old 0.9 logical px stroke.
Paint _pulsarLinePaint(
  Color fgColor, {
  required bool compact,
  double devicePixelRatio = 1,
}) => Paint()
  ..color = fgColor.withValues(
    alpha: compact ? (0.9 * 0.9 * devicePixelRatio).clamp(0.0, 1.0) : 0.88,
  )
  ..style = PaintingStyle.stroke
  ..strokeWidth = compact ? 0 : 1.2
  ..strokeJoin = StrokeJoin.round;

/// Paints every ridge; the hover highlight is [_PulsarHoverPainter].
class _PulsarPainter({
  required final List<_PulseTrace> traces,
  required final double amplitude,
  required final double overlap,
  required final bool classicBlack,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail ridges are hairlines
  /// whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final (bgColor, fgColor, _) = _pulsarColors(
      colorScheme,
      classicBlack: classicBlack,
    );

    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);
    if (traces.isEmpty) return;

    final geometry = _pulsarGeometry(
      traces,
      size,
      amplitude,
      overlap,
      compact: compact,
    );
    final maskPaint = _pulsarMaskPaint(bgColor);
    final linePaint = _pulsarLinePaint(
      fgColor,
      compact: compact,
      devicePixelRatio: devicePixelRatio,
    );
    for (var r = 0; r < traces.length; r++) {
      canvas
        ..drawPath(geometry.masks[r], maskPaint)
        ..drawPath(geometry.lines[r], linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PulsarPainter oldDelegate) =>
      traces != oldDelegate.traces ||
      amplitude != oldDelegate.amplitude ||
      overlap != oldDelegate.overlap ||
      classicBlack != oldDelegate.classicBlack ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Paints the hovered ridge in the highlight color, the rows in front of it
/// again (they occlude it), and the title.
class _PulsarHoverPainter({
  required final List<_PulseTrace> traces,
  required final double amplitude,
  required final double overlap,
  required final bool classicBlack,
  required final ValueNotifier<int?> hoveredRow,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredRow);

  @override
  void paint(Canvas canvas, Size size) {
    final (bgColor, fgColor, hiColor) = _pulsarColors(
      colorScheme,
      classicBlack: classicBlack,
    );
    final n = traces.length;
    final hovered = hoveredRow.value;
    if (hovered != null && hovered >= 0 && hovered < n) {
      final geometry = _pulsarGeometry(
        traces,
        size,
        amplitude,
        overlap,
        compact: false,
      );
      final maskPaint = _pulsarMaskPaint(bgColor);
      final linePaint = _pulsarLinePaint(fgColor, compact: false);
      final hiLinePaint = Paint()
        ..color = hiColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(geometry.lines[hovered], hiLinePaint);
      final last = math.min(n - 1, hovered + geometry.reach);
      for (var r = hovered + 1; r <= last; r++) {
        canvas
          ..drawPath(geometry.masks[r], maskPaint)
          ..drawPath(geometry.lines[r], linePaint);
      }
    }

    final titleTp = TextPainter(
      text: TextSpan(
        text: 'CP 1919  ·  PSR B1919+21',
        style: TextStyle(
          color: fgColor.withValues(alpha: 0.45),
          fontSize: 10.5,
          fontFamily: 'monospace',
          letterSpacing: 2.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titleTp.paint(canvas, Offset((size.width - titleTp.width) * 0.5, 12));
  }

  @override
  bool shouldRepaint(covariant _PulsarHoverPainter oldDelegate) =>
      traces != oldDelegate.traces ||
      amplitude != oldDelegate.amplitude ||
      overlap != oldDelegate.overlap ||
      classicBlack != oldDelegate.classicBlack ||
      hoveredRow != oldDelegate.hoveredRow ||
      colorScheme != oldDelegate.colorScheme;
}
