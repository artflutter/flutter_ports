// Original code, not ported from D3: Connected Scatterplot (@d3/connected-scatterplot/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

enum _LabelSide() {
  top,
  right,
  bottom,
  left,
}

final class const _DrivingDatum(
  final int year,
  final double miles,
  final double gas,
  final _LabelSide side, {
  final bool showLabel = false,
});

/// Hannah Fairfield's "Driving Shifts Into Reverse" (1956–2010): US annual
/// miles driven per capita vs. inflation-adjusted gasoline price (USD/gallon).
const List<_DrivingDatum> _drivingData = [
  _DrivingDatum(1956, 3675, 2.38, _LabelSide.right, showLabel: true),
  _DrivingDatum(1957, 3706, 2.40, _LabelSide.right),
  _DrivingDatum(1958, 3766, 2.26, _LabelSide.right),
  _DrivingDatum(1959, 3905, 2.31, _LabelSide.top),
  _DrivingDatum(1960, 3935, 2.27, _LabelSide.bottom, showLabel: true),
  _DrivingDatum(1961, 3977, 2.25, _LabelSide.bottom),
  _DrivingDatum(1962, 4085, 2.22, _LabelSide.bottom),
  _DrivingDatum(1963, 4218, 2.12, _LabelSide.bottom),
  _DrivingDatum(1964, 4369, 2.11, _LabelSide.bottom),
  _DrivingDatum(1965, 4538, 2.14, _LabelSide.top, showLabel: true),
  _DrivingDatum(1966, 4676, 2.14, _LabelSide.top),
  _DrivingDatum(1967, 4827, 2.14, _LabelSide.top),
  _DrivingDatum(1968, 5038, 2.13, _LabelSide.top),
  _DrivingDatum(1969, 5207, 2.07, _LabelSide.bottom),
  _DrivingDatum(1970, 5376, 2.01, _LabelSide.bottom, showLabel: true),
  _DrivingDatum(1971, 5617, 1.93, _LabelSide.bottom),
  _DrivingDatum(1972, 5973, 1.87, _LabelSide.bottom),
  _DrivingDatum(1973, 6154, 1.90, _LabelSide.right, showLabel: true),
  _DrivingDatum(1974, 5943, 2.34, _LabelSide.left, showLabel: true),
  _DrivingDatum(1975, 6111, 2.31, _LabelSide.bottom),
  _DrivingDatum(1976, 6389, 2.32, _LabelSide.top),
  _DrivingDatum(1977, 6630, 2.36, _LabelSide.top),
  _DrivingDatum(1978, 6883, 2.23, _LabelSide.bottom),
  _DrivingDatum(1979, 6744, 2.68, _LabelSide.left, showLabel: true),
  _DrivingDatum(1980, 6672, 3.30, _LabelSide.top, showLabel: true),
  _DrivingDatum(1981, 6732, 3.30, _LabelSide.right, showLabel: true),
  _DrivingDatum(1982, 6835, 2.92, _LabelSide.right),
  _DrivingDatum(1983, 6943, 2.66, _LabelSide.right),
  _DrivingDatum(1984, 7130, 2.48, _LabelSide.right),
  _DrivingDatum(1985, 7323, 2.36, _LabelSide.right, showLabel: true),
  _DrivingDatum(1986, 7558, 1.76, _LabelSide.left, showLabel: true),
  _DrivingDatum(1987, 7770, 1.76, _LabelSide.top),
  _DrivingDatum(1988, 8089, 1.68, _LabelSide.bottom),
  _DrivingDatum(1989, 8397, 1.75, _LabelSide.top),
  _DrivingDatum(1990, 8529, 1.88, _LabelSide.top, showLabel: true),
  _DrivingDatum(1991, 8535, 1.78, _LabelSide.right),
  _DrivingDatum(1992, 8662, 1.69, _LabelSide.right),
  _DrivingDatum(1993, 8855, 1.60, _LabelSide.right),
  _DrivingDatum(1994, 8909, 1.59, _LabelSide.bottom),
  _DrivingDatum(1995, 9150, 1.60, _LabelSide.bottom, showLabel: true),
  _DrivingDatum(1996, 9192, 1.67, _LabelSide.top),
  _DrivingDatum(1997, 9416, 1.65, _LabelSide.top),
  _DrivingDatum(1998, 9590, 1.39, _LabelSide.bottom, showLabel: true),
  _DrivingDatum(1999, 9687, 1.50, _LabelSide.right),
  _DrivingDatum(2000, 9717, 1.89, _LabelSide.left, showLabel: true),
  _DrivingDatum(2001, 9699, 1.77, _LabelSide.right),
  _DrivingDatum(2002, 9814, 1.64, _LabelSide.right),
  _DrivingDatum(2003, 9868, 1.86, _LabelSide.right),
  _DrivingDatum(2004, 9994, 2.14, _LabelSide.right),
  _DrivingDatum(2005, 10067, 2.53, _LabelSide.right, showLabel: true),
  _DrivingDatum(2006, 10037, 2.79, _LabelSide.right),
  _DrivingDatum(2007, 10025, 2.95, _LabelSide.right),
  _DrivingDatum(2008, 9880, 3.31, _LabelSide.top, showLabel: true),
  _DrivingDatum(2009, 9657, 2.38, _LabelSide.left, showLabel: true),
  _DrivingDatum(2010, 9596, 2.61, _LabelSide.left, showLabel: true),
];

