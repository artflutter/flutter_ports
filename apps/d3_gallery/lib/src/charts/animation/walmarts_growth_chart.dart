// Original code, not ported from D3: Walmart's growth (@d3/walmarts-growth).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

const double _startYear = 1962.5; // July 1962 — Rogers, AR (Store #1)
const double _endYear = 2006.1;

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

const List<d3g.GeoPosition> _hawaiiRing = <d3g.GeoPosition>[
  (-158.3, 21.6),
  (-155.8, 20.6),
  (-154.8, 19.5),
  (-155.7, 18.9),
  (-158.2, 21.2),
  (-158.3, 21.6),
];

const d3g.GeoMultiPolygon _usLand = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    <List<d3g.GeoPosition>>[_lower48Ring],
    <List<d3g.GeoPosition>>[_alaskaRing],
    <List<d3g.GeoPosition>>[_hawaiiRing],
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

final class const _Hub({
  required final double lon,
  required final double lat,
  required final double firstYear,
  required final int count,
  required final double spreadLon,
  required final double spreadLat,
});

/// Historical regional expansion hubs radiating outward from Rogers, AR (1962).
const List<_Hub> _expansionHubs = <_Hub>[
  // 1962–1972: Ozarks & South-Central birth
  _Hub(
    lon: -94.1,
    lat: 36.3,
    firstYear: 1962.5,
    count: 48,
    spreadLon: 2.1,
    spreadLat: 1.5,
  ),
  _Hub(
    lon: -92.3,
    lat: 34.7,
    firstYear: 1964.2,
    count: 46,
    spreadLon: 2.2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -93.3,
    lat: 37.2,
    firstYear: 1968,
    count: 54,
    spreadLon: 2.6,
    spreadLat: 1.7,
  ),
  _Hub(
    lon: -95.9,
    lat: 36.1,
    firstYear: 1968.5,
    count: 58,
    spreadLon: 2.5,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -91.2,
    lat: 30.5,
    firstYear: 1970.2,
    count: 52,
    spreadLon: 2.2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -97.3,
    lat: 37.7,
    firstYear: 1971.4,
    count: 42,
    spreadLon: 2.8,
    spreadLat: 1.4,
  ),
  // 1972–1982: Mid-South, Texas & Heartland
  _Hub(
    lon: -90,
    lat: 35.1,
    firstYear: 1972.3,
    count: 64,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -90.2,
    lat: 38.6,
    firstYear: 1973.1,
    count: 62,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -96.8,
    lat: 32.8,
    firstYear: 1975,
    count: 92,
    spreadLon: 2.8,
    spreadLat: 2,
  ),
  _Hub(
    lon: -95.4,
    lat: 29.8,
    firstYear: 1976.8,
    count: 84,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -98.5,
    lat: 29.4,
    firstYear: 1978.4,
    count: 66,
    spreadLon: 2.6,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -86.8,
    lat: 36.2,
    firstYear: 1977,
    count: 68,
    spreadLon: 2.4,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -86.8,
    lat: 33.5,
    firstYear: 1978.5,
    count: 58,
    spreadLon: 2,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -89.6,
    lat: 32.3,
    firstYear: 1977.6,
    count: 44,
    spreadLon: 1.7,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -85.8,
    lat: 38.2,
    firstYear: 1979.2,
    count: 54,
    spreadLon: 2.3,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -93.6,
    lat: 41.6,
    firstYear: 1980.4,
    count: 48,
    spreadLon: 2.6,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -96,
    lat: 41.3,
    firstYear: 1981,
    count: 36,
    spreadLon: 2.8,
    spreadLat: 1.3,
  ),
  // 1981–1988: Southeast, Midwest & Mountain West
  _Hub(
    lon: -84.4,
    lat: 33.7,
    firstYear: 1981.3,
    count: 82,
    spreadLon: 2.2,
    spreadLat: 1.9,
  ),
  _Hub(
    lon: -82.5,
    lat: 28,
    firstYear: 1982.5,
    count: 74,
    spreadLon: 1.6,
    spreadLat: 2.2,
  ),
  _Hub(
    lon: -81.7,
    lat: 30.3,
    firstYear: 1983,
    count: 54,
    spreadLon: 1.8,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -80.8,
    lat: 35.2,
    firstYear: 1983.8,
    count: 78,
    spreadLon: 2.6,
    spreadLat: 1.5,
  ),
  _Hub(
    lon: -81,
    lat: 34,
    firstYear: 1983.2,
    count: 46,
    spreadLon: 1.7,
    spreadLat: 1.2,
  ),
  _Hub(
    lon: -86.1,
    lat: 39.8,
    firstYear: 1984.1,
    count: 66,
    spreadLon: 2.1,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -88.4,
    lat: 40.5,
    firstYear: 1984.4,
    count: 72,
    spreadLon: 2.2,
    spreadLat: 1.9,
  ),
  _Hub(
    lon: -83,
    lat: 40,
    firstYear: 1985.2,
    count: 84,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -78.6,
    lat: 37.5,
    firstYear: 1985.8,
    count: 64,
    spreadLon: 2.2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -105,
    lat: 39.7,
    firstYear: 1986.2,
    count: 46,
    spreadLon: 2.6,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -106.6,
    lat: 35.1,
    firstYear: 1985.5,
    count: 32,
    spreadLon: 2.4,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -112.1,
    lat: 33.4,
    firstYear: 1986.9,
    count: 52,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -89.4,
    lat: 43.8,
    firstYear: 1987.2,
    count: 48,
    spreadLon: 2.2,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -93.3,
    lat: 44.9,
    firstYear: 1987.8,
    count: 46,
    spreadLon: 2.4,
    spreadLat: 1.8,
  ),
  // 1989–1996: Coast-to-Coast (West Coast, Northeast, Great Lakes, AK & HI)
  _Hub(
    lon: -118.2,
    lat: 34.2,
    firstYear: 1990.1,
    count: 76,
    spreadLon: 2.4,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -121.5,
    lat: 38.2,
    firstYear: 1990.6,
    count: 64,
    spreadLon: 2,
    spreadLat: 2.2,
  ),
  _Hub(
    lon: -115.2,
    lat: 36.2,
    firstYear: 1990.4,
    count: 24,
    spreadLon: 1.8,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -111.9,
    lat: 40.7,
    firstYear: 1990.8,
    count: 28,
    spreadLon: 1.6,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -122.3,
    lat: 47.2,
    firstYear: 1991.3,
    count: 42,
    spreadLon: 2.4,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -122.6,
    lat: 45.2,
    firstYear: 1991.5,
    count: 28,
    spreadLon: 2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -116.2,
    lat: 43.6,
    firstYear: 1991.2,
    count: 18,
    spreadLon: 2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -110.4,
    lat: 46.8,
    firstYear: 1991.6,
    count: 16,
    spreadLon: 3.2,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -84.2,
    lat: 42.9,
    firstYear: 1990.5,
    count: 62,
    spreadLon: 2,
    spreadLat: 1.8,
  ),
  _Hub(
    lon: -77.6,
    lat: 40.5,
    firstYear: 1990.8,
    count: 76,
    spreadLon: 2.6,
    spreadLat: 1.3,
  ),
  _Hub(
    lon: -75.5,
    lat: 42.8,
    firstYear: 1991.6,
    count: 68,
    spreadLon: 2.6,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -74.6,
    lat: 40.4,
    firstYear: 1992.2,
    count: 52,
    spreadLon: 1.4,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -71.8,
    lat: 42.4,
    firstYear: 1992.6,
    count: 48,
    spreadLon: 1.6,
    spreadLat: 1.4,
  ),
  _Hub(
    lon: -69.5,
    lat: 44.6,
    firstYear: 1993.1,
    count: 20,
    spreadLon: 1.4,
    spreadLat: 1.3,
  ),
  _Hub(
    lon: -100.8,
    lat: 46.8,
    firstYear: 1991.4,
    count: 18,
    spreadLon: 2.6,
    spreadLat: 1.6,
  ),
  _Hub(
    lon: -149.9,
    lat: 61.5,
    firstYear: 1994.2,
    count: 10,
    spreadLon: 3,
    spreadLat: 2.2,
  ),
  _Hub(
    lon: -157.8,
    lat: 21.3,
    firstYear: 1994.5,
    count: 8,
    spreadLon: 1.1,
    spreadLat: 0.9,
  ),
];

