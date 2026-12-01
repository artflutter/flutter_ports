// Original code, not ported from D3: Streamgraph example (@d3/streamgraph/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const List<String> _streamKeys = [
  'Technology',
  'Healthcare',
  'Manufacturing',
  'Finance',
  'Retail',
  'Energy',
  'Logistics',
  'Media',
];

final List<Map<String, double>> _streamData = _buildStreamData();

List<Map<String, double>> _buildStreamData() {
  const steps = 48;
  final rows = <Map<String, double>>[];
  for (var i = 0; i < steps; i++) {
    final t = i / (steps - 1);
    final row = <String, double>{'x': i.toDouble()};
    for (var k = 0; k < _streamKeys.length; k++) {
      final center = 0.1 + 0.8 * ((k * 0.37) % 1.0);
      final spread = 0.12 + 0.06 * (k % 3);
      final bump1 = math.exp(-math.pow((t - center) / spread, 2));
      final bump2 =
          0.55 *
          math.exp(
            -math.pow((t - ((center + 0.45) % 1.0)) / (spread * 1.3), 2),
          );
      final ripple = 0.12 * (1 + math.sin(t * math.pi * 4 + k * 1.1));
      row[_streamKeys[k]] = 8 + 42 * (bump1 + bump2 + ripple);
    }
    rows.add(row);
  }
  return rows;
}

enum _StreamOffsetMode(final String label, final StackOffset offset) {
  wiggle('Wiggle', stackOffsetWiggle),
  silhouette('Silhouette', stackOffsetSilhouette),
  expand('Expand (100%)', stackOffsetExpand),
  none('Baseline 0', stackOffsetNone),
}

/// Live miniature thumbnail for the Streamgraph gallery card.
class const StreamgraphThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StreamgraphThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StreamThumbnailPainter());
  }
}

class _StreamThumbnailPainter() extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final s = stack<Map<String, double>, String>(
      keys: _streamKeys,
      order: stackOrderInsideOut,
      offset: stackOffsetWiggle,
    );
    final series = s(_streamData);
    var yMin = double.infinity;
    var yMax = double.negativeInfinity;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y0 < yMin) yMin = pt.y0;
        if (pt.y1 > yMax) yMax = pt.y1;
      }
    }

    const pad = 6.0;
    final x = scaleLinear(
      domain: [0, _streamData.length - 1],
      range: [pad, size.width - pad],
    );
    final y = scaleLinear(
      domain: [yMin, yMax],
      range: [size.height - pad, pad],
    );

    final areaGen = area<StackPoint<Map<String, double>>>()
      ..x = ((_, i, _) => x(i))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1))
      ..curve = curveBasis;

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < series.length; i++) {
      paint.color = _palette[i % _palette.length];
      canvas.drawPath(areaGen.toUiPath(series[i].points), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StreamThumbnailPainter oldDelegate) => false;
}

/// Interactive Streamgraph visualization (`@d3/streamgraph/2`).
class const StreamgraphPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StreamgraphPage].
  this;

  @override
  State<StreamgraphPage> createState() => _StreamgraphPageState();
}

class _StreamgraphPageState() extends State<StreamgraphPage> {
  _StreamOffsetMode _offsetMode = _StreamOffsetMode.wiggle;
  String? _activeKey;
  final AxisPaintCache _axisCache = AxisPaintCache();
  static final List<Color> _palette = schemeTableau10.toUiColors();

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
          Text(
            'Offset',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _StreamOffsetMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _offsetMode == mode,
              onSelected: (_) => setState(() => _offsetMode = mode),
            ),
        ],
      ),
      readout: Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < _streamKeys.length; i++)
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => setState(() {
                final key = _streamKeys[i];
                _activeKey = _activeKey == key ? null : key;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _activeKey == _streamKeys[i]
                      ? _palette[i % _palette.length].withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _activeKey == _streamKeys[i]
                        ? _palette[i % _palette.length]
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _palette[i % _palette.length],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _streamKeys[i],
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: _activeKey == _streamKeys[i]
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      chart: CustomPaint(
        painter: _StreamgraphPainter(
          offset: _offsetMode.offset,
          activeKey: _activeKey,
          colorScheme: scheme,
          axisCache: _axisCache,
        ),
      ),
      notes:
          'Built with flutter_d3_shape_port (stack, stackOrderInsideOut, '
          'stackOffsetWiggle/Silhouette/Expand, area, curveBasis), '
          'flutter_d3_scale_port, flutter_d3_axis_port, and '
          'flutter_d3_scale_chromatic_port (schemeTableau10). Tap any sector '
          'in the legend bar to isolate its stream.',
    );
  }
}

class _StreamgraphPainter({
  required final StackOffset offset,
  required final String? activeKey,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 24.0;
    const marginRight = 24.0;
    const marginTop = 20.0;
    const marginBottom = 38.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final s = stack<Map<String, double>, String>(
      keys: _streamKeys,
      order: stackOrderInsideOut,
      offset: offset,
    );
    final series = s(_streamData);

    var yMin = double.infinity;
    var yMax = double.negativeInfinity;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y0 < yMin) yMin = pt.y0;
        if (pt.y1 > yMax) yMax = pt.y1;
      }
    }

    final x = scaleLinear(
      domain: [0, _streamData.length - 1],
      range: [0, plotW],
    );
    final y = scaleLinear(domain: [yMin, yMax], range: [plotH, 0]);

    final areaGen = area<StackPoint<Map<String, double>>>()
      ..x = ((_, i, _) => x(i))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1))
      ..curve = curveBasis;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < series.length; i++) {
      final layer = series[i];
      final baseColor = _palette[i % _palette.length];
      final dimmed = activeKey != null && activeKey != layer.key;
      fillPaint.color = dimmed ? baseColor.withValues(alpha: 0.18) : baseColor;
      canvas.drawPath(areaGen.toUiPath(layer.points), fillPaint);
    }

    canvas.restore();

    final timeAxis =
        Axis.linear(
            AxisOrientation.bottom,
            scaleLinear(domain: [2015, 2026], range: [0, plotW]),
          )
          ..ticksCount(6)
          ..tickSizeOuter = 0
          ..tickFormat = (v) => '${v.round()}';

    paintAxis(
      canvas,
      timeAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: colorScheme.onSurface.withValues(alpha: 0.6),
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _StreamgraphPainter oldDelegate) =>
      offset != oldDelegate.offset ||
      activeKey != oldDelegate.activeKey ||
      colorScheme != oldDelegate.colorScheme;
}
