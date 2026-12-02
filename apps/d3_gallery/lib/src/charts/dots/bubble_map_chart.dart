// Original code, not ported from D3: Bubble map example (@d3/bubble-map/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _MetroCity({
  required final String name,
  required final String state,
  required final double lon,
  required final double lat,
  required final double population,
});

enum _UsProjectionMode(final String label) {
  albersUsa('Albers USA (AK + HI)'),
  albersLower48('Albers (Lower 48)'),
}

/// Simplified contiguous United States landmass ring (clockwise spherical
/// winding for `d3-geo`).
const List<d3g.GeoPosition> _lower48Ring = <d3g.GeoPosition>[
  (-124.7, 48.4),
  (-122.7, 49.0),
  (-117.0, 49.0),
  (-110.0, 49.0),
  (-104.0, 49.0),
  (-95.1, 49.0),
  (-92.1, 46.8),
  (-89.5, 48.0),
  (-84.7, 46.5),
  (-83.5, 45.8),
  (-82.4, 43.0),
  (-83.1, 42.3),
  (-80.5, 42.2),
  (-78.9, 43.2),
  (-76.2, 44.1),
  (-74.8, 45.0),
  (-71.5, 45.0),
  (-69.2, 47.4),
  (-67.8, 47.0),
  (-67.0, 44.8),
  (-69.0, 44.0),
  (-70.3, 43.5),
  (-70.9, 42.3),
  (-70.0, 41.7),
  (-71.5, 41.3),
  (-73.8, 40.7),
  (-74.0, 40.2),
  (-74.9, 39.0),
  (-75.6, 38.0),
  (-75.9, 36.9),
  (-75.5, 35.2),
  (-77.9, 33.9),
  (-79.9, 32.8),
  (-81.2, 31.2),
  (-81.4, 30.2),
  (-80.5, 28.5),
  (-80.1, 25.8),
  (-81.1, 25.1),
  (-82.0, 26.5),
  (-82.7, 27.8),
  (-83.2, 29.3),
  (-84.2, 30.1),
  (-85.6, 30.1),
  (-87.5, 30.3),
  (-89.4, 29.1),
  (-91.2, 29.5),
  (-93.8, 29.7),
  (-95.0, 29.3),
  (-97.2, 27.8),
  (-97.2, 26.0),
  (-99.5, 27.5),
  (-101.0, 29.4),
  (-103.3, 29.0),
  (-104.7, 30.2),
  (-106.5, 31.8),
  (-109.0, 31.3),
  (-111.1, 31.3),
  (-114.7, 32.7),
  (-117.1, 32.5),
  (-118.4, 33.8),
  (-120.6, 34.5),
  (-121.9, 36.6),
  (-122.5, 37.8),
  (-123.8, 39.4),
  (-124.4, 40.4),
  (-124.5, 42.8),
  (-124.0, 46.2),
  (-124.7, 48.4),
];

/// Simplified Alaska mainland polygon (clockwise spherical winding).
const List<d3g.GeoPosition> _alaskaRing = <d3g.GeoPosition>[
  (-166.0, 60.0),
  (-165.0, 66.0),
  (-162.5, 69.8),
  (-156.5, 71.3),
  (-148.0, 70.2),
  (-141.0, 69.6),
  (-141.0, 60.2),
  (-134.0, 58.2),
  (-131.0, 55.2),
  (-135.5, 57.5),
  (-146.5, 60.5),
  (-152.0, 59.0),
  (-158.0, 56.5),
  (-163.0, 55.0),
  (-161.5, 58.5),
  (-166.0, 60.0),
];

/// Simplified Hawaii major island polygons (clockwise spherical winding).
const List<d3g.GeoPosition> _hawaiiBigIsland = <d3g.GeoPosition>[
  (-156.0, 19.7),
  (-155.8, 20.3),
  (-154.8, 19.5),
  (-155.7, 18.9),
  (-156.0, 19.7),
];

