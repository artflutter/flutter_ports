// Original code, not ported from D3: The Impact of Vaccines (@d3/the-impact-of-vaccines).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

const int _firstYear = 1928;
const int _lastYear = 2002;
const int _vaccineYear = 1963;
const int _yearCount = _lastYear - _firstYear + 1;

const List<String> _statesAlphabetical = [
  'Alabama',
  'Alaska',
  'Arizona',
  'Arkansas',
  'California',
  'Colorado',
  'Connecticut',
  'Delaware',
  'District of Columbia',
  'Florida',
  'Georgia',
  'Hawaii',
  'Idaho',
  'Illinois',
  'Indiana',
  'Iowa',
  'Kansas',
  'Kentucky',
  'Louisiana',
  'Maine',
  'Maryland',
  'Massachusetts',
  'Michigan',
  'Minnesota',
  'Mississippi',
  'Missouri',
  'Montana',
  'Nebraska',
  'Nevada',
  'New Hampshire',
  'New Jersey',
  'New Mexico',
  'New York',
  'North Carolina',
  'North Dakota',
  'Ohio',
  'Oklahoma',
  'Oregon',
  'Pennsylvania',
  'Rhode Island',
  'South Carolina',
  'South Dakota',
  'Tennessee',
  'Texas',
  'Utah',
  'Vermont',
  'Virginia',
  'Washington',
  'West Virginia',
  'Wisconsin',
  'Wyoming',
];

enum _StateSort(final String label) {
  alphabetical('Alphabetical'),
  byPeak('By Pre-Vaccine Peak'),
}

final class const _HoveredCell(
  final String state,
  final int year,
  final double? casesPer100k,
);

/// Synthetic yet historically faithful state-by-year measles incidence matrix
/// (cases per 100,000 population, 1928–2002), modeled after Project Tycho and
/// the WSJ chart (`@d3/the-impact-of-vaccines`).
final Map<String, List<double?>> _measlesByState = _buildMeaslesData();

Map<String, List<double?>> _buildMeaslesData() {
  final rng = math.Random(1963);
  final out = <String, List<double?>>{};

  // National epidemic surge years pre-vaccine.
  const nationalWaves = <int, double>{
    1934: 1.55,
    1935: 1.75,
    1938: 1.65,
    1941: 1.85,
    1943: 1.30,
    1946: 1.35,
    1951: 1.45,
    1954: 1.40,
    1958: 1.60,
    1962: 1.25,
  };

  for (var si = 0; si < _statesAlphabetical.length; si++) {
    final state = _statesAlphabetical[si];
    final stateBaseline = 240 + (si * 73 % 310) + rng.nextDouble() * 140;
    final phase = (si * 0.71) % (2 * math.pi);
    final freq = 2.1 + (si % 3) * 0.35;
    final row = List<double?>.filled(_yearCount, null);

    for (var yi = 0; yi < _yearCount; yi++) {
      final year = _firstYear + yi;
      // Pre-statehood reporting gaps for Alaska and Hawaii.
      if ((state == 'Alaska' || state == 'Hawaii') && year < 1953) {
        row[yi] = null;
        continue;
      }

      if (year <= _vaccineYear) {
        final cycle = 0.55 + 0.55 * math.sin(yi * freq + phase);
        final wave = nationalWaves[year] ?? 1.0;
        final spike = rng.nextDouble() < 0.08
            ? 1.8 + rng.nextDouble() * 1.4
            : 1.0;
        final noise = 0.6 + rng.nextDouble() * 0.85;
        final rate = (stateBaseline * cycle * wave * spike * noise).clamp(
          4.0,
          2950.0,
        );
        row[yi] = rate;
      } else {
        final dt = year - _vaccineYear;
        // Steep post-1963 vaccine drop, with a modest 1989–1991 outbreak blip.
        var rate =
            stateBaseline * math.exp(-dt * 0.58) * (0.5 + rng.nextDouble());
        if (year >= 1989 &&
            year <= 1991 &&
            (si % 4 == 0 || rng.nextDouble() < 0.35)) {
          rate += 4 + rng.nextDouble() * 24;
        }
        if (year >= 1994) {
          rate *= 0.15;
        }
        row[yi] = rate < 0.05 ? 0.0 : rate;
      }
    }
    out[state] = row;
  }
  return out;
}