final class const _Store({
  required final double lon,
  required final double lat,
  required final double year,
});

final List<_Store> _stores = _generateStores();

List<_Store> _generateStores() {
  final rng = math.Random(19620702);
  final list = <_Store>[
    // Store #1: Rogers, Arkansas — July 2, 1962.
    const _Store(lon: -94.1185, lat: 36.3320, year: 1962.5),
  ];

  for (final hub in _expansionHubs) {
    for (var i = 0; i < hub.count; i++) {
      // Box-Muller approximate Gaussian scatter clipped inside US landmass.
      final u1 = math.max(1e-6, rng.nextDouble());
      final u2 = rng.nextDouble();
      final z0 = math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
      final z1 = math.sqrt(-2 * math.log(u1)) * math.sin(2 * math.pi * u2);

      final lon = hub.lon + (z0 * 0.42).clamp(-1.1, 1.1) * hub.spreadLon;
      final lat = hub.lat + (z1 * 0.42).clamp(-1.1, 1.1) * hub.spreadLat;

      final planar = _planarInside(lon, lat);
      if (!(planar ?? d3g.geoContains(_usLand, (lon, lat)))) continue;

      final span = math.max<double>(2, _endYear - hub.firstYear);
      // Skew earlier openings slightly toward hub.firstYear with continued
      // national fill-in through 2006.
      final frac = math.pow(rng.nextDouble(), 1.25).toDouble();
      final year = (hub.firstYear + frac * span).clamp(_startYear, _endYear);
      list.add(_Store(lon: lon, lat: lat, year: year));
    }
  }

  list.sort((a, b) => a.year.compareTo(b.year));
  return list;
}