const List<d3g.GeoPosition> _hawaiiMaui = <d3g.GeoPosition>[
  (-156.7, 20.9),
  (-156.1, 20.9),
  (-156.0, 20.6),
  (-156.6, 20.6),
  (-156.7, 20.9),
];

const List<d3g.GeoPosition> _hawaiiOahu = <d3g.GeoPosition>[
  (-158.3, 21.6),
  (-157.7, 21.6),
  (-157.7, 21.2),
  (-158.2, 21.3),
  (-158.3, 21.6),
];

const d3g.GeoMultiPolygon _usFullLand = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    <List<d3g.GeoPosition>>[_lower48Ring],
    <List<d3g.GeoPosition>>[_alaskaRing],
    <List<d3g.GeoPosition>>[_hawaiiBigIsland],
    <List<d3g.GeoPosition>>[_hawaiiMaui],
    <List<d3g.GeoPosition>>[_hawaiiOahu],
  ],
);

const d3g.GeoMultiPolygon _usLower48Land = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    <List<d3g.GeoPosition>>[_lower48Ring],
  ],
);

/// Subtle simplified interior regional & state reference lines.
const d3g.GeoMultiLineString _usInteriorBorders = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
    // Western & Mountain dividers
    <d3g.GeoPosition>[(-124.2, 42.0), (-111.0, 42.0)],
    <d3g.GeoPosition>[(-120.0, 42.0), (-120.0, 39.0), (-114.6, 35.0)],
    <d3g.GeoPosition>[(-117.0, 49.0), (-117.0, 42.0)],
    <d3g.GeoPosition>[(-114.0, 42.0), (-114.0, 37.0)],
    <d3g.GeoPosition>[
      (-111.0, 45.0),
      (-111.0, 41.0),
      (-109.0, 41.0),
      (-109.0, 31.3),
    ],
    <d3g.GeoPosition>[(-114.6, 37.0), (-102.0, 37.0)],
    <d3g.GeoPosition>[(-104.0, 49.0), (-104.0, 41.0)],
    <d3g.GeoPosition>[(-102.0, 41.0), (-102.0, 37.0)],
    <d3g.GeoPosition>[(-103.0, 37.0), (-103.0, 32.0), (-106.5, 32.0)],
    // Plains & Midwest dividers
    <d3g.GeoPosition>[(-104.0, 45.9), (-96.5, 45.9)],
    <d3g.GeoPosition>[(-104.0, 43.0), (-96.4, 43.0)],
    <d3g.GeoPosition>[(-102.0, 40.0), (-95.3, 40.0)],
    <d3g.GeoPosition>[(-102.0, 37.0), (-94.6, 37.0)],
    <d3g.GeoPosition>[(-100.0, 36.5), (-100.0, 34.5), (-94.4, 33.6)],
    <d3g.GeoPosition>[(-96.5, 49.0), (-96.5, 43.5), (-91.2, 43.5)],
    <d3g.GeoPosition>[(-95.8, 40.6), (-91.4, 40.6)],
    <d3g.GeoPosition>[(-94.6, 37.0), (-94.4, 33.0), (-94.0, 29.7)],
    <d3g.GeoPosition>[(-94.4, 33.0), (-91.0, 33.0)],
    // Mississippi / Eastern dividers
    <d3g.GeoPosition>[
      (-91.2, 43.5),
      (-90.1, 38.6),
      (-89.2, 37.0),
      (-91.0, 33.0),
      (-89.5, 30.2),
    ],
    <d3g.GeoPosition>[(-90.4, 42.5), (-87.5, 42.5)],
    <d3g.GeoPosition>[(-87.5, 41.7), (-87.5, 38.0)],
    <d3g.GeoPosition>[(-84.8, 41.7), (-84.8, 39.1)],
    <d3g.GeoPosition>[(-89.2, 36.5), (-81.7, 36.6), (-75.9, 36.6)],
    <d3g.GeoPosition>[(-88.2, 35.0), (-83.1, 35.0)],
    <d3g.GeoPosition>[(-88.4, 35.0), (-88.4, 30.2)],
    <d3g.GeoPosition>[(-85.0, 35.0), (-85.0, 31.0), (-81.4, 30.7)],
    <d3g.GeoPosition>[(-80.5, 42.2), (-80.5, 39.7), (-75.1, 39.7)],
    <d3g.GeoPosition>[(-79.8, 42.0), (-75.0, 42.0)],
  ],
);

