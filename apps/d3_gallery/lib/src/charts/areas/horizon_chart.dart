// Original code, not ported from D3: Horizon chart example (@d3/horizon-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _HorizonSeries(final String label, final List<double> values);

const List<String> _horizonLabels = [
  'Sensor 01 · Bay Bridge',
  'Sensor 02 · US-101 N',
  'Sensor 03 · I-280 S',
  'Sensor 04 · I-880 N',
  'Sensor 05 · SR-85 W',
  'Sensor 06 · I-680 S',
  'Sensor 07 · SR-237 E',
  'Sensor 08 · SR-92 W',
  'Sensor 09 · SR-24 E',
  'Sensor 10 · I-580 W',
];

const int _horizonSteps = 120;

List<_HorizonSeries> _buildHorizonSeries() {
  final out = <_HorizonSeries>[];
  for (var s = 0; s < _horizonLabels.length; s++) {
    final rng = math.Random(400 + s * 17);
    final am = 0.28 + (s % 4) * 0.04;
    final pm = 0.68 + ((s * 3) % 4) * 0.045;
    final vals = <double>[];
    var jitter = 0.0;
    for (var i = 0; i < _horizonSteps; i++) {
      final t = i / (_horizonSteps - 1);
      final g1 = 78.0 * math.exp(-math.pow((t - am) / 0.085, 2));
      final g2 = 96.0 * math.exp(-math.pow((t - pm) / 0.105, 2));
      final g3 = 32.0 * math.exp(-math.pow((t - 0.5) / 0.16, 2));
      jitter = jitter * 0.65 + (rng.nextDouble() - 0.5) * 14.0;
      vals.add((8.0 + g1 + g2 + g3 + jitter).clamp(0.0, 125.0));
    }
    out.add(_HorizonSeries(_horizonLabels[s], vals));
  }
  return out;
}

final List<_HorizonSeries> _horizonData = _buildHorizonSeries();
final double _horizonMax = _horizonData
    .expand((s) => s.values)
    .reduce(math.max);

/// Adds one horizon band of one row to [path] as a plain polygon.
///
/// With straight segments, the band that a clip and a translated `area()`
/// show is the area under `clamp(value * scale - band, 0, 1)`, so the polygon
/// needs no clip and the bands of all rows can share one path per color.
/// [xs] are the x positions, [top] and [rowH] the row box.
void _addHorizonBand(
  Path path,
  List<double> xs,
  List<double> values,
  double scale,
  int band,
  double top,
  double rowH,
) {
  final bottom = top + rowH;
  if (!values.any((v) => v * scale > band)) return;
  path.moveTo(xs.first, bottom);
  var prevX = xs.first;
  var prevF = values.first * scale - band;
  for (var i = 0; i < values.length; i++) {
    final px = xs[i];
    final f = values[i] * scale - band;
    if (i > 0) {
      // Insert the crossings of the levels 0 and 1, in order along x.
      final up = f > prevF;
      for (final level in up ? const [0.0, 1.0] : const [1.0, 0.0]) {
        if ((prevF - level) * (f - level) < 0) {
          final t = (level - prevF) / (f - prevF);
          path.lineTo(prevX + (px - prevX) * t, bottom - level * rowH);
        }
      }
    }
    path.lineTo(px, bottom - f.clamp(0.0, 1.0) * rowH);
    prevX = px;
    prevF = f;
  }
  path
    ..lineTo(xs.last, bottom)
    ..close();
}

enum _HorizonScheme(final String label) {
  blues('Blues'),
  greens('Greens'),
  purples('Purples');

  List<Color> colorsForBands(int bands) {
    final table = switch (this) {
      _HorizonScheme.blues => schemeBlues,
      _HorizonScheme.greens => schemeGreens,
      _HorizonScheme.purples => schemePurples,
    };
    return table[bands + 2]!.toUiColors().sublist(2);
  }
}

/// Live miniature thumbnail for the Horizon chart gallery card.
class const HorizonChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HorizonChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HorizonThumbnailPainter(
        rowBackground: scheme.surfaceContainerLow,
      ),
    );
  }
}