/// The rings of [_usLand] as flat `x0, y0, x1, y1, ...` coordinate lists, each
/// followed by its bounding box in [_landRingBoxes].
final List<Float64List> _landRingCoords = <Float64List>[
  for (final ring in <List<d3g.GeoPosition>>[
    _lower48Ring,
    _alaskaRing,
    _hawaiiRing,
  ])
    Float64List.fromList(<double>[
      for (final (x, y) in ring) ...<double>[x, y],
    ]),
];

final List<Rect> _landRingBoxes = <Rect>[
  for (final c in _landRingCoords) _ringBox(c),
];

Rect _ringBox(Float64List c) {
  var x0 = c[0];
  var y0 = c[1];
  var x1 = x0;
  var y1 = y0;
  for (var i = 2; i < c.length; i += 2) {
    x0 = math.min(x0, c[i]);
    x1 = math.max(x1, c[i]);
    y0 = math.min(y0, c[i + 1]);
    y1 = math.max(y1, c[i + 1]);
  }
  return Rect.fromLTRB(x0, y0, x1, y1);
}

/// Fast planar point-in-polygon test on longitude/latitude for the store
/// scatter.
///
/// The great-circle edges of [_usLand] stay within ~0.1° of the straight
/// lon/lat segments, so a point more than 0.3° from every edge has the same
/// answer as the spherical `geoContains`. Returns `null` for a point near an
/// edge; the caller then runs the exact spherical test.
bool? _planarInside(double lon, double lat) {
  const margin = 0.3;
  const margin2 = margin * margin;
  var inside = false;
  for (var r = 0; r < _landRingCoords.length; r++) {
    // A point outside the box of a ring (plus the margin) is outside the ring
    // and far from its edges: the ring cannot change the answer.
    final box = _landRingBoxes[r];
    if (lon < box.left - margin ||
        lon > box.right + margin ||
        lat < box.top - margin ||
        lat > box.bottom + margin) {
      continue;
    }
    final c = _landRingCoords[r];
    final n = c.length;
    for (var i = 0, j = n - 2; i < n; j = i, i += 2) {
      final xi = c[i];
      final yi = c[i + 1];
      final xj = c[j];
      final yj = c[j + 1];
      final dx = xj - xi;
      final dy = yj - yi;
      // Distance to the edge, only when the point is near the edge's box.
      if (lon > math.min(xi, xj) - margin &&
          lon < math.max(xi, xj) + margin &&
          lat > math.min(yi, yj) - margin &&
          lat < math.max(yi, yj) + margin) {
        final len2 = dx * dx + dy * dy;
        var t = len2 == 0 ? 0.0 : ((lon - xi) * dx + (lat - yi) * dy) / len2;
        if (t < 0) t = 0;
        if (t > 1) t = 1;
        final ex = xi + t * dx - lon;
        final ey = yi + t * dy - lat;
        if (ex * ex + ey * ey < margin2) return null;
      }
      if ((yi > lat) != (yj > lat) && lon < dx * (lat - yi) / dy + xi) {
        inside = !inside;
      }
    }
  }
  return inside;
}

/// Projected map geometry for one canvas size, computed once per size: the
/// projection fit, the land and border paths, and the screen position of each
/// store (`NaN` when the projection rejects it).
final class _WalmartGeometry({
  required final Path landPath,
  required final Path bordersPath,
  required final Float32List storeXy,
  required final Offset? origin,
});

final Map<(Size, bool), _WalmartGeometry> _geometryCache =
    <(Size, bool), _WalmartGeometry>{};