final Map<_StateSort, List<String>> _sortedStatesCache = {};

/// The states in the order of [sort], computed once per order.
List<String> _sortedStates(_StateSort sort) =>
    _sortedStatesCache.putIfAbsent(sort, () => _sortStates(sort));

List<String> _sortStates(_StateSort sort) {
  final list = List<String>.of(_statesAlphabetical);
  if (sort == _StateSort.byPeak) {
    double peakOf(String state) {
      var best = 0.0;
      for (final v in _measlesByState[state]!) {
        if (v != null && v > best) best = v;
      }
      return best;
    }

    list.sort((a, b) => peakOf(b).compareTo(peakOf(a)));
  }
  return list;
}

ScaleSequentialPow<Color> _makeColorScale() => scaleSequentialSqrt<Color>(
  interpolatePuRd.toUiColorInterpolator(),
  domain: const [0, 2600],
)..clamp = true;

/// Writes the two triangles of the rectangle [l], [t], [r], [b] as quad
/// number [quad] into [positions] (12 floats per quad).
void _putQuad(
  Float32List positions,
  int quad,
  double l,
  double t,
  double r,
  double b,
) {
  final p = quad * 12;
  positions[p] = l;
  positions[p + 1] = t;
  positions[p + 2] = r;
  positions[p + 3] = t;
  positions[p + 4] = r;
  positions[p + 5] = b;
  positions[p + 6] = l;
  positions[p + 7] = t;
  positions[p + 8] = r;
  positions[p + 9] = b;
  positions[p + 10] = l;
  positions[p + 11] = b;
}

/// The vertex colors (6 per cell) of the rows [states], with [missingColor]
/// for a year with no data.
Int32List _cellColors(
  List<String> states,
  Color missingColor,
  ScaleSequentialPow<Color> color,
) {
  final colors = Int32List(states.length * _yearCount * 6);
  final missing = missingColor.toARGB32();
  var i = 0;
  for (final state in states) {
    final row = _measlesByState[state]!;
    for (var c = 0; c < _yearCount; c++) {
      final v = row[c];
      colors.fillRange(i, i + 6, v == null ? missing : color(v).toARGB32());
      i += 6;
    }
  }
  return colors;
}

/// Live miniature thumbnail for the Impact of Vaccines gallery card.
class const ImpactOfVaccinesThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [ImpactOfVaccinesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _VaccinesThumbnailPainter(
        markerColor: Theme.of(context).colorScheme.onSurface,
        missingColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    );
  }
}

class _VaccinesThumbnailPainter({
  required final Color markerColor,
  required final Color missingColor,
}) extends CustomPainter {
  static final ScaleSequentialPow<Color> _color = _makeColorScale();

  /// Sample 26 rows for crisp thumbnail rendering.
  static final List<String> _states = [
    for (var i = 0; i < _statesAlphabetical.length; i += 2)
      _statesAlphabetical[i],
  ];

  /// The cell mesh of the last thumbnail size and missing color.
  static final Map<(Size, Color), ui.Vertices> _verticesByKey = {};

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 6.0;
    const padY = 8.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    final cellW = w / _yearCount;
    final cellH = h / _states.length;

    final key = (size, missingColor);
    var vertices = _verticesByKey[key];
    if (vertices == null) {
      final positions = Float32List(_states.length * _yearCount * 12);
      var q = 0;
      for (var r = 0; r < _states.length; r++) {
        for (var c = 0; c < _yearCount; c++) {
          final l = padX + c * cellW;
          final t = padY + r * cellH;
          _putQuad(positions, q++, l, t, l + cellW + 0.3, t + cellH + 0.2);
        }
      }
      vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        colors: _cellColors(_states, missingColor, _color),
      );
      _verticesByKey
        ..clear()
        ..[key] = vertices;
    }
    canvas.drawVertices(vertices, BlendMode.dst, Paint());

    final vacX = padX + (_vaccineYear - _firstYear) * cellW;
    canvas.drawLine(
      Offset(vacX, padY - 2),
      Offset(vacX, padY + h + 2),
      Paint()
        ..color = markerColor.withValues(alpha: 0.85)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _VaccinesThumbnailPainter oldDelegate) =>
      markerColor != oldDelegate.markerColor ||
      missingColor != oldDelegate.missingColor;
}