class _HorizonThumbnailPainter({required final Color rowBackground})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    const bands = 4;
    const gap = 2.0;
    const rows = 6;
    final colors = _HorizonScheme.blues.colorsForBands(bands);
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);
    final rowH = (h - gap * (rows - 1)) / rows;

    final x = scaleLinear(
      domain: [0, _horizonSteps - 1],
      range: [pad, pad + w],
    );
    final xs = [for (var i = 0; i < _horizonSteps; i++) x(i)];
    final scale = bands / _horizonMax;

    // One background path and one path per band color for all rows.
    final bgPath = Path();
    final bandPaths = [for (var b = 0; b < bands; b++) Path()];
    for (var r = 0; r < rows; r++) {
      final top = pad + r * (rowH + gap);
      bgPath.addRect(Rect.fromLTWH(pad, top, w, rowH));
      for (var b = 0; b < bands; b++) {
        _addHorizonBand(
          bandPaths[b],
          xs,
          _horizonData[r].values,
          scale,
          b,
          top,
          rowH,
        );
      }
    }

    canvas.drawPath(bgPath, Paint()..color = rowBackground);
    for (var b = 0; b < bands; b++) {
      canvas.drawPath(bandPaths[b], Paint()..color = colors[b]);
    }
  }

  @override
  bool shouldRepaint(covariant _HorizonThumbnailPainter oldDelegate) =>
      rowBackground != oldDelegate.rowBackground;
}

/// Interactive multi-band Horizon chart (`@d3/horizon-chart/2`).
class const HorizonChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HorizonChartPage].
  this;

  @override
  State<HorizonChartPage> createState() => _HorizonChartPageState();
}

class _HorizonChartPageState() extends State<HorizonChartPage> {
  int _bands = 4;
  _HorizonScheme _scheme = _HorizonScheme.blues;
  final ValueNotifier<(int, int)?> _hoveredCell = ValueNotifier<(int, int)?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();