_WalmartGeometry _geometryFor(Size size, {required bool compact}) {
  final key = (size, compact);
  final cached = _geometryCache[key];
  if (cached != null) return cached;
  if (_geometryCache.length > 8) _geometryCache.clear();

  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  final proj = d3g.geoAlbersUsa()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usLand);
  final path = d3g.geoPath(proj);

  final xy = Float32List(_stores.length * 2);
  for (var i = 0; i < _stores.length; i++) {
    final s = _stores[i];
    final pt = proj((s.lon, s.lat));
    xy[i * 2] = pt?.$1 ?? double.nan;
    xy[i * 2 + 1] = pt?.$2 ?? double.nan;
  }
  final origin = proj((-94.1185, 36.3320));

  return _geometryCache[key] = _WalmartGeometry(
    landPath: path.toUiPath(_usLand),
    bordersPath: path.toUiPath(_usInteriorBorders),
    storeXy: xy,
    origin: origin == null ? null : Offset(origin.$1, origin.$2),
  );
}

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatYearMonth(double year) {
  final y = year.floor();
  final m = ((year - y) * 12).floor().clamp(0, 11);
  return '${_months[m]} $y';
}

enum _PlaybackSpeed(final String label, final double multiplier) {
  half('0.5×', 0.5),
  normal('1×', 1),
  fast('2×', 2),
  turbo('4×', 4),
}

/// Live miniature thumbnail for the Walmart's growth gallery card.
class const WalmartsGrowthThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WalmartsGrowthThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _WalmartsGrowthPainter(
        currentYear: 1991.5,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Animated chronological map of Walmart's US expansion from 1962 to 2006
/// (`@d3/walmarts-growth`).
class const WalmartsGrowthPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WalmartsGrowthPage].
  this;

  @override
  State<WalmartsGrowthPage> createState() => _WalmartsGrowthPageState();
}