/// Interactive Impact of Vaccines heatmap (`@d3/the-impact-of-vaccines`).
class const ImpactOfVaccinesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [ImpactOfVaccinesPage].
  this;

  @override
  State<ImpactOfVaccinesPage> createState() => _ImpactOfVaccinesPageState();
}

class _ImpactOfVaccinesPageState() extends State<ImpactOfVaccinesPage> {
  _StateSort _sort = _StateSort.alphabetical;
  bool _showMarker = true;
  final ValueNotifier<_HoveredCell?> _hovered = ValueNotifier<_HoveredCell?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _rateFmt = d3fmt.format(',.1f');

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final states = _sortedStates(_sort);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 620,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'States',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final s in _StateSort.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _sort == s,
              onSelected: (_) {
                _hovered.value = null;
                setState(() => _sort = s);
              },
            ),
          FilterChip(
            label: const Text('1963 Vaccine Line'),
            selected: _showMarker,
            onSelected: (v) => setState(() => _showMarker = v),
          ),
          const SizedBox(width: 6),
          _PuRdLegend(colorScheme: scheme),
        ],
      ),
      readout: ValueListenableBuilder<_HoveredCell?>(
        valueListenable: _hovered,
        builder: (context, cell, _) {
          if (cell == null) {
            return Text(
              'Hover or tap any state-year cell to inspect measles cases per '
              '100,000 people (1928–2002; vaccine licensed in 1963).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final era = cell.year < _vaccineYear
              ? 'Pre-vaccine'
              : cell.year == _vaccineYear
              ? 'Vaccine introduced'
              : 'Post-vaccine';
          final swatch = cell.casesPer100k == null
              ? scheme.surfaceContainerHighest
              : _makeColorScale()(cell.casesPer100k!);
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: swatch,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${cell.state} · ${cell.year}',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                cell.casesPer100k == null
                    ? 'No data'
                    : '${_rateFmt(cell.casesPer100k!)} per 100k',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                era,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const marginLeft = 128.0;
          const marginRight = 22.0;
          const marginTop = 44.0;
          const marginBottom = 16.0;

          final plotW = math.max<double>(
            40,
            size.width - marginLeft - marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - marginTop - marginBottom,
          );
          final x = scaleLinear(
            domain: const [_firstYear, _lastYear + 1],
            range: [0, plotW],
          );
          final y = scaleBand<String>(domain: states, range: [0, plotH])
            ..paddingInner = 0.08;

          void hitTest(Offset local) {
            final lx = local.dx - marginLeft;
            final ly = local.dy - marginTop;
            if (lx < 0 || lx > plotW || ly < 0 || ly > plotH) {
              _hovered.value = null;
              return;
            }
            final year = x.invert(lx).floor().clamp(_firstYear, _lastYear);
            final step = y.step;
            if (step <= 0) {
              _hovered.value = null;
              return;
            }
            final si = (ly / step).floor().clamp(0, states.length - 1);
            final state = states[si];
            final val = _measlesByState[state]![year - _firstYear];
            _hovered.value = _HoveredCell(state, year, val);
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _VaccinesHeatmapPainter(
                  states: states,
                  showMarker: _showMarker,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
                foregroundPainter: _VaccinesHoverPainter(
                  states: states,
                  hovered: _hovered,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleLinear, '
          'scaleSequentialSqrt), flutter_d3_scale_chromatic_port '
          '(interpolatePuRd), flutter_d3_axis_port (Axis.top, Axis.left, '
          'paintAxis), and flutter_d3_format_port (format).',
    );
  }
}

class _VaccinesHeatmapPainter({
  required final List<String> states,
  required final bool showMarker,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  static final ScaleSequentialPow<Color> _color = _makeColorScale();

  /// The cell mesh of the last size, row order and missing color.
  static final Map<(Size, List<String>, Color), ui.Vertices> _verticesByKey =
      {};

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 128.0;
    const marginRight = 22.0;
    const marginTop = 44.0;
    const marginBottom = 16.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLinear(
      domain: const [_firstYear, _lastYear + 1],
      range: [0, plotW],
    );
    final y = scaleBand<String>(domain: states, range: [0, plotH])
      ..paddingInner = 0.08;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final topAxis = Axis.top(x.toAxisScale())
      ..tickValues = const [1930, 1940, 1950, 1960, 1970, 1980, 1990, 2000]
      ..tickSizeOuter = 0
      ..tickFormat = ((v) => '${v.round()}');

    final leftAxis = Axis.left(y.toAxisScale())
      ..tickSizeInner = 0
      ..tickSizeOuter = 0
      ..tickPadding = 6;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.85),
          fontSize: 10.5,
          fontFamily: 'monospace',
        ),
      ),
    );

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.82),
          fontSize: 9.2,
          fontFamily: 'sans-serif',
        ),
      ),
    );

    // Paint heatmap cells as one vertex mesh.
    final cellW = plotW / _yearCount;
    final cellH = y.bandwidth;
    final missingColor = colorScheme.surfaceContainerHighest.withValues(
      alpha: 0.55,
    );
    final key = (size, states, missingColor);
    var vertices = _verticesByKey[key];
    if (vertices == null) {
      final positions = Float32List(states.length * _yearCount * 12);
      final w = math.max<double>(0.6, cellW - 0.5);
      final h = math.max<double>(1, cellH);
      for (var si = 0; si < states.length; si++) {
        final t = marginTop + (y(states[si]) ?? 0);
        for (var yi = 0; yi < _yearCount; yi++) {
          final l = marginLeft + yi * cellW;
          _putQuad(positions, si * _yearCount + yi, l, t, l + w, t + h);
        }
      }
      vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        colors: _cellColors(states, missingColor, _color),
      );
      _verticesByKey
        ..clear()
        ..[key] = vertices;
    }
    canvas.drawVertices(vertices, BlendMode.dst, Paint());

    // 1963 vaccine introduction vertical marker & label.
    if (showMarker) {
      final vx = marginLeft + x(_vaccineYear);
      canvas.drawLine(
        Offset(vx, marginTop - 6),
        Offset(vx, marginTop + plotH + 4),
        Paint()
          ..color = colorScheme.onSurface
          ..strokeWidth = 1.8,
      );

      final label = TextPainter(
        text: TextSpan(
          text: 'Vaccine introduced (1963)',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelX = math.min(marginLeft + plotW - label.width, vx + 6);
      label.paint(canvas, Offset(labelX, marginTop - 36));
    }
  }

  @override
  bool shouldRepaint(covariant _VaccinesHeatmapPainter oldDelegate) =>
      states != oldDelegate.states ||
      showMarker != oldDelegate.showMarker ||
      colorScheme != oldDelegate.colorScheme;
}

