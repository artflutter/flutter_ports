// Original code, not ported from D3: Non-contiguous US cartogram (@d3/non-contiguous-cartogram).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

enum _CartogramMetric(final String label, final String unit) {
  population('Population', 'M'),
  electoral('Electoral Votes', 'EV'),
  gdp('GDP', r'$B'),
  equalArea('Equal Area', ''),
}

class const _UsStateData(
  final String code,
  final String name,
  final double popMillions,
  final int electoralVotes,
  final double gdpBillions,
  final List<d3g.GeoPosition> ring,
) {
  d3g.GeoPolygon get polygon => d3g.GeoPolygon(<List<d3g.GeoPosition>>[ring]);

  double metricValue(_CartogramMetric m) => switch (m) {
    _CartogramMetric.population => popMillions,
    _CartogramMetric.electoral => electoralVotes.toDouble(),
    _CartogramMetric.gdp => gdpBillions,
    _CartogramMetric.equalArea => 1.0,
  };
}

/// All 50 US states with simplified geographic rings (clockwise spherical
/// winding for `geoAlbersUsa`) and real Population, Electoral Vote, and GDP
/// figures.
const List<_UsStateData> _usStates = <_UsStateData>[
  _UsStateData('WA', 'Washington', 7.81, 12, 802, [
    (-124.7, 48.4),
    (-122.7, 49.0),
    (-117.0, 49.0),
    (-117.0, 46.0),
    (-124.0, 46.2),
    (-124.7, 48.4),
  ]),
  _UsStateData('OR', 'Oregon', 4.23, 8, 316, [
    (-124.0, 46.2),
    (-117.0, 46.0),
    (-117.0, 42.0),
    (-124.3, 42.0),
    (-124.0, 46.2),
  ]),
  _UsStateData('CA', 'California', 38.97, 54, 3862, [
    (-124.3, 42.0),
    (-120.0, 42.0),
    (-120.0, 39.0),
    (-114.6, 35.0),
    (-114.7, 32.7),
    (-117.1, 32.5),
    (-120.6, 34.6),
    (-122.5, 37.8),
    (-124.3, 42.0),
  ]),
  _UsStateData('NV', 'Nevada', 3.19, 6, 239, [
    (-120.0, 42.0),
    (-114.0, 42.0),
    (-114.0, 37.0),
    (-114.6, 35.0),
    (-120.0, 39.0),
    (-120.0, 42.0),
  ]),
  _UsStateData('ID', 'Idaho', 1.96, 4, 119, [
    (-117.0, 49.0),
    (-116.0, 49.0),
    (-114.5, 45.5),
    (-111.0, 44.5),
    (-111.0, 42.0),
    (-117.0, 42.0),
    (-117.0, 49.0),
  ]),
  _UsStateData('MT', 'Montana', 1.13, 4, 71, [
    (-116.0, 49.0),
    (-104.0, 49.0),
    (-104.0, 45.0),
    (-111.0, 44.5),
    (-114.5, 45.5),
    (-116.0, 49.0),
  ]),
  _UsStateData('WY', 'Wyoming', 0.58, 3, 50, [
    (-111.0, 45.0),
    (-104.0, 45.0),
    (-104.0, 41.0),
    (-111.0, 41.0),
    (-111.0, 45.0),
  ]),
  _UsStateData('UT', 'Utah', 3.42, 6, 273, [
    (-114.0, 42.0),
    (-111.0, 42.0),
    (-111.0, 41.0),
    (-109.0, 41.0),
    (-109.0, 37.0),
    (-114.0, 37.0),
    (-114.0, 42.0),
  ]),
  _UsStateData('AZ', 'Arizona', 7.43, 11, 508, [
    (-114.6, 37.0),
    (-109.0, 37.0),
    (-109.0, 31.3),
    (-111.1, 31.3),
    (-114.8, 32.7),
    (-114.6, 37.0),
  ]),
  _UsStateData('CO', 'Colorado', 5.88, 10, 520, [
    (-109.0, 41.0),
    (-102.0, 41.0),
    (-102.0, 37.0),
    (-109.0, 37.0),
    (-109.0, 41.0),
  ]),
  _UsStateData('NM', 'New Mexico', 2.11, 5, 130, [
    (-109.0, 37.0),
    (-103.0, 37.0),
    (-103.0, 32.0),
    (-106.5, 31.8),
    (-109.0, 31.3),
    (-109.0, 37.0),
  ]),
  _UsStateData('ND', 'North Dakota', 0.78, 3, 74, [
    (-104.0, 49.0),
    (-97.2, 49.0),
    (-96.6, 45.9),
    (-104.0, 45.9),
    (-104.0, 49.0),
  ]),
  _UsStateData('SD', 'South Dakota', 0.92, 3, 72, [
    (-104.0, 45.9),
    (-96.6, 45.9),
    (-96.4, 42.5),
    (-104.0, 43.0),
    (-104.0, 45.9),
  ]),
  _UsStateData('NE', 'Nebraska', 1.98, 5, 178, [
    (-104.0, 43.0),
    (-96.4, 42.5),
    (-95.3, 40.0),
    (-102.0, 40.0),
    (-102.0, 41.0),
    (-104.0, 41.0),
    (-104.0, 43.0),
  ]),
  _UsStateData('KS', 'Kansas', 2.94, 6, 226, [
    (-102.0, 40.0),
    (-94.6, 40.0),
    (-94.6, 37.0),
    (-102.0, 37.0),
    (-102.0, 40.0),
  ]),
  _UsStateData('OK', 'Oklahoma', 4.05, 7, 254, [
    (-103.0, 37.0),
    (-94.6, 37.0),
    (-94.5, 33.6),
    (-100.0, 34.5),
    (-100.0, 36.5),
    (-103.0, 36.5),
    (-103.0, 37.0),
  ]),
  _UsStateData('TX', 'Texas', 30.50, 40, 2564, [
    (-103.0, 36.5),
    (-100.0, 36.5),
    (-100.0, 34.5),
    (-94.0, 33.6),
    (-93.8, 29.7),
    (-97.2, 25.9),
    (-101.4, 29.8),
    (-103.5, 29.0),
    (-106.5, 31.8),
    (-103.0, 32.0),
    (-103.0, 36.5),
  ]),
  _UsStateData('MN', 'Minnesota', 5.74, 10, 472, [
    (-97.2, 49.0),
    (-90.0, 48.0),
    (-92.2, 46.8),
    (-91.2, 43.5),
    (-96.4, 43.5),
    (-97.2, 49.0),
  ]),
  _UsStateData('IA', 'Iowa', 3.21, 6, 249, [
    (-96.4, 43.5),
    (-91.2, 43.5),
    (-90.2, 41.8),
    (-91.4, 40.6),
    (-95.8, 40.6),
    (-96.4, 43.5),
  ]),
  _UsStateData('MO', 'Missouri', 6.20, 10, 422, [
    (-95.8, 40.6),
    (-91.4, 40.6),
    (-89.1, 37.0),
    (-89.5, 36.0),
    (-94.6, 36.5),
    (-95.8, 40.6),
  ]),
  _UsStateData('AR', 'Arkansas', 3.07, 6, 176, [
    (-94.6, 36.5),
    (-90.1, 36.5),
    (-91.2, 33.0),
    (-94.0, 33.0),
    (-94.6, 36.5),
  ]),
  _UsStateData('LA', 'Louisiana', 4.57, 8, 310, [
    (-94.0, 33.0),
    (-91.2, 33.0),
    (-91.0, 31.0),
    (-89.2, 30.2),
    (-89.3, 29.1),
    (-93.8, 29.7),
    (-94.0, 33.0),
  ]),
  _UsStateData('WI', 'Wisconsin', 5.91, 10, 414, [
    (-92.2, 46.8),
    (-87.6, 45.2),
    (-87.8, 42.5),
    (-90.6, 42.5),
    (-92.2, 46.8),
  ]),
  _UsStateData('IL', 'Illinois', 12.55, 19, 1083, [
    (-90.6, 42.5),
    (-87.5, 42.5),
    (-87.5, 39.0),
    (-88.1, 37.8),
    (-89.2, 37.0),
    (-91.4, 40.6),
    (-90.6, 42.5),
  ]),
  _UsStateData('MI', 'Michigan', 10.04, 15, 659, [
    (-86.5, 45.8),
    (-83.5, 45.6),
    (-82.4, 43.0),
    (-83.4, 41.7),
    (-86.8, 41.8),
    (-86.5, 45.8),
  ]),
  _UsStateData('IN', 'Indiana', 6.86, 11, 497, [
    (-87.5, 41.8),
    (-84.8, 41.8),
    (-84.8, 38.8),
    (-86.0, 38.0),
    (-87.9, 37.8),
    (-87.5, 41.8),
  ]),
  _UsStateData('OH', 'Ohio', 11.79, 17, 873, [
    (-84.8, 41.8),
    (-80.5, 42.0),
    (-80.5, 40.0),
    (-82.2, 38.4),
    (-84.8, 39.1),
    (-84.8, 41.8),
  ]),
  _UsStateData('KY', 'Kentucky', 4.53, 8, 278, [
    (-88.0, 37.8),
    (-84.8, 39.1),
    (-82.2, 38.4),
    (-82.8, 37.2),
    (-83.7, 36.6),
    (-89.2, 36.5),
    (-88.0, 37.8),
  ]),
  _UsStateData('TN', 'Tennessee', 7.13, 11, 523, [
    (-89.2, 36.5),
    (-81.7, 36.6),
    (-84.3, 35.0),
    (-90.2, 35.0),
    (-89.2, 36.5),
  ]),
  _UsStateData('MS', 'Mississippi', 2.94, 6, 146, [
    (-90.2, 35.0),
    (-88.2, 35.0),
    (-88.4, 30.3),
    (-89.5, 30.2),
    (-91.2, 33.0),
    (-90.2, 35.0),
  ]),
  _UsStateData('AL', 'Alabama', 5.11, 9, 300, [
    (-88.2, 35.0),
    (-85.6, 35.0),
    (-85.0, 32.0),
    (-85.0, 31.0),
    (-87.5, 30.3),
    (-88.4, 30.3),
    (-88.2, 35.0),
  ]),
  _UsStateData('GA', 'Georgia', 11.03, 16, 805, [
    (-85.6, 35.0),
    (-83.1, 35.0),
    (-80.8, 32.1),
    (-81.5, 30.7),
    (-84.9, 30.7),
    (-85.6, 35.0),
  ]),
  _UsStateData('FL', 'Florida', 22.61, 30, 1580, [
    (-87.5, 30.7),
    (-81.5, 30.7),
    (-80.1, 26.8),
    (-80.3, 25.2),
    (-81.8, 25.8),
    (-82.8, 28.0),
    (-84.0, 29.9),
    (-87.5, 30.3),
    (-87.5, 30.7),
  ]),
  _UsStateData('SC', 'South Carolina', 5.37, 9, 322, [
    (-83.1, 35.0),
    (-80.9, 35.2),
    (-78.6, 33.9),
    (-80.8, 32.1),
    (-83.1, 35.0),
  ]),
  _UsStateData('NC', 'North Carolina', 10.84, 16, 767, [
    (-84.3, 35.0),
    (-81.7, 36.6),
    (-75.8, 36.5),
    (-75.5, 35.2),
    (-78.0, 33.9),
    (-80.9, 35.2),
    (-84.3, 35.0),
  ]),
  _UsStateData('VA', 'Virginia', 8.72, 13, 708, [
    (-83.7, 36.6),
    (-81.5, 37.3),
    (-78.4, 39.4),
    (-77.1, 38.9),
    (-75.9, 36.9),
    (-75.8, 36.5),
    (-83.7, 36.6),
  ]),
  _UsStateData('WV', 'West Virginia', 1.77, 4, 100, [
    (-82.5, 38.5),
    (-80.5, 40.5),
    (-78.4, 39.4),
    (-80.3, 37.5),
    (-82.2, 37.5),
    (-82.5, 38.5),
  ]),
  _UsStateData('MD', 'Maryland', 6.18, 10, 512, [
    (-79.4, 39.7),
    (-75.8, 39.7),
    (-75.2, 38.4),
    (-77.0, 38.6),
    (-79.4, 39.3),
    (-79.4, 39.7),
  ]),
  _UsStateData('DE', 'Delaware', 1.03, 3, 93, [
    (-75.8, 39.8),
    (-75.5, 39.8),
    (-75.1, 38.5),
    (-75.7, 38.5),
    (-75.8, 39.8),
  ]),
  _UsStateData('PA', 'Pennsylvania', 12.96, 19, 965, [
    (-80.5, 42.2),
    (-75.1, 42.0),
    (-74.8, 40.2),
    (-75.4, 39.7),
    (-80.5, 39.7),
    (-80.5, 42.2),
  ]),
  _UsStateData('NJ', 'New Jersey', 9.29, 14, 799, [
    (-75.1, 41.3),
    (-73.9, 41.0),
    (-74.0, 40.4),
    (-74.9, 38.9),
    (-75.5, 39.7),
    (-75.1, 41.3),
  ]),
  _UsStateData('NY', 'New York', 19.57, 28, 2152, [
    (-79.7, 42.3),
    (-76.2, 44.2),
    (-73.4, 45.0),
    (-73.5, 41.0),
    (-74.0, 40.5),
    (-75.1, 42.0),
    (-79.7, 42.0),
    (-79.7, 42.3),
  ]),
  _UsStateData('CT', 'Connecticut', 3.62, 7, 340, [
    (-73.7, 42.0),
    (-71.8, 42.0),
    (-71.8, 41.3),
    (-73.6, 41.0),
    (-73.7, 42.0),
  ]),
  _UsStateData('RI', 'Rhode Island', 1.10, 4, 77, [
    (-71.8, 42.0),
    (-71.1, 42.0),
    (-71.1, 41.3),
    (-71.8, 41.3),
    (-71.8, 42.0),
  ]),
  _UsStateData('MA', 'Massachusetts', 7, 11, 734, [
    (-73.5, 42.7),
    (-70.8, 42.9),
    (-70.0, 41.7),
    (-71.8, 42.0),
    (-73.5, 42.0),
    (-73.5, 42.7),
  ]),
  _UsStateData('VT', 'Vermont', 0.65, 3, 43, [
    (-73.3, 45.0),
    (-71.5, 45.0),
    (-72.4, 42.7),
    (-73.3, 42.7),
    (-73.3, 45.0),
  ]),
  _UsStateData('NH', 'New Hampshire', 1.40, 4, 111, [
    (-71.5, 45.1),
    (-71.0, 45.1),
    (-70.7, 43.0),
    (-72.4, 42.7),
    (-71.5, 45.1),
  ]),
  _UsStateData('ME', 'Maine', 1.40, 4, 91, [
    (-71.0, 45.2),
    (-69.2, 47.4),
    (-67.8, 47.0),
    (-67.0, 44.9),
    (-70.7, 43.1),
    (-71.0, 45.2),
  ]),
  _UsStateData('AK', 'Alaska', 0.73, 3, 67, [
    (-166.0, 60.0),
    (-165.0, 65.5),
    (-163.0, 68.5),
    (-156.5, 71.3),
    (-146.0, 70.2),
    (-141.0, 69.6),
    (-141.0, 60.2),
    (-136.5, 58.2),
    (-133.5, 55.2),
    (-146.5, 60.5),
    (-156.5, 56.8),
    (-162.0, 55.2),
    (-166.0, 60.0),
  ]),
  _UsStateData('HI', 'Hawaii', 1.44, 4, 108, [
    (-160.2, 22.1),
    (-159.3, 22.2),
    (-157.7, 21.5),
    (-156.1, 20.9),
    (-154.8, 19.6),
    (-155.6, 18.9),
    (-156.8, 20.6),
    (-158.3, 21.3),
    (-160.2, 22.1),
  ]),
];