class _WalmartsGrowthPageState()
    extends State<WalmartsGrowthPage>
    with SingleTickerProviderStateMixin {
  static const int _baseDurationMs = 16000;
  static final d3fmt.NumberFormat _countFmt = d3fmt.format(',.0f');

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _baseDurationMs),
  )..addListener(_onTick);

  final ValueNotifier<double> _year = ValueNotifier<double>(_startYear);
  _PlaybackSpeed _speed = _PlaybackSpeed.normal;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onTick() {
    _year.value = _startYear + _controller.value * (_endYear - _startYear);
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

  void _setSpeed(_PlaybackSpeed speed) {
    final current = _controller.value;
    _controller.duration = Duration(
      milliseconds: (_baseDurationMs / speed.multiplier).round(),
    );
    setState(() => _speed = speed);
    if (_playing) {
      _controller
        ..value = current
        ..forward();
    }
  }

  int _openedCount(double year) {
    var lo = 0;
    var hi = _stores.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (_stores[mid].year <= year) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _year.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 8,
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
          for (final s in _PlaybackSpeed.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _speed == s,
              onSelected: (_) => _setSpeed(s),
            ),
          ValueListenableBuilder<double>(
            valueListenable: _year,
            builder: (context, year, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 170,
                  child: Slider(
                    value: year.clamp(_startYear, _endYear),
                    min: _startYear,
                    max: _endYear,
                    onChanged: (v) {
                      _controller.stop();
                      if (_playing) setState(() => _playing = false);
                      _controller.value =
                          (v - _startYear) / (_endYear - _startYear);
                      _year.value = v;
                    },
                  ),
                ),
                SizedBox(
                  width: 68,
                  child: Text(
                    _formatYearMonth(year),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<double>(
        valueListenable: _year,
        builder: (context, year, _) {
          final opened = _openedCount(year);
          return Text(
            'Date: ${_formatYearMonth(year)} · '
            'Stores opened: ${_countFmt(opened.toDouble())} / '
            '${_countFmt(_stores.length.toDouble())} · '
            'Origin: Rogers, AR (Jul 1962)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: ValueListenableBuilder<double>(
        valueListenable: _year,
        builder: (context, year, _) {
          final opened = _openedCount(year);
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _WalmartsGrowthPainter(
                  currentYear: year,
                  colorScheme: scheme,
                  compact: false,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
              Positioned(
                right: 18,
                bottom: 14,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatYearMonth(year),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_countFmt(opened.toDouble())} stores',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontFamily: 'monospace',
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, geoContains) '
          'and flutter_d3_format_port. Store openings expand chronologically '
          'from Rogers, Arkansas (1962) across all 50 states through 2006.',
    );
  }
}

class _WalmartsGrowthPainter({
  required final double currentYear,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final geometry = _geometryFor(size, compact: compact);
    final dark = colorScheme.brightness == Brightness.dark;

    final landFill = dark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final borderColor = dark
        ? const Color(0xFF334155)
        : const Color(0xFFFFFFFF);
    final landPath = geometry.landPath;

    // The thumbnail strokes are hairlines (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    canvas
      ..drawPath(landPath, Paint()..color = landFill)
      ..drawPath(
        geometry.bordersPath,
        Paint()
          ..color = borderColor.withValues(
            alpha: compact
                ? (0.7 * 0.5 * devicePixelRatio).clamp(0.0, 1.0)
                : 0.7,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 0.8,
      )
      ..drawPath(
        landPath,
        Paint()
          ..color = colorScheme.outline.withValues(
            alpha: compact
                ? (0.45 * 0.6 * devicePixelRatio).clamp(0.0, 1.0)
                : 0.45,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.0,
      );

    final settledColor = dark
        ? const Color(0xFF93C5FD).withValues(alpha: 0.72)
        : const Color(0xFF1E3A8A).withValues(alpha: 0.62);
    final freshColor = dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);

    const rippleWindow = 1.15;
    final baseR = compact ? 1.15 : 2.1;
    final xy = geometry.storeXy;

    if (compact) {
      _paintCompactStores(
        canvas,
        xy,
        baseR: baseR,
        rippleWindow: rippleWindow,
        settledColor: settledColor,
        freshColor: freshColor,
      );
    } else {
      final dotPaint = Paint()..style = PaintingStyle.fill;
      final ripplePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (var i = 0; i < _stores.length; i++) {
        final s = _stores[i];
        if (s.year > currentYear) break;
        final x = xy[i * 2];
        if (x.isNaN) continue;
        final offset = Offset(x, xy[i * 2 + 1]);
        final age = currentYear - s.year;

        if (age < rippleWindow) {
          final frac = (age / rippleWindow).clamp(0.0, 1.0);
          final ringR = 3.5 + frac * 14.0;
          ripplePaint.color = freshColor.withValues(alpha: (1 - frac) * 0.85);
          canvas.drawCircle(offset, ringR, ripplePaint);
          dotPaint.color = freshColor;
          canvas.drawCircle(offset, baseR * 1.25, dotPaint);
        } else {
          dotPaint.color = settledColor;
          canvas.drawCircle(offset, baseR, dotPaint);
        }
      }
    }

    // Highlight Store #1 in Rogers, AR once opened.
    final o = geometry.origin;
    if (currentYear >= _startYear && o != null) {
      canvas
        ..drawCircle(o, compact ? 2.2 : 4.0, Paint()..color = Colors.white)
        ..drawCircle(
          o,
          compact ? 1.4 : 2.6,
          Paint()..color = const Color(0xFFF59E0B),
        );
    }
  }

  /// Thumbnail dots: the settled dots as one oval path; the few fresh stores
  /// draw their ripple ring and dot one by one, over the settled dots.
  void _paintCompactStores(
    Canvas canvas,
    Float32List xy, {
    required double baseR,
    required double rippleWindow,
    required Color settledColor,
    required Color freshColor,
  }) {
    // The stores open in year order: every settled store comes before the
    // first fresh one.
    final settled = Path();
    var settledDrawn = false;
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final ripplePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;
    for (var i = 0; i < _stores.length; i++) {
      final s = _stores[i];
      if (s.year > currentYear) break;
      final x = xy[i * 2];
      if (x.isNaN) continue;
      final offset = Offset(x, xy[i * 2 + 1]);
      final age = currentYear - s.year;
      if (age < rippleWindow) {
        if (!settledDrawn) {
          settledDrawn = true;
          canvas.drawPath(settled, Paint()..color = settledColor);
        }
        final frac = (age / rippleWindow).clamp(0.0, 1.0);
        final ringR = 2.2 + frac * 6.0;
        ripplePaint.color = freshColor.withValues(
          alpha: ((1 - frac) * 0.85 * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
        );
        canvas.drawCircle(offset, ringR, ripplePaint);
        dotPaint.color = freshColor;
        canvas.drawCircle(offset, baseR * 1.25, dotPaint);
      } else {
        settled.addOval(Rect.fromCircle(center: offset, radius: baseR));
      }
    }
    if (!settledDrawn) {
      canvas.drawPath(settled, Paint()..color = settledColor);
    }
  }

  @override
  bool shouldRepaint(covariant _WalmartsGrowthPainter oldDelegate) =>
      currentYear != oldDelegate.currentYear ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