/// Static miniature thumbnail for the Connected Scatterplot gallery card.
class const ConnectedScatterplotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ConnectedScatterplotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ConnectedScatterplotPainter(
        progress: 1,
        hoveredIndex: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Connected Scatterplot visualization
/// (`@d3/connected-scatterplot/2`).
class const ConnectedScatterplotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ConnectedScatterplotPage].
  this;

  @override
  State<ConnectedScatterplotPage> createState() =>
      _ConnectedScatterplotPageState();
}

class _ConnectedScatterplotPageState()
    extends State<ConnectedScatterplotPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5500),
  )..addListener(_onTick);

  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  bool _playing = true;

  static final d3fmt.NumberFormat _milesFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _gasFmt = d3fmt.format(r'$.2f');

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onTick() {
    _progress.value = easeLinear(_controller.value);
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

  void _replay() {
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
    _hoveredIndex.dispose();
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
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: _replay,
            icon: const Icon(Icons.replay, size: 16),
            label: const Text('Replay'),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, value, _) {
              final idx = (value * (_drivingData.length - 1)).round().clamp(
                0,
                _drivingData.length - 1,
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Timeline',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: Slider(
                      value: value,
                      onChanged: (v) {
                        _controller.stop();
                        if (_playing) setState(() => _playing = false);
                        _controller.value = v;
                        _progress.value = v;
                      },
                    ),
                  ),
                  Text(
                    '${_drivingData[idx].year}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_progress, _hoveredIndex]),
        builder: (context, _) {
          final hovered = _hoveredIndex.value;
          if (hovered == null) {
            final idx = (_progress.value * (_drivingData.length - 1))
                .round()
                .clamp(0, _drivingData.length - 1);
            final cur = _drivingData[idx];
            return Text(
              '1956–${cur.year} · ${_milesFmt(cur.miles)} mi/person · '
              '${_gasFmt(cur.gas)}/gal · Hover any point to inspect.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final d = _drivingData[hovered];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Year ${d.year}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                '${_milesFmt(d.miles)} miles / capita',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_gasFmt(d.gas)} / gallon (adjusted)',
                style: theme.textTheme.labelMedium?.copyWith(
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
          const marginLeft = 58.0;
          const marginRight = 32.0;
          const marginTop = 28.0;
          const marginBottom = 46.0;
          final xScale = scaleLinear(
            domain: [3200, 10600],
            range: [marginLeft, size.width - marginRight],
          );
          final yScale = scaleLinear(
            domain: [1.2, 3.55],
            range: [size.height - marginBottom, marginTop],
          );

          void hitTest(Offset local) {
            final revealedCount =
                ((_progress.value * (_drivingData.length - 1)).floor() + 1)
                    .clamp(1, _drivingData.length);
            int? best;
            var bestD2 = 24.0 * 24.0;
            for (var i = 0; i < revealedCount; i++) {
              final d = _drivingData[i];
              final dx = xScale(d.miles) - local.dx;
              final dy = yScale(d.gas) - local.dy;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestD2) {
                bestD2 = d2;
                best = i;
              }
            }
            _hoveredIndex.value = best;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: ListenableBuilder(
                listenable: Listenable.merge([_progress, _hoveredIndex]),
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _ConnectedScatterplotPainter(
                    progress: _progress.value,
                    hoveredIndex: _hoveredIndex.value,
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
          'Built with flutter_d3_shape_port (line, curveCatmullRom, toUiPath), '
          'flutter_d3_scale_port (scaleLinear), flutter_d3_ease_port, '
          'flutter_d3_format_port, and Flutter PathMetrics (computeMetrics / '
          'extractPath) for smooth stroke-reveal animation.',
    );
  }
}

class _ConnectedScatterplotPainter({
  required final double progress,
  required final int? hoveredIndex,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static final d3fmt.NumberFormat _milesFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _gasFmt = d3fmt.format(r'$.2f');

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = compact ? 10.0 : 58.0;
    final marginRight = compact ? 10.0 : 32.0;
    final marginTop = compact ? 10.0 : 28.0;
    final marginBottom = compact ? 10.0 : 46.0;

    final xScale = scaleLinear(
      domain: [3200, 10600],
      range: [marginLeft, math.max(marginLeft + 10, size.width - marginRight)],
    );
    final yScale = scaleLinear(
      domain: [1.2, 3.55],
      range: [math.max(marginTop + 10, size.height - marginBottom), marginTop],
    );

    if (!compact) {
      _paintAxes(
        canvas,
        size,
        xScale,
        yScale,
        marginLeft,
        marginRight,
        marginTop,
        marginBottom,
      );
    }

    // Build smooth Catmull-Rom path via flutter_d3_shape_port.
    final lineGen = line<_DrivingDatum>()
      ..x = ((d, _, _) => xScale(d.miles))
      ..y = ((d, _, _) => yScale(d.gas))
      ..curve = curveCatmullRom.call;
    final fullPath = lineGen.toUiPath(_drivingData);

    // Compute cumulative arc length and extract progressive reveal segment.
    final metrics = fullPath.computeMetrics().toList();
    var totalLen = 0.0;
    for (final m in metrics) {
      totalLen += m.length;
    }

    final revealLen = totalLen * progress.clamp(0.0, 1.0);
    final revealedPath = Path();
    var remaining = revealLen;
    Offset? headPos;
    for (final m in metrics) {
      if (remaining <= 0) break;
      final seg = math.min(m.length, remaining);
      revealedPath.addPath(m.extractPath(0, seg), Offset.zero);
      final tangent = m.getTangentForOffset(seg);
      if (tangent != null) headPos = tangent.position;
      remaining -= seg;
    }

    // Subtle full ghost path when scrubbing/animating in full mode.
    if (!compact && progress < 0.999) {
      canvas.drawPath(
        fullPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colorScheme.outlineVariant.withValues(alpha: 0.35),
      );
    }

    // Active stroke-revealed spline.
    canvas.drawPath(
      revealedPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.8 : 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = colorScheme.primary,
    );

    // Reveal dots and oriented year labels progressively along the path.
    final dotFill = Paint()
      ..style = PaintingStyle.fill
      ..color = colorScheme.surface;
    final dotStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.2 : 1.8
      ..color = colorScheme.onSurface;
    final hoverFill = Paint()
      ..style = PaintingStyle.fill
      ..color = colorScheme.primary;

    final maxIdx = (progress * (_drivingData.length - 1)).floor().clamp(
      0,
      _drivingData.length - 1,
    );

    for (var i = 0; i <= maxIdx; i++) {
      final d = _drivingData[i];
      final pt = Offset(xScale(d.miles), yScale(d.gas));
      final isHovered = !compact && hoveredIndex == i;

      if (compact) {
        if (d.showLabel) {
          canvas
            ..drawCircle(pt, 2.2, dotFill)
            ..drawCircle(pt, 2.2, dotStroke);
        }
        continue;
      }

      final r = isHovered ? 6.0 : 3.4;
      canvas
        ..drawCircle(pt, r, isHovered ? hoverFill : dotFill)
        ..drawCircle(pt, r, dotStroke);

      if (d.showLabel || isHovered) {
        _paintYearLabel(canvas, pt, '${d.year}', d.side, isHovered);
      }
    }

    // Leading pen indicator while animating.
    if (!compact && headPos != null && progress > 0 && progress < 0.995) {
      canvas.drawCircle(
        headPos,
        5.5,
        Paint()
          ..style = PaintingStyle.fill
          ..color = colorScheme.tertiary,
      );
    }
  }

  void _paintAxes(
    Canvas canvas,
    Size size,
    ScaleLinear<double> xScale,
    ScaleLinear<double> yScale,
    double marginLeft,
    double marginRight,
    double marginTop,
    double marginBottom,
  ) {
    final gridPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    final axisLabelStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 11,
      fontFamily: 'monospace',
    );

    for (final tx in xScale.ticks(6)) {
      final gx = xScale(tx);
      canvas.drawLine(
        Offset(gx, marginTop),
        Offset(gx, size.height - marginBottom),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: _milesFmt(tx), style: axisLabelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(gx - tp.width * 0.5, size.height - marginBottom + 8),
      );
    }

    for (final ty in yScale.ticks(5)) {
      final gy = yScale(ty);
      canvas.drawLine(
        Offset(marginLeft, gy),
        Offset(size.width - marginRight, gy),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: _gasFmt(ty), style: axisLabelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(marginLeft - tp.width - 8, gy - tp.height * 0.5));
    }

    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
    );
    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Miles driven per person per year →',
        style: titleStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(size.width - marginRight - xTitle.width, size.height - 18),
    );

    TextPainter(
        text: TextSpan(
          text: '↑ Price of gas (USD / gal, adjusted)',
          style: titleStyle,
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(marginLeft, 8));
  }

  void _paintYearLabel(
    Canvas canvas,
    Offset pt,
    String text,
    _LabelSide side,
    bool highlight,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: highlight ? colorScheme.primary : colorScheme.onSurface,
          fontSize: highlight ? 12 : 10.5,
          fontFamily: 'monospace',
          fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = switch (side) {
      _LabelSide.top => Offset(pt.dx - tp.width * 0.5, pt.dy - tp.height - 7),
      _LabelSide.bottom => Offset(pt.dx - tp.width * 0.5, pt.dy + 7),
      _LabelSide.left => Offset(pt.dx - tp.width - 8, pt.dy - tp.height * 0.5),
      _LabelSide.right => Offset(pt.dx + 8, pt.dy - tp.height * 0.5),
    };

    // Subtle halo so labels stay crisp over curves.
    final halo = Rect.fromLTWH(
      offset.dx - 2,
      offset.dy - 1,
      tp.width + 4,
      tp.height + 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(halo, const Radius.circular(3)),
      Paint()..color = colorScheme.surface.withValues(alpha: 0.78),
    );
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ConnectedScatterplotPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
