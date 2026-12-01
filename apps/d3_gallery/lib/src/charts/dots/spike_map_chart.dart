// Original code, not ported from D3: Spike map example (@d3/spike-map/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _SpikeLocation({
  required final String name,
  required final String state,
  required final double lon,
  required final double lat,
  required final double population,
});

enum _SpikeProjectionMode(final String label) {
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

const d3g.GeoMultiLineString _usInteriorBorders = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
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
    <d3g.GeoPosition>[(-104.0, 45.9), (-96.5, 45.9)],
    <d3g.GeoPosition>[(-104.0, 43.0), (-96.4, 43.0)],
    <d3g.GeoPosition>[(-102.0, 40.0), (-95.3, 40.0)],
    <d3g.GeoPosition>[(-102.0, 37.0), (-94.6, 37.0)],
    <d3g.GeoPosition>[(-100.0, 36.5), (-100.0, 34.5), (-94.4, 33.6)],
    <d3g.GeoPosition>[(-96.5, 49.0), (-96.5, 43.5), (-91.2, 43.5)],
    <d3g.GeoPosition>[(-95.8, 40.6), (-91.4, 40.6)],
    <d3g.GeoPosition>[(-94.6, 37.0), (-94.4, 33.0), (-94.0, 29.7)],
    <d3g.GeoPosition>[(-94.4, 33.0), (-91.0, 33.0)],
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

/// U.S. population centers (major metros and populous counties), ordered
/// north-to-south for clean painter's layering of upward spikes.
const List<_SpikeLocation> _locations = <_SpikeLocation>[
  _SpikeLocation(
    name: 'Anchorage',
    state: 'AK',
    lon: -149.90,
    lat: 61.22,
    population: 401314,
  ),
  _SpikeLocation(
    name: 'Seattle',
    state: 'WA',
    lon: -122.33,
    lat: 47.61,
    population: 4044837,
  ),
  _SpikeLocation(
    name: 'Spokane',
    state: 'WA',
    lon: -117.43,
    lat: 47.66,
    population: 600292,
  ),
  _SpikeLocation(
    name: 'Fargo',
    state: 'ND',
    lon: -96.79,
    lat: 46.88,
    population: 262620,
  ),
  _SpikeLocation(
    name: 'Billings',
    state: 'MT',
    lon: -108.50,
    lat: 45.78,
    population: 191685,
  ),
  _SpikeLocation(
    name: 'Portland',
    state: 'OR',
    lon: -122.68,
    lat: 45.52,
    population: 2508050,
  ),
  _SpikeLocation(
    name: 'Minneapolis',
    state: 'MN',
    lon: -93.27,
    lat: 44.98,
    population: 3712020,
  ),
  _SpikeLocation(
    name: 'Portland',
    state: 'ME',
    lon: -70.26,
    lat: 43.66,
    population: 562560,
  ),
  _SpikeLocation(
    name: 'Boise',
    state: 'ID',
    lon: -116.20,
    lat: 43.62,
    population: 824657,
  ),
  _SpikeLocation(
    name: 'Sioux Falls',
    state: 'SD',
    lon: -96.73,
    lat: 43.55,
    population: 294895,
  ),
  _SpikeLocation(
    name: 'Rochester',
    state: 'NY',
    lon: -77.61,
    lat: 43.16,
    population: 1052087,
  ),
  _SpikeLocation(
    name: 'Milwaukee',
    state: 'WI',
    lon: -87.91,
    lat: 43.04,
    population: 1560424,
  ),
  _SpikeLocation(
    name: 'Buffalo',
    state: 'NY',
    lon: -78.88,
    lat: 42.89,
    population: 1155604,
  ),
  _SpikeLocation(
    name: 'Grand Rapids',
    state: 'MI',
    lon: -85.67,
    lat: 42.96,
    population: 1096116,
  ),
  _SpikeLocation(
    name: 'Albany',
    state: 'NY',
    lon: -73.76,
    lat: 42.65,
    population: 904682,
  ),
  _SpikeLocation(
    name: 'Boston',
    state: 'MA',
    lon: -71.06,
    lat: 42.36,
    population: 4919179,
  ),
  _SpikeLocation(
    name: 'Detroit',
    state: 'MI',
    lon: -83.05,
    lat: 42.33,
    population: 4342304,
  ),
  _SpikeLocation(
    name: 'Chicago',
    state: 'IL',
    lon: -87.63,
    lat: 41.88,
    population: 9262825,
  ),
  _SpikeLocation(
    name: 'Providence',
    state: 'RI',
    lon: -71.41,
    lat: 41.82,
    population: 1677803,
  ),
  _SpikeLocation(
    name: 'Hartford',
    state: 'CT',
    lon: -72.68,
    lat: 41.76,
    population: 1221725,
  ),
  _SpikeLocation(
    name: 'Des Moines',
    state: 'IA',
    lon: -93.62,
    lat: 41.59,
    population: 737164,
  ),
  _SpikeLocation(
    name: 'Cleveland',
    state: 'OH',
    lon: -81.69,
    lat: 41.50,
    population: 2158932,
  ),
  _SpikeLocation(
    name: 'Omaha',
    state: 'NE',
    lon: -95.93,
    lat: 41.26,
    population: 983969,
  ),
  _SpikeLocation(
    name: 'Salt Lake City',
    state: 'UT',
    lon: -111.89,
    lat: 40.76,
    population: 1267864,
  ),
  _SpikeLocation(
    name: 'New York',
    state: 'NY',
    lon: -74.01,
    lat: 40.71,
    population: 19571216,
  ),
  _SpikeLocation(
    name: 'Pittsburgh',
    state: 'PA',
    lon: -80,
    lat: 40.44,
    population: 2422725,
  ),
  _SpikeLocation(
    name: 'Columbus',
    state: 'OH',
    lon: -83,
    lat: 39.96,
    population: 2180271,
  ),
  _SpikeLocation(
    name: 'Philadelphia',
    state: 'PA',
    lon: -75.17,
    lat: 39.95,
    population: 6246160,
  ),
  _SpikeLocation(
    name: 'Indianapolis',
    state: 'IN',
    lon: -86.16,
    lat: 39.77,
    population: 2138468,
  ),
  _SpikeLocation(
    name: 'Denver',
    state: 'CO',
    lon: -104.99,
    lat: 39.74,
    population: 3005131,
  ),
  _SpikeLocation(
    name: 'Reno',
    state: 'NV',
    lon: -119.81,
    lat: 39.53,
    population: 506660,
  ),
  _SpikeLocation(
    name: 'Baltimore',
    state: 'MD',
    lon: -76.61,
    lat: 39.29,
    population: 2834316,
  ),
  _SpikeLocation(
    name: 'Cincinnati',
    state: 'OH',
    lon: -84.51,
    lat: 39.10,
    population: 2271479,
  ),
  _SpikeLocation(
    name: 'Kansas City',
    state: 'MO',
    lon: -94.58,
    lat: 39.10,
    population: 2221343,
  ),
  _SpikeLocation(
    name: 'Washington, D.C.',
    state: 'DC',
    lon: -77.04,
    lat: 38.91,
    population: 6304975,
  ),
  _SpikeLocation(
    name: 'St. Louis',
    state: 'MO',
    lon: -90.20,
    lat: 38.63,
    population: 2796999,
  ),
  _SpikeLocation(
    name: 'Sacramento',
    state: 'CA',
    lon: -121.49,
    lat: 38.58,
    population: 2420608,
  ),
  _SpikeLocation(
    name: 'Louisville',
    state: 'KY',
    lon: -85.76,
    lat: 38.25,
    population: 1365557,
  ),
  _SpikeLocation(
    name: 'San Francisco',
    state: 'CA',
    lon: -122.42,
    lat: 37.77,
    population: 4566961,
  ),
  _SpikeLocation(
    name: 'Wichita',
    state: 'KS',
    lon: -97.34,
    lat: 37.69,
    population: 652939,
  ),
  _SpikeLocation(
    name: 'Richmond',
    state: 'VA',
    lon: -77.44,
    lat: 37.54,
    population: 1349732,
  ),
  _SpikeLocation(
    name: 'San Jose',
    state: 'CA',
    lon: -121.89,
    lat: 37.34,
    population: 1945767,
  ),
  _SpikeLocation(
    name: 'Virginia Beach',
    state: 'VA',
    lon: -75.98,
    lat: 36.85,
    population: 1787169,
  ),
  _SpikeLocation(
    name: 'Fresno',
    state: 'CA',
    lon: -119.79,
    lat: 36.74,
    population: 1017162,
  ),
  _SpikeLocation(
    name: 'Las Vegas',
    state: 'NV',
    lon: -115.14,
    lat: 36.17,
    population: 2336573,
  ),
  _SpikeLocation(
    name: 'Nashville',
    state: 'TN',
    lon: -86.78,
    lat: 36.16,
    population: 2102573,
  ),
  _SpikeLocation(
    name: 'Tulsa',
    state: 'OK',
    lon: -95.99,
    lat: 36.15,
    population: 1044757,
  ),
  _SpikeLocation(
    name: 'Raleigh',
    state: 'NC',
    lon: -78.64,
    lat: 35.78,
    population: 1509231,
  ),
  _SpikeLocation(
    name: 'Oklahoma City',
    state: 'OK',
    lon: -97.52,
    lat: 35.47,
    population: 1477926,
  ),
  _SpikeLocation(
    name: 'Charlotte',
    state: 'NC',
    lon: -80.84,
    lat: 35.23,
    population: 2805115,
  ),
  _SpikeLocation(
    name: 'Memphis',
    state: 'TN',
    lon: -90.05,
    lat: 35.15,
    population: 1335674,
  ),
  _SpikeLocation(
    name: 'Albuquerque',
    state: 'NM',
    lon: -106.65,
    lat: 35.08,
    population: 922296,
  ),
  _SpikeLocation(
    name: 'Little Rock',
    state: 'AR',
    lon: -92.29,
    lat: 34.75,
    population: 764045,
  ),
  _SpikeLocation(
    name: 'Los Angeles',
    state: 'CA',
    lon: -118.24,
    lat: 34.05,
    population: 12799100,
  ),
  _SpikeLocation(
    name: 'Riverside',
    state: 'CA',
    lon: -117.40,
    lat: 33.95,
    population: 4688053,
  ),
  _SpikeLocation(
    name: 'Atlanta',
    state: 'GA',
    lon: -84.39,
    lat: 33.75,
    population: 6307261,
  ),
  _SpikeLocation(
    name: 'Birmingham',
    state: 'AL',
    lon: -86.80,
    lat: 33.52,
    population: 1184290,
  ),
  _SpikeLocation(
    name: 'Phoenix',
    state: 'AZ',
    lon: -112.07,
    lat: 33.45,
    population: 5070110,
  ),
  _SpikeLocation(
    name: 'Charleston',
    state: 'SC',
    lon: -79.93,
    lat: 32.78,
    population: 849417,
  ),
  _SpikeLocation(
    name: 'Dallas–Fort Worth',
    state: 'TX',
    lon: -96.80,
    lat: 32.78,
    population: 8100037,
  ),
  _SpikeLocation(
    name: 'San Diego',
    state: 'CA',
    lon: -117.16,
    lat: 32.72,
    population: 3269973,
  ),
  _SpikeLocation(
    name: 'Tucson',
    state: 'AZ',
    lon: -110.97,
    lat: 32.22,
    population: 1063162,
  ),
  _SpikeLocation(
    name: 'El Paso',
    state: 'TX',
    lon: -106.49,
    lat: 31.76,
    population: 873331,
  ),
  _SpikeLocation(
    name: 'Jacksonville',
    state: 'FL',
    lon: -81.66,
    lat: 30.33,
    population: 1713240,
  ),
  _SpikeLocation(
    name: 'Austin',
    state: 'TX',
    lon: -97.74,
    lat: 30.27,
    population: 2473275,
  ),
  _SpikeLocation(
    name: 'New Orleans',
    state: 'LA',
    lon: -90.07,
    lat: 29.95,
    population: 963212,
  ),
  _SpikeLocation(
    name: 'Houston',
    state: 'TX',
    lon: -95.37,
    lat: 29.76,
    population: 7510253,
  ),
  _SpikeLocation(
    name: 'San Antonio',
    state: 'TX',
    lon: -98.49,
    lat: 29.42,
    population: 2703999,
  ),
  _SpikeLocation(
    name: 'Orlando',
    state: 'FL',
    lon: -81.38,
    lat: 28.54,
    population: 2817933,
  ),
  _SpikeLocation(
    name: 'Tampa',
    state: 'FL',
    lon: -82.46,
    lat: 27.95,
    population: 3342963,
  ),
  _SpikeLocation(
    name: 'Miami',
    state: 'FL',
    lon: -80.19,
    lat: 25.76,
    population: 6183199,
  ),
  _SpikeLocation(
    name: 'Honolulu',
    state: 'HI',
    lon: -157.86,
    lat: 21.31,
    population: 989408,
  ),
];

const double _maxPopulation = 20000000;

d3g.GeoProjector _buildSpikeProjection(
  _SpikeProjectionMode mode,
  Size size, {
  required double padTop,
  required double padSide,
  required double padBottom,
}) {
  final w = math.max<double>(40, size.width - padSide * 2);
  final h = math.max<double>(40, size.height - padTop - padBottom);
  if (mode == _SpikeProjectionMode.albersUsa) {
    return d3g.geoAlbersUsa()
      ..fitExtent(((padSide, padTop), (padSide + w, padTop + h)), _usFullLand);
  }
  return d3g.geoAlbers()
    ..fitExtent(((padSide, padTop), (padSide + w, padTop + h)), _usLower48Land);
}

/// The projected land, interior borders and spike bases of one map layout.
final class const _SpikeGeometry(
  final Path land,
  final Path borders,
  final List<Offset?> bases,
);

final Map<(_SpikeProjectionMode, Size, bool), _SpikeGeometry> _geometryCache =
    {};

/// The projected geometry of [mode] at [size], computed once per layout.
_SpikeGeometry _spikeGeometry(
  _SpikeProjectionMode mode,
  Size size, {
  required bool compact,
}) {
  final key = (mode, size, compact);
  final cached = _geometryCache[key];
  if (cached != null) return cached;
  final projection = _buildSpikeProjection(
    mode,
    size,
    padTop: compact ? 18 : 56,
    padSide: compact ? 8 : 24,
    padBottom: compact ? 8 : 20,
  );
  final geoPath = d3g.geoPath(projection);
  final land = mode == _SpikeProjectionMode.albersUsa
      ? _usFullLand
      : _usLower48Land;
  final geometry = _SpikeGeometry(
    geoPath.toUiPath(land),
    geoPath.toUiPath(_usInteriorBorders),
    [
      for (final loc in _locations)
        if (projection((loc.lon, loc.lat)) case (final x, final y))
          Offset(x, y)
        else
          null,
    ],
  );
  if (_geometryCache.length >= 8) _geometryCache.clear();
  return _geometryCache[key] = geometry;
}

Path _spikePath(double x, double y, double height, double baseHalfWidth) =>
    Path()
      ..moveTo(x - baseHalfWidth, y)
      ..lineTo(x, y - height)
      ..lineTo(x + baseHalfWidth, y);

/// Live miniature thumbnail for the Spike map gallery card.
class const SpikeMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SpikeMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SpikeMapPainter(
        mode: _SpikeProjectionMode.albersUsa,
        maxSpikeHeight: 44,
        hoveredIndex: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive U.S. population Spike map (`@d3/spike-map/2`).
class const SpikeMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SpikeMapPage].
  this;