/// Draws the border of the hovered cell over the heatmap, so a hover
/// repaints only this layer.
class _VaccinesHoverPainter({
  required final List<String> states,
  required final ValueNotifier<_HoveredCell?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = hovered.value;
    if (cell == null) return;
    const marginLeft = 128.0;
    const marginRight = 22.0;
    const marginTop = 44.0;
    const marginBottom = 16.0;
    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);
    final y = scaleBand<String>(domain: states, range: [0, plotH])
      ..paddingInner = 0.08;
    final by = y(cell.state);
    if (by == null) return;
    final cellW = plotW / _yearCount;
    final cx = marginLeft + (cell.year - _firstYear) * cellW;
    canvas.drawRect(
      Rect.fromLTWH(cx, marginTop + by, cellW, y.bandwidth),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = colorScheme.onSurface,
    );
  }

  @override
  bool shouldRepaint(covariant _VaccinesHoverPainter oldDelegate) =>
      states != oldDelegate.states ||
      hovered != oldDelegate.hovered ||
      colorScheme != oldDelegate.colorScheme;
}

class const _PuRdLegend({required final ColorScheme colorScheme})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final interp = interpolatePuRd.toUiColorInterpolator();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '0',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 110,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colorScheme.outlineVariant),
            gradient: LinearGradient(
              colors: [for (var i = 0; i <= 10; i++) interp(i / 10)],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '2,600 / 100k',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