final d3g.GeoFeatureCollection<_UsStateData> _usStatesCollection =
    d3g.GeoFeatureCollection<_UsStateData>(<d3g.GeoFeature<_UsStateData>>[
      for (final s in _usStates)
        d3g.GeoFeature<_UsStateData>(
          id: s.code,
          properties: s,
          geometry: s.polygon,
        ),
    ]);

d3g.GeoAlbersUsaProjection _makeCartogramProjection(Size size, bool compact) {
  final pad = compact ? 6.0 : 22.0;
  final bottomReserve = compact ? 6.0 : 38.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad - bottomReserve);
  return d3g.geoAlbersUsa()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usStatesCollection);
}

class const _ProjectedState({
  required final _UsStateData data,
  required final ui.Path basePath,
  required final Offset centroid,
  required final double areaPx,
  required final double targetScale,
});

List<_ProjectedState> _projectStates(
  d3g.GeoAlbersUsaProjection proj,
  _CartogramMetric metric,
) {
  final geoPath = d3g.geoPath(proj);
  final basePaths = <ui.Path>[];
  final centroids = <Offset>[];
  final areas = <double>[];
  var totalArea = 0.0;
  var totalValue = 0.0;

  for (final s in _usStates) {
    final poly = s.polygon;
    basePaths.add(geoPath.toUiPath(poly));
    final c = geoPath.centroid(poly);
    centroids.add(
      c.$1.isFinite && c.$2.isFinite ? Offset(c.$1, c.$2) : Offset.zero,
    );
    final a = math.max<double>(1, geoPath.area(poly));
    areas.add(a);
    totalArea += a;
    totalValue += s.metricValue(metric);
  }

  return <_ProjectedState>[
    for (var i = 0; i < _usStates.length; i++)
      _ProjectedState(
        data: _usStates[i],
        basePath: basePaths[i],
        centroid: centroids[i],
        areaPx: areas[i],
        targetScale: metric == _CartogramMetric.equalArea
            ? 1.0
            : (math.sqrt(
                        (_usStates[i].metricValue(metric) / totalValue) /
                            (areas[i] / totalArea),
                      ) *
                      0.78)
                  .clamp(0.24, 1.48),
      ),
  ];
}