  @override
  State<SpikeMapPage> createState() => _SpikeMapPageState();
}

class _SpikeMapPageState() extends State<SpikeMapPage> {
  _SpikeProjectionMode _mode = _SpikeProjectionMode.albersUsa;
  double _maxSpikeHeight = 140;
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
          for (final mode in _SpikeProjectionMode.values)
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
                'Spike height',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _maxSpikeHeight,
                  min: 60,
                  max: 210,
                  onChanged: (v) => setState(() => _maxSpikeHeight = v),
                ),
              ),
              Text(
                '${_maxSpikeHeight.round()} px',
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
              'Hover or tap any population spike to inspect '
              '(${_locations.length} U.S. metros scaled linearly in height).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final loc = _locations[idx];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${loc.name}, ${loc.state}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Pop. ${_popFmt(loc.population)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${loc.lat.toStringAsFixed(2)}°N, '
                '${(-loc.lon).toStringAsFixed(2)}°W',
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
            final bases = _spikeGeometry(_mode, size, compact: false).bases;
            final heightScale = scaleLinear(
              domain: [0, _maxPopulation],
              range: [0, _maxSpikeHeight],
            );

            int? bestIdx;
            var bestDist = 26.0;
            for (var i = 0; i < _locations.length; i++) {
              final loc = _locations[i];
              if (_mode == _SpikeProjectionMode.albersLower48 &&
                  (loc.state == 'AK' || loc.state == 'HI')) {
                continue;
              }
              final p = bases[i];
              if (p == null) continue;
              final h = math.max<double>(heightScale(loc.population), 4);
              // Distance to the vertical centerline segment of the spike.
              final clampedY = local.dy.clamp(p.dy - h, p.dy);
              final dx = local.dx - p.dx;
              final dy = local.dy - clampedY;
              final dist = math.sqrt(dx * dx + dy * dy);
              if (dist < bestDist) {
                bestDist = dist;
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
                painter: _SpikeMapPainter(
                  mode: _mode,
                  maxSpikeHeight: _maxSpikeHeight,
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
          'GeoPathUi.toUiPath), flutter_d3_scale_port (scaleLinear), and '
          'flutter_d3_format_port (format). Tapered spikes keep dense metro '
          'clusters legible without overlapping circles.',
    );
  }
}

class _SpikeMapPainter({
  required final _SpikeProjectionMode mode,
  required final double maxSpikeHeight,
  required final ValueNotifier<int?>? hoveredIndex,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _popFmt = d3fmt.format(',.0f');
  static final d3fmt.NumberFormat _shortFmt = d3fmt.format('.2s');

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = _spikeGeometry(mode, size, compact: compact);

    final dark = colorScheme.brightness == Brightness.dark;
    final landFill = dark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final landStroke = dark ? const Color(0xFF4B5563) : const Color(0xFFFFFFFF);
    final borderStroke = dark
        ? const Color(0xFF374151)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.75);

    final landPath = geometry.land;
    canvas.drawPath(landPath, Paint()..color = landFill);
    // The thin border and outline separators vanish at thumbnail size.
    if (!compact) {
      canvas
        ..drawPath(
          geometry.borders,
          Paint()
            ..color = borderStroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9,
        )
        ..drawPath(
          landPath,
          Paint()
            ..color = landStroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.15,
        );
    }

    final heightScale = scaleLinear(
      domain: [0, _maxPopulation],
      range: [0, maxSpikeHeight],
    );
    final spikeColor = dark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final baseHalfWidth = compact ? 2.1 : 3.6;

    final hovered = hoveredIndex?.value;
    Offset? hoveredBase;
    double hoveredHeight = 0;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter
      ..strokeWidth = compact ? 0.7 : 1.05;

    // Thumbnail spikes go into one fill path and one stroke path.
    final compactPath = Path();

    for (var i = 0; i < _locations.length; i++) {
      final loc = _locations[i];
      if (mode == _SpikeProjectionMode.albersLower48 &&
          (loc.state == 'AK' || loc.state == 'HI')) {
        continue;
      }
      final base = geometry.bases[i];
      if (base == null) continue;
      final h = math.max<double>(
        heightScale(loc.population),
        compact ? 2 : 3.5,
      );
      if (compact) {
        compactPath
          ..moveTo(base.dx - baseHalfWidth, base.dy)
          ..lineTo(base.dx, base.dy - h)
          ..lineTo(base.dx + baseHalfWidth, base.dy);
        continue;
      }

      if (hovered == i) {
        hoveredBase = base;
        hoveredHeight = h;
        continue;
      }

      final path = _spikePath(base.dx, base.dy, h, baseHalfWidth);
      fillPaint.color = spikeColor.withValues(
        alpha: hovered != null ? 0.16 : 0.30,
      );
      strokePaint.color = spikeColor.withValues(
        alpha: hovered != null ? 0.45 : 0.90,
      );
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);
    }

    if (compact) {
      fillPaint.color = spikeColor.withValues(alpha: 0.30);
      strokePaint.color = spikeColor.withValues(alpha: 0.90);
      canvas
        ..drawPath(compactPath, fillPaint)
        ..drawPath(compactPath, strokePaint);
    } else {
      _paintLegend(canvas, size, heightScale, spikeColor, baseHalfWidth);
    }

    if (!compact && hovered != null && hoveredBase != null) {
      final loc = _locations[hovered];
      final path = _spikePath(
        hoveredBase.dx,
        hoveredBase.dy,
        hoveredHeight,
        baseHalfWidth + 1.2,
      );
      canvas
        ..drawPath(
          path,
          Paint()..color = colorScheme.primary.withValues(alpha: 0.55),
        )
        ..drawPath(
          path,
          Paint()
            ..color = colorScheme.onSurface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        )
        ..drawCircle(hoveredBase, 3.2, Paint()..color = colorScheme.onSurface);

      final tp = TextPainter(
        text: TextSpan(
          text: '${loc.name}, ${loc.state}\n${_popFmt(loc.population)}',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      var lx = hoveredBase.dx + 12;
      var ly = hoveredBase.dy - hoveredHeight - tp.height / 2;
      if (lx + tp.width + 14 > size.width - 8) {
        lx = hoveredBase.dx - tp.width - 16;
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
    ScaleLinear<double> heightScale,
    Color spikeColor,
    double baseHalfWidth,
  ) {
    const legendValues = <double>[2000000, 10000000, 20000000];
    const colSpacing = 36.0;
    final startX = size.width - colSpacing * legendValues.length - 12;
    final baseY = size.height - 26;
    if (startX < 120) return;

    final fillPaint = Paint()..color = spikeColor.withValues(alpha: 0.30);
    final strokePaint = Paint()
      ..color = spikeColor.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;

    for (var i = 0; i < legendValues.length; i++) {
      final v = legendValues[i];
      final cx = startX + i * colSpacing + colSpacing / 2;
      final h = math.min<double>(heightScale(v), baseY - 24);
      final path = _spikePath(cx, baseY, h, baseHalfWidth);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);

      final label = _shortFmt(v).replaceAll('.0', '');
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.72),
            fontSize: 10,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, baseY + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _SpikeMapPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      maxSpikeHeight != oldDelegate.maxSpikeHeight ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact;
}
