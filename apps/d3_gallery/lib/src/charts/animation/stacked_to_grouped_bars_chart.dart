// Original code, not ported from D3: Stacked-to-Grouped Bars (@d3/stacked-to-grouped-bars).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const int _seriesCount = 5;
const int _bucketCount = 28;

enum _BarLayout(final String label) {
  stacked('Stacked'),
  grouped('Grouped'),
}

final class const _BarDataset(
  final List<List<double>> rawMatrix,
  final List<StackSeries<List<double>, int>> stacked,
  final double yMax,
  final double y1Max,
);

/// Generates Lee Byron's classic bumped-wave series matrix for
/// Stacked-to-Grouped Bars.
_BarDataset _generateBumpsDataset(int seed) {
  final rng = randomLcg(seed);
  final rawSeries = List<List<double>>.generate(_seriesCount, (_) {
    final values = List<double>.filled(_bucketCount, 0);
    for (var bump = 0; bump < 5; bump++) {
      final x = 1 / (0.1 + rng());
      final y = 2 * rng() - 0.5;
      final z = 10 / (0.1 + rng());
      for (var i = 0; i < _bucketCount; i++) {
        final w = (i / _bucketCount - y) * z;
        values[i] += x * math.exp(-w * w);
      }
    }
    for (var i = 0; i < _bucketCount; i++) {
      values[i] = math.max<double>(0.08, values[i]);
    }
    return values;
  });

  // Transpose to per-bucket rows for d3-shape stack().
  final rows = List<List<double>>.generate(
    _bucketCount,
    (x) => List<double>.generate(_seriesCount, (s) => rawSeries[s][x]),
  );

  final stackGen = stack<List<double>, int>(
    keys: List<int>.generate(_seriesCount, (i) => i),
  );
  final stacked = stackGen(rows);

  var yMax = 0.0;
  var y1Max = 0.0;
  for (var s = 0; s < _seriesCount; s++) {
    for (var x = 0; x < _bucketCount; x++) {
      final v = rawSeries[s][x];
      if (v > yMax) yMax = v;
      final top = stacked[s][x].y1;
      if (top > y1Max) y1Max = top;
    }
  }

  return _BarDataset(rawSeries, stacked, yMax, y1Max);
}

final _BarDataset _initialDataset = _generateBumpsDataset(42);

/// Static miniature thumbnail for the Stacked-to-Grouped Bars gallery card.
class const StackedToGroupedBarsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StackedToGroupedBarsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _StackedGroupedPainter(
        dataset: _initialDataset,
        progress: 0,
        toGrouped: true,
        hoveredBucket: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Stacked-to-Grouped Bars animation
/// (`@d3/stacked-to-grouped-bars`).
class const StackedToGroupedBarsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StackedToGroupedBarsPage].
  this;

  @override
  State<StackedToGroupedBarsPage> createState() =>
      _StackedToGroupedBarsPageState();
}