  @override
  void dispose() {
    _hoveredCell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bands ($_bands)',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _bands.toDouble(),
                  min: 1,
                  max: 7,
                  divisions: 6,
                  onChanged: (v) => setState(() => _bands = v.round()),
                ),
              ),
            ],
          ),
          Text(
            'Scheme',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final s in _HorizonScheme.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _scheme == s,
              onSelected: (_) => setState(() => _scheme = s),
            ),
        ],
      ),
      readout: ValueListenableBuilder<(int, int)?>(
        valueListenable: _hoveredCell,
        builder: (context, cell, _) {
          if (cell == null) {
            return Text(
              'Hover any row to inspect the sensor reading and which horizon '
              'band encodes its magnitude.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            );
          }
          final (rowIdx, stepIdx) = cell;
          final series = _horizonData[rowIdx];
          final value = series.values[stepIdx];
          final totalMinutes = (stepIdx * 24 * 60 / (_horizonSteps - 1))
              .round();
          final hh = (totalMinutes ~/ 60).toString().padLeft(2, '0');
          final mm = (totalMinutes % 60).toString().padLeft(2, '0');
          final bandIndex = ((value / _horizonMax) * _bands).floor().clamp(
            0,
            _bands - 1,
          );
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                series.label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '$hh:$mm  ·  ${value.toStringAsFixed(1)} veh/min  '
                '(Band ${bandIndex + 1}/$_bands)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: colorScheme.primary,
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
          void updateHover(Offset local) {
            const marginLeft = 16.0;
            const marginRight = 16.0;
            const marginTop = 32.0;
            const marginBottom = 16.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            final plotH = math.max<double>(
              1,
              size.height - marginTop - marginBottom,
            );
            if (local.dx < marginLeft ||
                local.dx > marginLeft + plotW ||
                local.dy < marginTop ||
                local.dy > marginTop + plotH) {
              _hoveredCell.value = null;
              return;
            }
            final rowIdx =
                ((local.dy - marginTop) / plotH * _horizonData.length)
                    .floor()
                    .clamp(0, _horizonData.length - 1);
            final stepIdx =
                ((local.dx - marginLeft) / plotW * (_horizonSteps - 1))
                    .round()
                    .clamp(0, _horizonSteps - 1);
            _hoveredCell.value = (rowIdx, stepIdx);
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredCell.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _HorizonChartPainter(
                  bands: _bands,
                  scheme: _scheme,
                  hoveredCell: _hoveredCell,
                  colorScheme: colorScheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (area), flutter_d3_scale_port, '
          'flutter_d3_scale_chromatic_port (schemeBlues, schemeGreens, '
          'schemePurples), and clipped layered Canvas translations.',
    );
  }
}

class _HorizonChartPainter({
  required final int bands,
  required final _HorizonScheme scheme,
  required final ValueNotifier<(int, int)?> hoveredCell,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredCell);

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 16.0;
    const marginRight = 16.0;
    const marginTop = 32.0;
    const marginBottom = 16.0;
    const rowGap = 3.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );
    final rowCount = _horizonData.length;
    final rowH = (plotHeight - rowGap * (rowCount - 1)) / rowCount;

    final xTime = scaleLinear(domain: [0, 24], range: [0, plotWidth]);
    final topAxis = Axis.linear(AxisOrientation.top, xTime)
      ..ticksCount(math.max(4, (plotWidth / 100).floor()))
      ..tickSizeOuter = 0
      ..tickFormat = (v) => '${v.round().toString().padLeft(2, '0')}:00';

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(marginLeft, marginTop - 4),
      cache: axisCache,
      style: AxisStyle(
        domainColor: colorScheme.onSurface.withValues(alpha: 0.55),
        showDomain: false,
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          fontSize: 11,
          fontFamily: 'sans-serif',
        ),
      ),
    );

    final colors = scheme.colorsForBands(bands);
    final xIdx = scaleLinear(
      domain: [0, _horizonSteps - 1],
      range: [0, plotWidth],
    );
    final y = scaleLinear(
      domain: [0, _horizonMax],
      range: [rowH, rowH - bands * rowH],
    );
    final areaGen = area<double>()
      ..x = ((_, i, _) => xIdx(i))
      ..y0Const(rowH)
      ..y1 = ((v, _, _) => y(v))
      ..curve = curveMonotoneX;

    final rowBgPaint = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.9);
    final bandPaint = Paint()..style = PaintingStyle.fill;
    final hovered = hoveredCell.value;

    for (var r = 0; r < rowCount; r++) {
      final top = marginTop + r * (rowH + rowGap);
      final path = areaGen.toUiPath(_horizonData[r].values);

      canvas
        ..save()
        ..translate(marginLeft, top)
        ..clipRect(Rect.fromLTWH(0, 0, plotWidth, rowH))
        ..drawRect(Rect.fromLTWH(0, 0, plotWidth, rowH), rowBgPaint);

      for (var b = 0; b < bands; b++) {
        bandPaint.color = colors[b];
        canvas
          ..save()
          ..translate(0, b * rowH)
          ..drawPath(path, bandPaint)
          ..restore();
      }

      if (hovered != null && hovered.$1 == r) {
        canvas.drawRect(
          Rect.fromLTWH(0, 0, plotWidth, rowH),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }

      final tp = TextPainter(
        text: TextSpan(
          text: _horizonData[r].label,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.86),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                color: colorScheme.surfaceContainerLowest.withValues(
                  alpha: 0.85,
                ),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(8, (rowH - tp.height) * 0.5));

      canvas.restore();
    }

    if (hovered != null) {
      final px = marginLeft + xIdx(hovered.$2);
      canvas.drawLine(
        Offset(px, marginTop),
        Offset(px, marginTop + plotHeight),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.65)
          ..strokeWidth = 1.1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HorizonChartPainter oldDelegate) =>
      bands != oldDelegate.bands ||
      scheme != oldDelegate.scheme ||
      colorScheme != oldDelegate.colorScheme;
}