/// Major U.S. metropolitan areas with approximate 2023 Census MSA populations,
/// sorted descending so smaller circles draw cleanly above larger circles.
const List<_MetroCity> _metros = <_MetroCity>[
  _MetroCity(
    name: 'New York',
    state: 'NY',
    lon: -74.01,
    lat: 40.71,
    population: 19571216,
  ),
  _MetroCity(
    name: 'Los Angeles',
    state: 'CA',
    lon: -118.24,
    lat: 34.05,
    population: 12799100,
  ),
  _MetroCity(
    name: 'Chicago',
    state: 'IL',
    lon: -87.63,
    lat: 41.88,
    population: 9262825,
  ),
  _MetroCity(
    name: 'Dallas–Fort Worth',
    state: 'TX',
    lon: -96.80,
    lat: 32.78,
    population: 8100037,
  ),
  _MetroCity(
    name: 'Houston',
    state: 'TX',
    lon: -95.37,
    lat: 29.76,
    population: 7510253,
  ),
  _MetroCity(
    name: 'Atlanta',
    state: 'GA',
    lon: -84.39,
    lat: 33.75,
    population: 6307261,
  ),
  _MetroCity(
    name: 'Washington, D.C.',
    state: 'DC',
    lon: -77.04,
    lat: 38.91,
    population: 6304975,
  ),
  _MetroCity(
    name: 'Philadelphia',
    state: 'PA',
    lon: -75.17,
    lat: 39.95,
    population: 6246160,
  ),
  _MetroCity(
    name: 'Miami',
    state: 'FL',
    lon: -80.19,
    lat: 25.76,
    population: 6183199,
  ),
  _MetroCity(
    name: 'Phoenix',
    state: 'AZ',
    lon: -112.07,
    lat: 33.45,
    population: 5070110,
  ),
  _MetroCity(
    name: 'Boston',
    state: 'MA',
    lon: -71.06,
    lat: 42.36,
    population: 4919179,
  ),
  _MetroCity(
    name: 'Riverside',
    state: 'CA',
    lon: -117.40,
    lat: 33.95,
    population: 4688053,
  ),
  _MetroCity(
    name: 'San Francisco',
    state: 'CA',
    lon: -122.42,
    lat: 37.77,
    population: 4566961,
  ),
  _MetroCity(
    name: 'Detroit',
    state: 'MI',
    lon: -83.05,
    lat: 42.33,
    population: 4342304,
  ),
  _MetroCity(
    name: 'Seattle',
    state: 'WA',
    lon: -122.33,
    lat: 47.61,
    population: 4044837,
  ),
  _MetroCity(
    name: 'Minneapolis',
    state: 'MN',
    lon: -93.27,
    lat: 44.98,
    population: 3712020,
  ),
  _MetroCity(
    name: 'Tampa',
    state: 'FL',
    lon: -82.46,
    lat: 27.95,
    population: 3342963,
  ),
  _MetroCity(
    name: 'San Diego',
    state: 'CA',
    lon: -117.16,
    lat: 32.72,
    population: 3269973,
  ),
  _MetroCity(
    name: 'Denver',
    state: 'CO',
    lon: -104.99,
    lat: 39.74,
    population: 3005131,
  ),
  _MetroCity(
    name: 'Baltimore',
    state: 'MD',
    lon: -76.61,
    lat: 39.29,
    population: 2834316,
  ),
  _MetroCity(
    name: 'Orlando',
    state: 'FL',
    lon: -81.38,
    lat: 28.54,
    population: 2817933,
  ),
  _MetroCity(
    name: 'Charlotte',
    state: 'NC',
    lon: -80.84,
    lat: 35.23,
    population: 2805115,
  ),
  _MetroCity(
    name: 'St. Louis',
    state: 'MO',
    lon: -90.20,
    lat: 38.63,
    population: 2796999,
  ),
  _MetroCity(
    name: 'San Antonio',
    state: 'TX',
    lon: -98.49,
    lat: 29.42,
    population: 2703999,
  ),
  _MetroCity(
    name: 'Portland',
    state: 'OR',
    lon: -122.68,
    lat: 45.52,
    population: 2508050,
  ),
  _MetroCity(
    name: 'Austin',
    state: 'TX',
    lon: -97.74,
    lat: 30.27,
    population: 2473275,
  ),
  _MetroCity(
    name: 'Pittsburgh',
    state: 'PA',
    lon: -80,
    lat: 40.44,
    population: 2422725,
  ),
  _MetroCity(
    name: 'Sacramento',
    state: 'CA',
    lon: -121.49,
    lat: 38.58,
    population: 2420608,
  ),
  _MetroCity(
    name: 'Las Vegas',
    state: 'NV',
    lon: -115.14,
    lat: 36.17,
    population: 2336573,
  ),
  _MetroCity(
    name: 'Cincinnati',
    state: 'OH',
    lon: -84.51,
    lat: 39.10,
    population: 2271479,
  ),
  _MetroCity(
    name: 'Kansas City',
    state: 'MO',
    lon: -94.58,
    lat: 39.10,
    population: 2221343,
  ),
  _MetroCity(
    name: 'Columbus',
    state: 'OH',
    lon: -83,
    lat: 39.96,
    population: 2180271,
  ),
  _MetroCity(
    name: 'Cleveland',
    state: 'OH',
    lon: -81.69,
    lat: 41.50,
    population: 2158932,
  ),
  _MetroCity(
    name: 'Indianapolis',
    state: 'IN',
    lon: -86.16,
    lat: 39.77,
    population: 2138468,
  ),
  _MetroCity(
    name: 'Nashville',
    state: 'TN',
    lon: -86.78,
    lat: 36.16,
    population: 2102573,
  ),
  _MetroCity(
    name: 'San Jose',
    state: 'CA',
    lon: -121.89,
    lat: 37.34,
    population: 1945767,
  ),
  _MetroCity(
    name: 'Virginia Beach',
    state: 'VA',
    lon: -75.98,
    lat: 36.85,
    population: 1787169,
  ),
  _MetroCity(
    name: 'Jacksonville',
    state: 'FL',
    lon: -81.66,
    lat: 30.33,
    population: 1713240,
  ),
  _MetroCity(
    name: 'Milwaukee',
    state: 'WI',
    lon: -87.91,
    lat: 43.04,
    population: 1560424,
  ),
  _MetroCity(
    name: 'Raleigh',
    state: 'NC',
    lon: -78.64,
    lat: 35.78,
    population: 1509231,
  ),
  _MetroCity(
    name: 'Oklahoma City',
    state: 'OK',
    lon: -97.52,
    lat: 35.47,
    population: 1477926,
  ),
  _MetroCity(
    name: 'Louisville',
    state: 'KY',
    lon: -85.76,
    lat: 38.25,
    population: 1365557,
  ),
  _MetroCity(
    name: 'Memphis',
    state: 'TN',
    lon: -90.05,
    lat: 35.15,
    population: 1335674,
  ),
  _MetroCity(
    name: 'Richmond',
    state: 'VA',
    lon: -77.44,
    lat: 37.54,
    population: 1349732,
  ),
  _MetroCity(
    name: 'Salt Lake City',
    state: 'UT',
    lon: -111.89,
    lat: 40.76,
    population: 1267864,
  ),
  _MetroCity(
    name: 'Birmingham',
    state: 'AL',
    lon: -86.80,
    lat: 33.52,
    population: 1184290,
  ),
  _MetroCity(
    name: 'Buffalo',
    state: 'NY',
    lon: -78.88,
    lat: 42.89,
    population: 1155604,
  ),
  _MetroCity(
    name: 'Tucson',
    state: 'AZ',
    lon: -110.97,
    lat: 32.22,
    population: 1063162,
  ),
  _MetroCity(
    name: 'New Orleans',
    state: 'LA',
    lon: -90.07,
    lat: 29.95,
    population: 963212,
  ),
  _MetroCity(
    name: 'Honolulu',
    state: 'HI',
    lon: -157.86,
    lat: 21.31,
    population: 989408,
  ),
  _MetroCity(
    name: 'Omaha',
    state: 'NE',
    lon: -95.93,
    lat: 41.26,
    population: 983969,
  ),
  _MetroCity(
    name: 'Albuquerque',
    state: 'NM',
    lon: -106.65,
    lat: 35.08,
    population: 922296,
  ),
  _MetroCity(
    name: 'El Paso',
    state: 'TX',
    lon: -106.49,
    lat: 31.76,
    population: 873331,
  ),
  _MetroCity(
    name: 'Boise',
    state: 'ID',
    lon: -116.20,
    lat: 43.62,
    population: 824657,
  ),
  _MetroCity(
    name: 'Des Moines',
    state: 'IA',
    lon: -93.62,
    lat: 41.59,
    population: 737164,
  ),
  _MetroCity(
    name: 'Wichita',
    state: 'KS',
    lon: -97.34,
    lat: 37.69,
    population: 652939,
  ),
  _MetroCity(
    name: 'Spokane',
    state: 'WA',
    lon: -117.43,
    lat: 47.66,
    population: 600292,
  ),
  _MetroCity(
    name: 'Anchorage',
    state: 'AK',
    lon: -149.90,
    lat: 61.22,
    population: 401314,
  ),
  _MetroCity(
    name: 'Fargo',
    state: 'ND',
    lon: -96.79,
    lat: 46.88,
    population: 262620,
  ),
  _MetroCity(
    name: 'Billings',
    state: 'MT',
    lon: -108.50,
    lat: 45.78,
    population: 191685,
  ),
  _MetroCity(
    name: 'Cheyenne',
    state: 'WY',
    lon: -104.82,
    lat: 41.14,
    population: 100984,
  ),
];

