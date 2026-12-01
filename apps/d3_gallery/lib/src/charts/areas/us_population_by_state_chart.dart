// Original code, not ported from D3: U.S. population by state 1790–1990 example (@d3/u-s-population-by-state-1790-1990).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _CensusRegion(final String label, final Color color) {
  northeast('Northeast', Color(0xFF3B82F6)),
  midwest('Midwest', Color(0xFF10B981)),
  south('South', Color(0xFFF59E0B)),
  west('West', Color(0xFFEF4444)),
}

final class const _StateSpec(
  final String code,
  final _CensusRegion region,
  final double shade,
);

const List<_StateSpec> _stateSpecs = [
  _StateSpec('NY', _CensusRegion.northeast, 0),
  _StateSpec('PA', _CensusRegion.northeast, 0.16),
  _StateSpec('MA', _CensusRegion.northeast, 0.30),
  _StateSpec('NE-Other', _CensusRegion.northeast, 0.44),
  _StateSpec('IL', _CensusRegion.midwest, 0),
  _StateSpec('OH', _CensusRegion.midwest, 0.16),
  _StateSpec('MI', _CensusRegion.midwest, 0.30),
  _StateSpec('MW-Other', _CensusRegion.midwest, 0.44),
  _StateSpec('TX', _CensusRegion.south, 0),
  _StateSpec('FL', _CensusRegion.south, 0.16),
  _StateSpec('VA', _CensusRegion.south, 0.30),
  _StateSpec('S-Other', _CensusRegion.south, 0.44),
  _StateSpec('CA', _CensusRegion.west, 0),
  _StateSpec('WA', _CensusRegion.west, 0.18),
  _StateSpec('W-Other', _CensusRegion.west, 0.36),
];

final List<String> _stateKeys = [for (final s in _stateSpecs) s.code];

final class const _DecadePopulation(
  final int year,
  final Map<String, double> statesMillions,
  final Map<_CensusRegion, double> regionsMillions,
);

// Historical U.S. Census regional totals (in millions), 1790–1990.
const List<(int, double, double, double, double)> _historicalRegions = [
  (1790, 1.97, 0.00, 1.96, 0.00),
  (1800, 2.64, 0.05, 2.62, 0.00),
  (1810, 3.49, 0.29, 3.46, 0.00),
  (1820, 4.36, 0.86, 4.42, 0.00),
  (1830, 5.54, 1.61, 5.71, 0.00),
  (1840, 6.76, 3.35, 6.95, 0.00),
  (1850, 8.63, 5.40, 8.98, 0.18),
  (1860, 10.59, 9.10, 11.13, 0.62),
  (1870, 12.30, 12.98, 12.29, 0.99),
  (1880, 14.51, 17.36, 16.52, 1.77),
  (1890, 17.41, 22.41, 20.03, 3.10),
  (1900, 21.05, 26.33, 24.52, 4.31),
  (1910, 25.87, 29.89, 29.39, 7.08),
  (1920, 29.66, 34.02, 33.13, 9.21),
  (1930, 34.43, 38.59, 37.86, 12.32),
  (1940, 35.98, 40.14, 41.67, 14.38),
  (1950, 39.48, 44.46, 47.20, 20.19),
  (1960, 44.68, 51.62, 54.97, 28.05),
  (1970, 49.04, 56.57, 62.80, 34.80),
  (1980, 49.14, 58.87, 75.37, 43.17),
  (1990, 50.81, 59.67, 85.45, 52.79),
];

