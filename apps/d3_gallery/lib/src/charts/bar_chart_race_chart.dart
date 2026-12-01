// Original code, not ported from D3: Bar chart race (@d3/bar-chart-race).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _RaceSeries(
  final String name,
  final int colorIndex,
  final List<double> yearlyValues,
);

const int _startYear = 2016;
const int _yearCount = 11; // 2016..2026

/// Synthetic open-source ecosystem adoption index (2016–2026) for the Bar chart
/// race animation.
const List<_RaceSeries> _raceSeries = [
  _RaceSeries('Python', 0, [42, 48, 56, 65, 76, 88, 102, 118, 134, 148, 162]),
  _RaceSeries('TypeScript', 1, [
    14,
    21,
    31,
    44,
    59,
    76,
    94,
    110,
    125,
    138,
    150,
  ]),
  _RaceSeries('Rust', 2, [7, 11, 17, 25, 36, 49, 64, 80, 96, 114, 132]),
  _RaceSeries('Dart / Flutter', 3, [
    6,
    10,
    18,
    29,
    43,
    58,
    74,
    89,
    104,
    119,
    135,
  ]),
  _RaceSeries('Go', 4, [24, 30, 38, 46, 54, 63, 71, 80, 88, 95, 103]),
  _RaceSeries('JavaScript', 5, [78, 82, 86, 89, 92, 95, 97, 99, 101, 103, 105]),
  _RaceSeries('Kotlin', 6, [12, 19, 28, 37, 45, 53, 60, 67, 73, 79, 85]),
  _RaceSeries('Swift', 7, [22, 27, 32, 37, 42, 47, 52, 57, 61, 66, 70]),
];

final class const _RankedBar(
  final String name,
  final int colorIndex,
  final double value,
  final double rank,
);

List<_RankedBar> _snapshotAt(double yearProgress) {
  final clamped = yearProgress.clamp(0.0, (_yearCount - 1).toDouble());
  final idx0 = clamped.floor().clamp(0, _yearCount - 2);
  final idx1 = idx0 + 1;
  final frac = easeCubicInOut(clamped - idx0);

  // Compute integer ranks at idx0 and idx1 so bars slide smoothly between rows.
  List<int> ranksAt(int yi) {
    final indices = List<int>.generate(_raceSeries.length, (i) => i)
      ..sort(
        (a, b) => _raceSeries[b].yearlyValues[yi].compareTo(
          _raceSeries[a].yearlyValues[yi],
        ),
      );
    final ranks = List<int>.filled(_raceSeries.length, 0);
    for (var r = 0; r < indices.length; r++) {
      ranks[indices[r]] = r;
    }
    return ranks;
  }

  final r0 = ranksAt(idx0);
  final r1 = ranksAt(idx1);

  return [
    for (var i = 0; i < _raceSeries.length; i++)
      _RankedBar(
        _raceSeries[i].name,
        _raceSeries[i].colorIndex,
        interpolateNumber(
          _raceSeries[i].yearlyValues[idx0],
          _raceSeries[i].yearlyValues[idx1],
        )(frac),
        interpolateNumber(r0[i].toDouble(), r1[i].toDouble())(frac),
      ),
  ];
}

/// Live miniature thumbnail for the Bar chart race gallery card.
class const BarChartRaceThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BarChartRaceThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RaceBarPainter(
        progress: 7.4,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Bar chart race animation (`@d3/bar-chart-race`).
class const BarChartRacePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BarChartRacePage].
  this;

  @override
  State<BarChartRacePage> createState() => _BarChartRacePageState();
}