/// The projected states of one size and metric, with the reference
/// outlines merged into one path (the states never overlap).
final class _CartogramLayout({
  required final List<_ProjectedState> states,
  required final ui.Path outlines,
});

/// Layouts by size, mode and metric: a rebuild, a hover or an animation
/// frame projects nothing again.
final Map<(Size, bool, _CartogramMetric), _CartogramLayout> _layoutCache =
    <(Size, bool, _CartogramMetric), _CartogramLayout>{};

_CartogramLayout _cartogramLayout(
  Size size,
  _CartogramMetric metric, {
  required bool compact,
}) {
  final key = (size, compact, metric);
  final cached = _layoutCache[key];
  if (cached != null) return cached;
  if (_layoutCache.length > 16) _layoutCache.clear();
  final states = _projectStates(
    _makeCartogramProjection(size, compact),
    metric,
  );
  final outlines = ui.Path();
  for (final st in states) {
    outlines.addPath(st.basePath, Offset.zero);
  }
  return _layoutCache[key] = _CartogramLayout(
    states: states,
    outlines: outlines,
  );
}

/// Static miniature thumbnail for the Non-contiguous cartogram gallery card.
class const NonContiguousCartogramThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [NonContiguousCartogramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _CartogramPainter(
        fromMetric: _CartogramMetric.population,
        toMetric: _CartogramMetric.population,
        t: 1,
        showOutlines: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive non-contiguous US cartogram (`@d3/non-contiguous-cartogram`).
class const NonContiguousCartogramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [NonContiguousCartogramPage].
  this;

  @override
  State<NonContiguousCartogramPage> createState() =>
      _NonContiguousCartogramPageState();
}

class _NonContiguousCartogramPageState()
    extends State<NonContiguousCartogramPage>
    with SingleTickerProviderStateMixin {
  _CartogramMetric _fromMetric = _CartogramMetric.population;
  _CartogramMetric _toMetric = _CartogramMetric.population;
  bool _showOutlines = true;
  final ValueNotifier<int?> _hovered = ValueNotifier<int?>(null);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: easeCubicInOut.toCurve(),
  );

  @override
  void dispose() {
    _controller.dispose();
    _hovered.dispose();
    super.dispose();
  }

  void _selectMetric(_CartogramMetric next) {
    if (next == _toMetric) return;
    setState(() {
      _fromMetric = _toMetric;
      _toMetric = next;
    });
    _controller
      ..value = 0.0
      ..forward();
  }

  String _formatMetric(_UsStateData s, _CartogramMetric m) => switch (m) {
    _CartogramMetric.population => '${s.popMillions.toStringAsFixed(2)}M',
    _CartogramMetric.electoral => '${s.electoralVotes} EV',
    _CartogramMetric.gdp => '\$${s.gdpBillions.round()}B',
    _CartogramMetric.equalArea => 'Geographic area',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final m in _CartogramMetric.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _toMetric == m,
              onSelected: (_) => _selectMetric(m),
            ),
          FilterChip(
            label: const Text('Reference outlines'),
            selected: _showOutlines,
            onSelected: (v) => setState(() => _showOutlines = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hovered,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Metric: ${_toMetric.label} · Hover any state to compare '
              'scaled area vs geographic baseline',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final s = _usStates[idx];
          var totalVal = 0.0;
          for (final st in _usStates) {
            totalVal += st.metricValue(_toMetric);
          }
          final sharePct = (s.metricValue(_toMetric) / totalVal) * 100.0;
          final detail = _toMetric == _CartogramMetric.equalArea
              ? '${s.name} (${s.code}) · 1.00× baseline scale · '
                    'Pop ${s.popMillions.toStringAsFixed(2)}M · '
                    '${s.electoralVotes} EV · \$${s.gdpBillions.round()}B GDP'
              : '${s.name} (${s.code}) · ${_formatMetric(s, _toMetric)} '
                    '(${sharePct.toStringAsFixed(1)}% of US) · '
                    'Pop ${s.popMillions.toStringAsFixed(2)}M · '
                    '${s.electoralVotes} EV';
          return Text(
            detail,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final projected = _cartogramLayout(
            size,
            _toMetric,
            compact: false,
          ).states;

          void hitTest(Offset pos) {
            // First check scaled paths, then base outlines so tiny states
            // remain easy to inspect.
            for (var i = projected.length - 1; i >= 0; i--) {
              final st = projected[i];
              final inv = (pos - st.centroid) / st.targetScale + st.centroid;
              if (st.basePath.contains(inv)) {
                _hovered.value = i;
                return;
              }
            }
            for (var i = projected.length - 1; i >= 0; i--) {
              if (projected[i].basePath.contains(pos)) {
                _hovered.value = i;
                return;
              }
            }
            _hovered.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: AnimatedBuilder(
                animation: _curved,
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _CartogramPainter(
                    fromMetric: _fromMetric,
                    toMetric: _toMetric,
                    t: _curved.value,
                    showOutlines: _showOutlines,
                    colorScheme: scheme,
                    compact: false,
                  ),
                  foregroundPainter: _CartogramHoverPainter(
                    fromMetric: _fromMetric,
                    toMetric: _toMetric,
                    t: _curved.value,
                    hoveredIndex: _hovered,
                    colorScheme: scheme,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath.centroid, '
          'geoPath.area), flutter_d3_ease_port (easeCubicInOut), and '
          'flutter_d3_scale_chromatic_port (interpolateRdYlBu). Each state '
          'scales smoothly around its projected centroid.',
    );
  }
}

/// The color of a state scaled by [k]: blue (contracted) to neutral yellow
/// (1.0) to warm red-orange (expanded).
Color _scaleColor(double k) =>
    _scalePalette((1.0 - ((k - 0.25) / 1.2)).clamp(0.08, 0.92));

final Color Function(double) _scalePalette = interpolateRdYlBu
    .toUiColorInterpolator();

/// Paints one scaled state with its fill, its outline and its label.
void _paintScaledState(
  Canvas canvas,
  _ProjectedState st,
  double k, {
  required bool hovered,
  required bool compact,
  required ColorScheme colorScheme,
}) {
  final dark = colorScheme.brightness == Brightness.dark;
  canvas
    ..save()
    ..translate(st.centroid.dx, st.centroid.dy)
    ..scale(k, k)
    ..translate(-st.centroid.dx, -st.centroid.dy)
    ..drawPath(
      st.basePath,
      Paint()
        ..color = _scaleColor(k)
            .withValues(alpha: hovered ? 0.96 : (compact ? 0.85 : 0.82)),
    );
  // The thin white outlines are separators: a thumbnail leaves them out.
  if (!compact) {
    canvas.drawPath(
      st.basePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (hovered ? 2.0 : 0.9) / k
        ..color = hovered
            ? colorScheme.onSurface
            : (dark ? Colors.black : Colors.white).withValues(alpha: 0.75),
    );
  }
  canvas.restore();

  // State code labels for clearly visible states or hovered state.
  if (!compact && (st.areaPx * k * k > 420 || hovered)) {
    final tp = TextPainter(
      text: TextSpan(
        text: st.data.code,
        style: TextStyle(
          fontSize: hovered ? 10.5 : 8.5,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
          color: const Color(0xFF0F172A),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(st.centroid.dx - tp.width / 2, st.centroid.dy - tp.height / 2),
    );
  }
}

class _CartogramPainter({
  required final _CartogramMetric fromMetric,
  required final _CartogramMetric toMetric,
  required final double t,
  required final bool showOutlines,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final to = _cartogramLayout(size, toMetric, compact: compact);
    final toStates = to.states;
    final fromStates = fromMetric == toMetric
        ? toStates
        : _cartogramLayout(size, fromMetric, compact: compact).states;
    final dark = colorScheme.brightness == Brightness.dark;

    // Faint reference geographic outlines underneath.
    if (showOutlines) {
      canvas.drawPath(
        to.outlines,
        Paint()
          ..color = (dark ? Colors.white : const Color(0xFF0F172A)).withValues(
            alpha: dark ? 0.04 : 0.035,
          ),
      );
      // The thin outline strokes are separators: a thumbnail leaves them out.
      if (!compact) {
        final outlineStroke = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75
          ..color = colorScheme.outlineVariant.withValues(alpha: 0.75);
        for (final st in toStates) {
          canvas.drawPath(st.basePath, outlineStroke);
        }
      }
    }

    // The hovered state is painted again on top by the hover painter.
    for (var i = 0; i < toStates.length; ++i) {
      final k = ui.lerpDouble(
        fromStates[i].targetScale,
        toStates[i].targetScale,
        t,
      )!;
      _paintScaledState(
        canvas,
        toStates[i],
        k,
        hovered: false,
        compact: compact,
        colorScheme: colorScheme,
      );
    }

    if (!compact) {
      _paintScaleLegend(canvas, size);
    }
  }

  void _paintScaleLegend(Canvas canvas, Size size) {
    final barW = math.min<double>(220, size.width - 48);
    if (barW < 80) return;
    const barH = 8.0;
    final left = (size.width - barW) / 2;
    final top = size.height - 26;
    const steps = 24;
    final segW = barW / steps;
    final paint = Paint()..style = PaintingStyle.fill;

    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barW, barH),
          const Radius.circular(4),
        ),
      );
    for (var i = 0; i < steps; i++) {
      final frac = i / (steps - 1);
      paint.color = _scalePalette(0.92 - frac * 0.84);
      canvas.drawRect(
        Rect.fromLTWH(left + i * segW, top, segW + 0.6, barH),
        paint,
      );
    }
    canvas
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barW, barH),
          const Radius.circular(4),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = colorScheme.outlineVariant,
      );

    final style = TextStyle(
      fontSize: 10,
      fontFamily: 'monospace',
      color: colorScheme.onSurfaceVariant,
    );
    for (final (label, frac) in const <(String, double)>[
      ('0.25×', 0.0),
      ('1.0×', 0.5),
      ('1.45×', 1.0),
    ]) {
      final tp = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      final x = (left + barW * frac - tp.width * frac).clamp(
        4.0,
        size.width - tp.width - 4,
      );
      tp.paint(canvas, Offset(x, top + barH + 3));
    }
  }

  @override
  bool shouldRepaint(covariant _CartogramPainter oldDelegate) =>
      fromMetric != oldDelegate.fromMetric ||
      toMetric != oldDelegate.toMetric ||
      t != oldDelegate.t ||
      showOutlines != oldDelegate.showOutlines ||
      colorScheme != oldDelegate.colorScheme;
}

/// The hovered state, painted again on top of the base map.
class _CartogramHoverPainter({
  required final _CartogramMetric fromMetric,
  required final _CartogramMetric toMetric,
  required final double t,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final i = hoveredIndex.value;
    if (i == null) return;
    final toStates = _cartogramLayout(size, toMetric, compact: false).states;
    if (i < 0 || i >= toStates.length) return;
    final fromStates = _cartogramLayout(
      size,
      fromMetric,
      compact: false,
    ).states;
    final k = ui.lerpDouble(
      fromStates[i].targetScale,
      toStates[i].targetScale,
      t,
    )!;
    _paintScaledState(
      canvas,
      toStates[i],
      k,
      hovered: true,
      compact: false,
      colorScheme: colorScheme,
    );
  }

  @override
  bool shouldRepaint(covariant _CartogramHoverPainter oldDelegate) =>
      fromMetric != oldDelegate.fromMetric ||
      toMetric != oldDelegate.toMetric ||
      t != oldDelegate.t ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme;
}