const double _maxPopulation = 20000000;

d3g.GeoProjector _buildUsProjection(
  _UsProjectionMode mode,
  Size size, {
  required double pad,
}) {
  final w = math.max<double>(40, size.width - pad * 2);
  final h = math.max<double>(40, size.height - pad * 2);
  if (mode == _UsProjectionMode.albersUsa) {
    return d3g.geoAlbersUsa()
      ..fitExtent(((pad, pad), (pad + w, pad + h)), _usFullLand);
  }
  return d3g.geoAlbers()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usLower48Land);
}

/// Live miniature thumbnail for the Bubble map gallery card.
class const BubbleMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BubbleMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BubbleMapPainter(
        mode: _UsProjectionMode.albersUsa,
        maxRadius: 15,
        hoveredIndex: null,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive U.S. proportional-circle Bubble map (`@d3/bubble-map/2`).
class const BubbleMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BubbleMapPage].
  this;

  @override
  State<BubbleMapPage> createState() => _BubbleMapPageState();
}

class _BubbleMapPageState() extends State<BubbleMapPage> {
  _UsProjectionMode _mode = _UsProjectionMode.albersUsa;
  double _maxRadius = 38;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _popFmt = d3fmt.format(',.0f');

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
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Projection',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _UsProjectionMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _mode == mode,
              onSelected: (_) => setState(() {
                _mode = mode;
                _hoveredIndex.value = null;
              }),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Max radius',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _maxRadius,
                  min: 20,
                  max: 56,
                  onChanged: (v) => setState(() => _maxRadius = v),
                ),
              ),
              Text(
                '${_maxRadius.round()} px',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover or tap any metropolitan bubble to inspect population '
              '(${_metros.length} U.S. metro areas scaled by area via '
              'scaleSqrt).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final city = _metros[idx];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${city.name}, ${city.state}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Pop. ${_popFmt(city.population)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${city.lat.toStringAsFixed(2)}°N, '
                '${(-city.lon).toStringAsFixed(2)}°W',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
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

          void hitTest(Offset local) {
            final projection = _buildUsProjection(_mode, size, pad: 22);
            final radiusScale = scaleSqrt(
              domain: [0, _maxPopulation],
              range: [0, _maxRadius],
            );

            int? bestIdx;
            var bestScore = double.infinity;
            for (var i = 0; i < _metros.length; i++) {
              final city = _metros[i];
              if (_mode == _UsProjectionMode.albersLower48 &&
                  (city.state == 'AK' || city.state == 'HI')) {
                continue;
              }
              final p = projection((city.lon, city.lat));
              if (p == null) continue;
              final dx = p.$1 - local.dx;
              final dy = p.$2 - local.dy;
              final dist = math.sqrt(dx * dx + dy * dy);
              final r = math.max<double>(radiusScale(city.population), 6);
              if (dist <= r + 6 && dist < bestScore) {
                bestScore = dist;
                bestIdx = i;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BubbleMapPainter(
                  mode: _mode,
                  maxRadius: _maxRadius,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoAlbers, geoPath, '
          'GeoPathUi.toUiPath), flutter_d3_scale_port (scaleSqrt), and '
          'flutter_d3_format_port (format). Circle area is proportional to '
          'population so perceptual comparisons remain accurate.',
    );
  }
}

class _BubbleMapPainter({
  required final _UsProjectionMode mode,
  required final double maxRadius,
  required final ValueNotifier<int?>? hoveredIndex,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail strokes are hairlines
  /// whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _popFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _shortFmt = d3fmt.format('.2s');

  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 8.0 : 22.0;
    final projection = _buildUsProjection(mode, size, pad: pad);
    final geoPath = d3g.geoPath(projection);
    final land = mode == _UsProjectionMode.albersUsa
        ? _usFullLand
        : _usLower48Land;

    final dark = colorScheme.brightness == Brightness.dark;
    final landFill = dark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final landStroke = dark ? const Color(0xFF4B5563) : const Color(0xFFFFFFFF);
    final borderStroke = dark
        ? const Color(0xFF374151)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.75);

    // In the thumbnail, each stroke is a hairline (width 0, one device
    // pixel), the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    Color ink(Color color, double width) => compact
        ? color.withValues(
            alpha: (color.a * width * devicePixelRatio).clamp(0.0, 1.0),
          )
        : color;

    final landPath = geoPath.toUiPath(land);
    canvas
      ..drawPath(landPath, Paint()..color = landFill)
      ..drawPath(
        geoPath.toUiPath(_usInteriorBorders),
        Paint()
          ..color = ink(borderStroke, 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 0.9,
      )
      ..drawPath(
        landPath,
        Paint()
          ..color = ink(landStroke, 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.15,
      );

    final radiusScale = scaleSqrt(
      domain: [0, _maxPopulation],
      range: [0, maxRadius],
    );
    final bubbleBase = dark ? const Color(0xFF8B5CF6) : const Color(0xFF965251);
    final bubbleFill = dark
        ? const Color(0xFFA78BFA).withValues(alpha: 0.42)
        : const Color(0xFF965251).withValues(alpha: 0.45);
    final bubbleBorder = dark
        ? const Color(0xFFDDD6FE).withValues(alpha: 0.75)
        : Colors.white.withValues(alpha: 0.85);

    final hovered = hoveredIndex?.value;
    Offset? hoveredCenter;
    double hoveredRadius = 0;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.0;

    for (var i = 0; i < _metros.length; i++) {
      final city = _metros[i];
      if (mode == _UsProjectionMode.albersLower48 &&
          (city.state == 'AK' || city.state == 'HI')) {
        continue;
      }
      final pt = projection((city.lon, city.lat));
      if (pt == null) continue;
      final center = Offset(pt.$1, pt.$2);
      final r = math.max<double>(
        radiusScale(city.population),
        compact ? 1.4 : 2.2,
      );

      if (hovered == i) {
        hoveredCenter = center;
        hoveredRadius = r;
        continue;
      }

      fillPaint.color = hovered != null
          ? bubbleFill.withValues(alpha: 0.24)
          : bubbleFill;
      strokePaint.color = ink(
        hovered != null ? bubbleBorder.withValues(alpha: 0.4) : bubbleBorder,
        0.6,
      );
      canvas
        ..drawCircle(center, r, fillPaint)
        ..drawCircle(center, r, strokePaint);
    }

    if (!compact) {
      _paintLegend(canvas, size, radiusScale, bubbleBase);
    }

    // Draw hovered bubble and floating tooltip above everything else.
    if (!compact && hovered != null && hoveredCenter != null) {
      final city = _metros[hovered];
      canvas
        ..drawCircle(
          hoveredCenter,
          hoveredRadius,
          Paint()..color = colorScheme.primary.withValues(alpha: 0.55),
        )
        ..drawCircle(
          hoveredCenter,
          hoveredRadius,
          Paint()
            ..color = colorScheme.onSurface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );

      final tp = TextPainter(
        text: TextSpan(
          text: '${city.name}, ${city.state}\n${_popFmt(city.population)}',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      var lx = hoveredCenter.dx + hoveredRadius + 10;
      var ly = hoveredCenter.dy - tp.height / 2;
      if (lx + tp.width + 14 > size.width - 8) {
        lx = hoveredCenter.dx - hoveredRadius - tp.width - 14;
      }
      ly = ly.clamp(10.0, size.height - tp.height - 10.0);

      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 7, ly - 5, tp.width + 14, tp.height + 10),
        const Radius.circular(8),
      );
      canvas
        ..drawRRect(bg, Paint()..color = colorScheme.primaryContainer)
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = colorScheme.primary.withValues(alpha: 0.55)
            ..strokeWidth = 1.0,
        );
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  void _paintLegend(
    Canvas canvas,
    Size size,
    ScalePow<double> radiusScale,
    Color accent,
  ) {
    const legendValues = <double>[1000000, 5000000, 15000000];
    final maxR = radiusScale(legendValues.last);
    final anchorX = size.width - maxR - 58;
    final baseY = size.height - 18;
    if (anchorX < 80 || baseY < maxR * 2 + 28) return;

    final circlePaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final fillPaint = Paint()..color = accent.withValues(alpha: 0.08);
    final linePaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.35)
      ..strokeWidth = 0.85;

    final titleTp = TextPainter(
      text: TextSpan(
        text: 'Metro population',
        style: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.72),
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titleTp.paint(
      canvas,
      Offset(anchorX - titleTp.width / 2, baseY - maxR * 2 - 20),
    );

    for (final v in legendValues.reversed) {
      final r = radiusScale(v);
      final cy = baseY - r;
      canvas
        ..drawCircle(Offset(anchorX, cy), r, fillPaint)
        ..drawCircle(Offset(anchorX, cy), r, circlePaint)
        ..drawLine(
          Offset(anchorX, baseY - 2 * r),
          Offset(anchorX + maxR + 12, baseY - 2 * r),
          linePaint,
        );

      final label = _shortFmt(v).replaceAll('.0', '');
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.75),
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(anchorX + maxR + 16, baseY - 2 * r - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BubbleMapPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      maxRadius != oldDelegate.maxRadius ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