List<_DecadePopulation> _buildPopulationSeries() {
  final out = <_DecadePopulation>[];
  for (var i = 0; i < _historicalRegions.length; i++) {
    final (year, ne, mw, so, we) = _historicalRegions[i];
    final t = i / (_historicalRegions.length - 1);
    final states = <String, double>{
      'NY': ne * (0.30 + 0.06 * math.sin(t * math.pi)),
      'PA': ne * 0.24,
      'MA': ne * 0.14,
      'NE-Other': ne * (0.32 - 0.06 * math.sin(t * math.pi)),
      'IL': mw * (0.14 + 0.08 * t),
      'OH': mw * 0.20,
      'MI': mw * (0.08 + 0.09 * t),
      'MW-Other': mw * (0.58 - 0.17 * t),
      'TX': so * (0.04 + 0.17 * t),
      'FL': so * (0.01 + 0.14 * t * t),
      'VA': so * (0.28 - 0.19 * t),
      'S-Other': so * (0.67 + 0.02 * t - 0.14 * t * t),
      'CA': we * (0.42 + 0.15 * t),
      'WA': we * 0.11,
      'W-Other': we * (0.47 - 0.15 * t),
    };
    out.add(
      _DecadePopulation(year, states, {
        _CensusRegion.northeast: ne,
        _CensusRegion.midwest: mw,
        _CensusRegion.south: so,
        _CensusRegion.west: we,
      }),
    );
  }
  return out;
}

final List<_DecadePopulation> _populationSeries = _buildPopulationSeries();

Color _shadeForState(_StateSpec spec) =>
    Color.lerp(spec.region.color, Colors.white, spec.shade)!;

enum _PopulationMode(final String label, final StackOffset offset) {
  absolute('Absolute (M)', stackOffsetNone),
  share('Share (%)', stackOffsetExpand),
}

/// Live miniature thumbnail for the U.S. population by state gallery card.
class const UsPopulationByStateThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [UsPopulationByStateThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _UsPopThumbnailPainter());
  }
}

class _UsPopThumbnailPainter() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final s = stack<_DecadePopulation, String>(keys: _stateKeys)
      ..value = ((row, key, _, _) => row.statesMillions[key] ?? 0);
    final series = s(_populationSeries);
    var yMax = 0.0;
    for (final layer in series) {
      for (final pt in layer.points) {
        if (pt.y1 > yMax) yMax = pt.y1;
      }
    }

    final x = scaleLinear(domain: [1790, 1990], range: [pad, size.width - pad]);
    final y = scaleLinear(
      domain: [0, yMax * 1.04],
      range: [size.height - pad, pad],
    );

    final areaGen = area<StackPoint<_DecadePopulation>>()
      ..x = ((d, _, _) => x(d.data.year))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1));

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < series.length; i++) {
      paint.color = _shadeForState(_stateSpecs[i]);
      canvas.drawPath(areaGen.toUiPath(series[i].points), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _UsPopThumbnailPainter oldDelegate) => false;
}

/// Interactive U.S. population by state & region 1790–1990 chart
/// (`@d3/u-s-population-by-state-1790-1990`).
class const UsPopulationByStatePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [UsPopulationByStatePage].
  this;

  @override
  State<UsPopulationByStatePage> createState() =>
      _UsPopulationByStatePageState();
}

class _UsPopulationByStatePageState() extends State<UsPopulationByStatePage> {
  _PopulationMode _mode = _PopulationMode.absolute;
  _CensusRegion? _selectedRegion;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _popFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredIndex.dispose();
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
          Text(
            'Mode',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _PopulationMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _mode == mode,
              onSelected: (_) => setState(() => _mode = mode),
            ),
          const SizedBox(width: 8),
          for (final region in _CensusRegion.values)
            FilterChip(
              avatar: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: region.color,
                  shape: BoxShape.circle,
                ),
              ),
              label: Text(region.label),
              selected: _selectedRegion == region,
              onSelected: (_) => setState(() {
                _selectedRegion = _selectedRegion == region ? null : region;
              }),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover any census decade (1790–1990) to inspect total U.S. '
              'population and regional shares.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final dec = _populationSeries[idx];
          final total = dec.regionsMillions.values.fold<double>(
            0,
            (a, b) => a + b,
          );
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${dec.year} Census',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Total ${_popFmt(total)}M',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final region in _CensusRegion.values)
                Text(
                  '${region.label}: ${_popFmt(dec.regionsMillions[region]!)}M '
                  '(${_pctFmt(dec.regionsMillions[region]! / total)})',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                    color: region.color,
                    fontWeight: FontWeight.w600,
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
            const marginLeft = 56.0;
            const marginRight = 24.0;
            final plotW = math.max<double>(
              1,
              size.width - marginLeft - marginRight,
            );
            if (local.dx < marginLeft || local.dx > marginLeft + plotW) {
              _hoveredIndex.value = null;
              return;
            }
            final x = scaleLinear(
              domain: [1790, 1990],
              range: [marginLeft, marginLeft + plotW],
            );
            final year = x.invert(local.dx);
            final idx = ((year - 1790) / 10).round().clamp(
              0,
              _populationSeries.length - 1,
            );
            _hoveredIndex.value = idx;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onPanUpdate: (d) => updateHover(d.localPosition),
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _UsPopulationPainter(
                  mode: _mode,
                  selectedRegion: _selectedRegion,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Stacked state bands grouped by U.S. Census region (Northeast, '
          'Midwest, South, West) from 1790 to 1990. Toggle between Absolute '
          '(millions) and Share (%) via stackOffsetNone / stackOffsetExpand.',
    );
  }
}