class _StackedToGroupedBarsPageState()
    extends State<StackedToGroupedBarsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final ValueNotifier<int?> _hoveredBucket = ValueNotifier<int?>(null);

  _BarDataset _dataset = _initialDataset;
  int _seed = 42;
  _BarLayout _layout = _BarLayout.stacked;
  bool _toGrouped = true;
  bool _autoCycle = true;
  bool _dwelling = false;

  static final List<Color> _palette = [
    for (var i = 0; i < _seriesCount; i++)
      interpolateBlues.toUiColorInterpolator()(0.28 + i * 0.16),
  ];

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
    _startDwell();
  }

  void _startDwell() {
    _dwelling = true;
    _controller
      ..duration = const Duration(milliseconds: 1100)
      ..forward(from: 0);
  }

  void _triggerTransition(_BarLayout target) {
    if (target == _layout && !_dwelling) return;
    _dwelling = false;
    _layout = target;
    _toGrouped = target == _BarLayout.grouped;
    _controller
      ..duration = const Duration(milliseconds: 1450)
      ..forward(from: 0);
  }

  void _onTick() {
    if (_dwelling) return;
    _progress.value = _controller.value;
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (!_dwelling) {
      _progress.value = 1;
      if (_autoCycle) {
        _startDwell();
      }
    } else if (_autoCycle) {
      final next = _layout == _BarLayout.stacked
          ? _BarLayout.grouped
          : _BarLayout.stacked;
      setState(() => _triggerTransition(next));
    }
  }

  void _onLayoutSelected(Set<_BarLayout> selection) {
    final target = selection.first;
    if (target == _layout) return;
    setState(() {
      _autoCycle = false;
      _triggerTransition(target);
    });
  }

  void _regenerate() {
    setState(() {
      _seed += 17;
      _dataset = _generateBumpsDataset(_seed);
      _progress.value = 1;
      if (_autoCycle) {
        _startDwell();
      }
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _progress.dispose();
    _hoveredBucket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_BarLayout>(
            segments: [
              for (final mode in _BarLayout.values)
                ButtonSegment<_BarLayout>(value: mode, label: Text(mode.label)),
            ],
            selected: {_layout},
            onSelectionChanged: _onLayoutSelected,
          ),
          FilterChip(
            label: const Text('Auto-cycle'),
            selected: _autoCycle,
            onSelected: (enabled) {
              setState(() {
                _autoCycle = enabled;
                if (enabled) {
                  _startDwell();
                } else if (_dwelling) {
                  _controller.stop();
                  _dwelling = false;
                }
              });
            },
          ),
          OutlinedButton.icon(
            onPressed: _regenerate,
            icon: const Icon(Icons.shuffle, size: 16),
            label: const Text('New Data'),
          ),
          for (var i = 0; i < _seriesCount; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _palette[i],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'S${i + 1}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredBucket,
        builder: (context, bucket, _) {
          if (bucket == null) {
            return Text(
              'Layout: ${_layout.label} · $_seriesCount series × '
              '$_bucketCount columns · Hover any column to inspect values.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          var total = 0.0;
          final parts = <String>[];
          for (var s = 0; s < _seriesCount; s++) {
            final v = _dataset.rawMatrix[s][bucket];
            total += v;
            parts.add('S${s + 1}:${v.toStringAsFixed(1)}');
          }
          return Text(
            'Col #${bucket + 1} · Total ${total.toStringAsFixed(1)} · '
            '${parts.join('  ')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.primary,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 44.0;
          const marginRight = 18.0;
          const marginTop = 20.0;
          const marginBottom = 34.0;
          final xScale = scaleBand<int>(
            domain: List<int>.generate(_bucketCount, (i) => i),
            range: [marginLeft, size.width - marginRight],
          )..paddingInner = 0.08;

          void hitTest(Offset local) {
            if (local.dx < marginLeft ||
                local.dx > size.width - marginRight ||
                local.dy < marginTop ||
                local.dy > size.height - marginBottom) {
              _hoveredBucket.value = null;
              return;
            }
            final idx = ((local.dx - marginLeft) / xScale.step).floor().clamp(
              0,
              _bucketCount - 1,
            );
            _hoveredBucket.value = idx;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredBucket.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: ListenableBuilder(
                listenable: Listenable.merge([_progress, _hoveredBucket]),
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _StackedGroupedPainter(
                    dataset: _dataset,
                    progress: _progress.value,
                    toGrouped: _toGrouped,
                    hoveredBucket: _hoveredBucket.value,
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
          'Built with flutter_d3_shape_port (stack), flutter_d3_ease_port '
          '(easeCubicInOut), flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_scale_chromatic_port (interpolateBlues), and '
          'flutter_d3_random_port (randomLcg). Transitions run in two '
          'staggered phases: X-then-Y to Grouped, Y-then-X back to Stacked.',
    );
  }
}

class _StackedGroupedPainter({
  required final _BarDataset dataset,
  required final double progress,
  required final bool toGrouped,
  required final int? hoveredBucket,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static final List<Color> _palette = [
    for (var i = 0; i < _seriesCount; i++)
      interpolateBlues.toUiColorInterpolator()(0.28 + i * 0.16),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 8.0 : 44.0;
    final marginRight = compact ? 8.0 : 18.0;
    final marginTop = compact ? 8.0 : 20.0;
    final marginBottom = compact ? 8.0 : 34.0;

    final plotRight = math.max(marginLeft + 10, size.width - marginRight);
    final plotBottom = math.max(marginTop + 10, size.height - marginBottom);

    final xScale = scaleBand<int>(
      domain: List<int>.generate(_bucketCount, (i) => i),
      range: [marginLeft, plotRight],
    )..paddingInner = 0.08;

    final bandW = xScale.bandwidth;
    final subW = bandW / _seriesCount;

    // Two-stage choreography:
    // Stacked -> Grouped: phase 1 (0..0.5) shifts X & width; phase 2 (0.5..1)
    // drops Y & rescales Y domain.
    // Grouped -> Stacked: phase 1 (0..0.5) lifts Y & rescales Y domain; phase 2
    // (0.5..1) expands X & width.
    final p = progress.clamp(0.0, 1.0);
    final yPhaseRaw = toGrouped
        ? ((p - 0.45) / 0.55).clamp(0.0, 1.0)
        : (p / 0.55).clamp(0.0, 1.0);
    final yEased = easeCubicInOut(yPhaseRaw);
    final yGroupedAmount = toGrouped ? yEased : 1.0 - yEased;

    final curDomainMax =
        dataset.y1Max + (dataset.yMax - dataset.y1Max) * yGroupedAmount;
    final yScale = scaleLinear(
      domain: [0, math.max(0.1, curDomainMax)],
      range: [plotBottom, marginTop],
    );

    if (!compact) {
      final gridPaint = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.4)
        ..strokeWidth = 1;
      final labelStyle = TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontSize: 10.5,
        fontFamily: 'monospace',
      );
      for (final ty in yScale.ticks(5)) {
        final gy = yScale(ty);
        canvas.drawLine(
          Offset(marginLeft, gy),
          Offset(plotRight, gy),
          gridPaint,
        );
        final tp = TextPainter(
          text: TextSpan(text: ty.toStringAsFixed(0), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(marginLeft - tp.width - 8, gy - tp.height * 0.5),
        );
      }

      // Baseline axis.
      canvas.drawLine(
        Offset(marginLeft, plotBottom),
        Offset(plotRight, plotBottom),
        Paint()
          ..color = colorScheme.outline
          ..strokeWidth = 1.2,
      );
    }

    final barPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < _bucketCount; i++) {
      final bx = xScale(i) ?? marginLeft;
      final stagger = i / (_bucketCount - 1) * 0.22;

      // Compute staggered per-column X progress and Y progress.
      double xGroupedAmount;
      double colYGroupedAmount;
      if (toGrouped) {
        final xp = ((p - stagger) / 0.36).clamp(0.0, 1.0);
        final yp = ((p - 0.42 - stagger * 0.6) / 0.44).clamp(0.0, 1.0);
        xGroupedAmount = easeCubicInOut(xp);
        colYGroupedAmount = easeCubicInOut(yp);
      } else {
        final yp = ((p - stagger * 0.6) / 0.44).clamp(0.0, 1.0);
        final xp = ((p - 0.44 - stagger) / 0.36).clamp(0.0, 1.0);
        colYGroupedAmount = 1.0 - easeCubicInOut(yp);
        xGroupedAmount = 1.0 - easeCubicInOut(xp);
      }

      final isHovered = !compact && hoveredBucket == i;
      final dimmed = !compact && hoveredBucket != null && !isHovered;

      if (isHovered) {
        canvas.drawRect(
          Rect.fromLTRB(bx - 1, marginTop, bx + bandW + 1, plotBottom),
          Paint()..color = colorScheme.primary.withValues(alpha: 0.08),
        );
      }

      for (var s = 0; s < _seriesCount; s++) {
        final sp = dataset.stacked[s][i];
        final stackedTop = yScale(sp.y1);
        final stackedBottom = yScale(sp.y0);
        final groupedTop = yScale(dataset.rawMatrix[s][i]);
        final groupedBottom = yScale(0);

        final top = stackedTop + (groupedTop - stackedTop) * colYGroupedAmount;
        final bottom =
            stackedBottom + (groupedBottom - stackedBottom) * colYGroupedAmount;
        final left = bx + s * subW * xGroupedAmount;
        final width = bandW + (subW - bandW) * xGroupedAmount;
        final height = math.max<double>(0.5, bottom - top);

        barPaint.color = _palette[s].withValues(alpha: dimmed ? 0.35 : 0.94);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(left, top, math.max(1, width - 0.5), height),
            topLeft: Radius.circular(compact ? 1 : 2),
            topRight: Radius.circular(compact ? 1 : 2),
          ),
          barPaint,
        );
      }

      if (!compact && i % 4 == 0) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(bx + (bandW - tp.width) * 0.5, plotBottom + 8));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StackedGroupedPainter oldDelegate) =>
      dataset != oldDelegate.dataset ||
      progress != oldDelegate.progress ||
      toGrouped != oldDelegate.toGrouped ||
      hoveredBucket != oldDelegate.hoveredBucket ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