class _BarChartRacePageState()
    extends State<BarChartRacePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..addListener(_onTick);

  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  bool _playing = false;

  void _onTick() {
    _progress.value = _controller.value * (_yearCount - 1);
    if (_controller.isCompleted && _playing) {
      setState(() => _playing = false);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      if (_controller.value >= 0.999) {
        _controller.value = 0;
      }
      _controller.forward();
      setState(() => _playing = true);
    }
  }

  void _restart() {
    _controller
      ..value = 0
      ..forward();
    setState(() => _playing = true);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: _restart,
            icon: const Icon(Icons.replay, size: 16),
            label: const Text('Restart'),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, value, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Year',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(
                  width: 180,
                  child: Slider(
                    value: value,
                    max: (_yearCount - 1).toDouble(),
                    onChanged: (v) {
                      _controller.stop();
                      if (_playing) setState(() => _playing = false);
                      _controller.value = v / (_yearCount - 1);
                      _progress.value = v;
                    },
                  ),
                ),
                Text(
                  '${(_startYear + value).floor()}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<double>(
        valueListenable: _progress,
        builder: (context, value, _) {
          final bars = _snapshotAt(value)
            ..sort((a, b) => a.rank.compareTo(b.rank));
          final leader = bars.first;
          return Text(
            'Year ${(_startYear + value).floor()} · '
            'Leader: ${leader.name} (${leader.value.toStringAsFixed(0)})',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: ValueListenableBuilder<double>(
        valueListenable: _progress,
        builder: (context, value, _) => CustomPaint(
          painter: _RaceBarPainter(
            progress: value,
            colorScheme: scheme,
            compact: false,
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_interpolate_port (interpolateNumber), '
          'flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _RaceBarPainter({
  required final double progress,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final bars = _snapshotAt(progress);
    var maxVal = 1.0;
    for (final b in bars) {
      if (b.value > maxVal) maxVal = b.value;
    }

    final padLeft = compact ? 8.0 : 120.0;
    final padRight = compact ? 10.0 : 62.0;
    final padTop = compact ? 8.0 : 24.0;
    final padBottom = compact ? 8.0 : 24.0;

    final plotW = math.max<double>(20, size.width - padLeft - padRight);
    final plotH = math.max<double>(20, size.height - padTop - padBottom);

    final x = scaleLinear(domain: [0, maxVal * 1.06], range: [0, plotW]);
    final slotH = plotH / _raceSeries.length;
    final barH = slotH * (compact ? 0.72 : 0.7);

    // Subtle vertical gridlines in full mode.
    if (!compact) {
      final gridPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.45)
        ..strokeWidth = 1;
      for (final tick in x.ticks(5)) {
        final gx = padLeft + x(tick);
        canvas.drawLine(
          Offset(gx, padTop),
          Offset(gx, padTop + plotH),
          gridPaint,
        );
      }
    }

    final barPaint = Paint()..style = PaintingStyle.fill;
    for (final b in bars) {
      final by = padTop + b.rank * slotH + (slotH - barH) * 0.5;
      final bw = math.max<double>(2, x(b.value));
      barPaint.color = _palette[b.colorIndex % _palette.length].withValues(
        alpha: 0.88,
      );
      final barRect = Rect.fromLTWH(padLeft, by, bw, barH);
      // The thumbnail uses a uniform 2 px radius: a simple rounded rect is a
      // cheap analytic shape, while one with only the right corners rounded
      // is drawn as a path.
      canvas.drawRRect(
        compact
            ? RRect.fromRectAndRadius(barRect, const Radius.circular(2))
            : RRect.fromRectAndCorners(
                barRect,
                topRight: const Radius.circular(5),
                bottomRight: const Radius.circular(5),
              ),
        barPaint,
      );

      if (!compact) {
        final labelTp = TextPainter(
          text: TextSpan(
            text: b.name,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(maxWidth: padLeft - 14);
        labelTp.paint(
          canvas,
          Offset(
            padLeft - labelTp.width - 10,
            by + (barH - labelTp.height) / 2,
          ),
        );

        final valTp = TextPainter(
          text: TextSpan(
            text: _valFmt(b.value),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11.5,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        valTp.paint(
          canvas,
          Offset(padLeft + bw + 8, by + (barH - valTp.height) / 2),
        );
      }
    }

    // Large watermark year in bottom-right corner.
    if (!compact) {
      final yearTp = TextPainter(
        text: TextSpan(
          text: '${(_startYear + progress).floor()}',
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.14),
            fontSize: 56,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      yearTp.paint(
        canvas,
        Offset(
          size.width - yearTp.width - 24,
          size.height - yearTp.height - 16,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RaceBarPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      colorScheme != oldDelegate.colorScheme;
}