class _UsPopulationPainter({
  required final _PopulationMode mode,
  required final _CensusRegion? selectedRegion,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.0%');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 24.0;
    const marginTop = 20.0;
    const marginBottom = 38.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final s = stack<_DecadePopulation, String>(
      keys: _stateKeys,
      offset: mode.offset,
    )..value = ((row, key, _, _) => row.statesMillions[key] ?? 0);
    final series = s(_populationSeries);

    var yMax = 1.0;
    if (mode == _PopulationMode.absolute) {
      yMax = 0.0;
      for (final layer in series) {
        for (final pt in layer.points) {
          if (pt.y1 > yMax) yMax = pt.y1;
        }
      }
    }

    final x = scaleLinear(domain: [1790, 1990], range: [0, plotWidth]);
    final y = scaleLinear(domain: [0, yMax], range: [plotHeight, 0]);
    if (mode == _PopulationMode.absolute) y.nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(5)
      ..tickSizeOuter = 0
      ..tickFormat = mode == _PopulationMode.share
          ? _pctFmt.call
          : (v) => '${v.round()}M';
    final bottomAxis = Axis.linear(AxisOrientation.bottom, x)
      ..ticksCount(math.max(5, (plotWidth / 95).floor()))
      ..tickSizeOuter = 0
      ..tickFormat = (v) => '${v.round()}';

    if (mode == _PopulationMode.absolute) {
      paintAxis(
        canvas,
        leftAxis.layout(),
        origin: const Offset(marginLeft, marginTop),
        cache: axisCache,
        style: AxisStyle(
          domainColor: domainColor,
          showDomain: false,
          showTicks: false,
          labelStyle: labelStyle,
          gridColor: gridColor,
          gridLength: plotWidth,
        ),
      );
    }

    final areaGen = area<StackPoint<_DecadePopulation>>()
      ..x = ((d, _, _) => x(d.data.year))
      ..y0 = ((d, _, _) => y(d.y0))
      ..y1 = ((d, _, _) => y(d.y1));

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = colorScheme.surface.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    for (var i = 0; i < series.length; i++) {
      final spec = _stateSpecs[i];
      final base = _shadeForState(spec);
      final dimmed = selectedRegion != null && selectedRegion != spec.region;
      fillPaint.color = dimmed ? base.withValues(alpha: 0.16) : base;
      final path = areaGen.toUiPath(series[i].points);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, borderPaint);
    }

    final idx = hoveredIndex.value;
    if (idx != null) {
      final px = x(_populationSeries[idx].year);
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, plotHeight),
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.8)
          ..strokeWidth = 1.2,
      );
    }

    canvas.restore();

    if (mode == _PopulationMode.share) {
      paintAxis(
        canvas,
        leftAxis.layout(),
        origin: const Offset(marginLeft, marginTop),
        cache: axisCache,
        style: AxisStyle(
          domainColor: domainColor,
          showDomain: false,
          labelStyle: labelStyle,
        ),
      );
    }
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );
  }

  @override
  bool shouldRepaint(covariant _UsPopulationPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      selectedRegion != oldDelegate.selectedRegion ||
      colorScheme != oldDelegate.colorScheme;
}
