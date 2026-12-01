// Original code, not ported from D3: Zoom to bounding box (@d3/zoom-to-bounding-box).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _UsState({
  required final String code,
  required final String name,
  required final String region,
  required final d3g.GeoPolygon geometry,
});

/// Stylized United States polygons (clockwise spherical winding for `d3-geo`),
/// tiled cleanly across the contiguous 48 plus Alaska and Hawaii insets.
const List<_UsState> _usStates = <_UsState>[
  _UsState(
    code: 'WA',
    name: 'Washington',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.7, 48.4),
        (-122.7, 49.0),
        (-117.0, 49.0),
        (-117.0, 46.0),
        (-124.0, 46.2),
        (-124.7, 48.4),
      ],
    ]),
  ),
  _UsState(
    code: 'OR',
    name: 'Oregon',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.0, 46.2),
        (-117.0, 46.0),
        (-117.0, 42.0),
        (-124.5, 42.0),
        (-124.0, 46.2),
      ],
    ]),
  ),
  _UsState(
    code: 'CA',
    name: 'California',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.5, 42.0),
        (-120.0, 42.0),
        (-120.0, 39.0),
        (-114.6, 35.0),
        (-114.7, 32.7),
        (-117.1, 32.5),
        (-118.4, 33.8),
        (-120.6, 34.5),
        (-122.5, 37.8),
        (-124.4, 40.4),
        (-124.5, 42.0),
      ],
    ]),
  ),
  _UsState(
    code: 'ID',
    name: 'Idaho',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-117.0, 49.0),
        (-116.0, 49.0),
        (-114.5, 45.5),
        (-111.0, 44.5),
        (-111.0, 42.0),
        (-117.0, 42.0),
        (-117.0, 49.0),
      ],
    ]),
  ),
  _UsState(
    code: 'NV',
    name: 'Nevada',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-120.0, 42.0),
        (-114.0, 42.0),
        (-114.0, 37.0),
        (-114.6, 35.0),
        (-120.0, 39.0),
        (-120.0, 42.0),
      ],
    ]),
  ),
  _UsState(
    code: 'MT',
    name: 'Montana',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-116.0, 49.0),
        (-104.0, 49.0),
        (-104.0, 45.0),
        (-111.0, 45.0),
        (-111.0, 44.5),
        (-114.5, 45.5),
        (-116.0, 49.0),
      ],
    ]),
  ),
  _UsState(
    code: 'WY',
    name: 'Wyoming',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-111.0, 45.0),
        (-104.0, 45.0),
        (-104.0, 41.0),
        (-111.0, 41.0),
        (-111.0, 45.0),
      ],
    ]),
  ),
  _UsState(
    code: 'UT',
    name: 'Utah',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-114.0, 42.0),
        (-111.0, 42.0),
        (-111.0, 41.0),
        (-109.0, 41.0),
        (-109.0, 37.0),
        (-114.0, 37.0),
        (-114.0, 42.0),
      ],
    ]),
  ),
  _UsState(
    code: 'AZ',
    name: 'Arizona',
    region: 'Southwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-114.0, 37.0),
        (-109.0, 37.0),
        (-109.0, 31.3),
        (-111.1, 31.3),
        (-114.7, 32.7),
        (-114.6, 35.0),
        (-114.0, 37.0),
      ],
    ]),
  ),
  _UsState(
    code: 'CO',
    name: 'Colorado',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-109.0, 41.0),
        (-102.0, 41.0),
        (-102.0, 37.0),
        (-109.0, 37.0),
        (-109.0, 41.0),
      ],
    ]),
  ),
  _UsState(
    code: 'NM',
    name: 'New Mexico',
    region: 'Southwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-109.0, 37.0),
        (-103.0, 37.0),
        (-103.0, 32.0),
        (-106.5, 32.0),
        (-106.5, 31.8),
        (-109.0, 31.3),
        (-109.0, 37.0),
      ],
    ]),
  ),
  _UsState(
    code: 'ND',
    name: 'North Dakota',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 49.0),
        (-96.6, 49.0),
        (-96.6, 45.9),
        (-104.0, 45.9),
        (-104.0, 49.0),
      ],
    ]),
  ),
  _UsState(
    code: 'SD',
    name: 'South Dakota',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 45.9),
        (-96.6, 45.9),
        (-96.4, 43.0),
        (-104.0, 43.0),
        (-104.0, 45.9),
      ],
    ]),
  ),
  _UsState(
    code: 'NE',
    name: 'Nebraska',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 43.0),
        (-96.4, 43.0),
        (-95.3, 40.0),
        (-102.0, 40.0),
        (-102.0, 41.0),
        (-104.0, 41.0),
        (-104.0, 43.0),
      ],
    ]),
  ),
  _UsState(
    code: 'KS',
    name: 'Kansas',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-102.0, 40.0),
        (-95.3, 40.0),
        (-94.6, 37.0),
        (-102.0, 37.0),
        (-102.0, 40.0),
      ],
    ]),
  ),
  _UsState(
    code: 'OK',
    name: 'Oklahoma',
    region: 'Southwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-103.0, 37.0),
        (-94.6, 37.0),
        (-94.4, 33.6),
        (-100.0, 34.5),
        (-100.0, 36.5),
        (-103.0, 36.5),
        (-103.0, 37.0),
      ],
    ]),
  ),
  _UsState(
    code: 'TX',
    name: 'Texas',
    region: 'Southwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-103.0, 36.5),
        (-100.0, 36.5),
        (-100.0, 34.5),
        (-94.4, 33.6),
        (-94.0, 29.7),
        (-95.0, 29.3),
        (-97.2, 27.8),
        (-97.2, 26.0),
        (-99.5, 27.5),
        (-101.0, 29.4),
        (-103.3, 29.0),
        (-104.7, 30.2),
        (-106.5, 31.8),
        (-106.5, 32.0),
        (-103.0, 32.0),
        (-103.0, 36.5),
      ],
    ]),
  ),
  _UsState(
    code: 'MN',
    name: 'Minnesota',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-96.6, 49.0),
        (-95.1, 49.0),
        (-89.5, 48.0),
        (-92.1, 46.8),
        (-91.2, 43.5),
        (-96.5, 43.5),
        (-96.6, 49.0),
      ],
    ]),
  ),
  _UsState(
    code: 'IA',
    name: 'Iowa',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-96.5, 43.5),
        (-91.2, 43.5),
        (-90.4, 42.0),
        (-91.4, 40.6),
        (-95.8, 40.6),
        (-96.4, 43.0),
        (-96.5, 43.5),
      ],
    ]),
  ),
  _UsState(
    code: 'MO',
    name: 'Missouri',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-95.8, 40.6),
        (-91.4, 40.6),
        (-90.1, 38.6),
        (-89.2, 36.5),
        (-94.6, 36.5),
        (-95.3, 40.0),
        (-95.8, 40.6),
      ],
    ]),
  ),
  _UsState(
    code: 'AR',
    name: 'Arkansas',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-94.6, 36.5),
        (-89.8, 36.5),
        (-91.0, 33.0),
        (-94.4, 33.0),
        (-94.6, 36.5),
      ],
    ]),
  ),
  _UsState(
    code: 'LA',
    name: 'Louisiana',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-94.4, 33.0),
        (-91.0, 33.0),
        (-91.0, 31.0),
        (-89.4, 30.2),
        (-89.4, 29.1),
        (-91.2, 29.5),
        (-93.8, 29.7),
        (-94.0, 29.7),
        (-94.4, 33.0),
      ],
    ]),
  ),
  _UsState(
    code: 'WI',
    name: 'Wisconsin',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-92.1, 46.8),
        (-87.5, 45.8),
        (-87.5, 42.5),
        (-90.4, 42.5),
        (-91.2, 43.5),
        (-92.1, 46.8),
      ],
    ]),
  ),
  _UsState(
    code: 'IL',
    name: 'Illinois',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-90.4, 42.5),
        (-87.5, 42.5),
        (-87.5, 38.0),
        (-89.2, 37.0),
        (-90.1, 38.6),
        (-91.4, 40.6),
        (-90.4, 42.5),
      ],
    ]),
  ),
  _UsState(
    code: 'MI',
    name: 'Michigan',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-87.5, 46.4),
        (-84.7, 46.5),
        (-83.5, 45.8),
        (-82.4, 43.0),
        (-83.1, 41.7),
        (-86.8, 41.7),
        (-86.4, 44.8),
        (-87.5, 46.4),
      ],
    ]),
  ),
  _UsState(
    code: 'IN',
    name: 'Indiana',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-87.5, 41.7),
        (-84.8, 41.7),
        (-84.8, 38.7),
        (-87.5, 38.0),
        (-87.5, 41.7),
      ],
    ]),
  ),
  _UsState(
    code: 'OH',
    name: 'Ohio',
    region: 'Midwest',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-84.8, 41.7),
        (-80.5, 42.0),
        (-80.5, 39.7),
        (-82.4, 38.4),
        (-84.8, 38.7),
        (-84.8, 41.7),
      ],
    ]),
  ),
  _UsState(
    code: 'KY',
    name: 'Kentucky',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-89.2, 37.0),
        (-87.5, 38.0),
        (-84.8, 38.7),
        (-82.4, 38.4),
        (-82.0, 36.6),
        (-89.2, 36.6),
        (-89.2, 37.0),
      ],
    ]),
  ),
  _UsState(
    code: 'TN',
    name: 'Tennessee',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-89.8, 36.6),
        (-81.7, 36.6),
        (-83.5, 35.0),
        (-90.1, 35.0),
        (-89.8, 36.6),
      ],
    ]),
  ),
  _UsState(
    code: 'MS',
    name: 'Mississippi',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-90.1, 35.0),
        (-88.2, 35.0),
        (-88.4, 30.2),
        (-89.4, 30.2),
        (-91.0, 31.0),
        (-91.0, 33.0),
        (-90.1, 35.0),
      ],
    ]),
  ),
  _UsState(
    code: 'AL',
    name: 'Alabama',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-88.2, 35.0),
        (-85.6, 35.0),
        (-85.0, 31.0),
        (-87.5, 30.3),
        (-88.4, 30.2),
        (-88.2, 35.0),
      ],
    ]),
  ),
  _UsState(
    code: 'GA',
    name: 'Georgia',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-85.6, 35.0),
        (-83.1, 35.0),
        (-81.2, 32.0),
        (-81.4, 30.7),
        (-85.0, 31.0),
        (-85.6, 35.0),
      ],
    ]),
  ),
  _UsState(
    code: 'FL',
    name: 'Florida',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-87.5, 30.3),
        (-85.0, 31.0),
        (-81.4, 30.7),
        (-80.5, 28.5),
        (-80.1, 25.8),
        (-81.1, 25.1),
        (-82.0, 26.5),
        (-82.7, 27.8),
        (-83.2, 29.3),
        (-84.2, 30.1),
        (-85.6, 30.1),
        (-87.5, 30.3),
      ],
    ]),
  ),
  _UsState(
    code: 'SC',
    name: 'South Carolina',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-83.1, 35.0),
        (-80.8, 35.0),
        (-78.6, 33.9),
        (-79.9, 32.8),
        (-81.2, 32.0),
        (-83.1, 35.0),
      ],
    ]),
  ),
  _UsState(
    code: 'NC',
    name: 'North Carolina',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-83.5, 35.0),
        (-81.7, 36.6),
        (-75.9, 36.6),
        (-75.5, 35.2),
        (-77.9, 33.9),
        (-78.6, 33.9),
        (-80.8, 35.0),
        (-83.5, 35.0),
      ],
    ]),
  ),
  _UsState(
    code: 'VA',
    name: 'Virginia',
    region: 'South',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-82.0, 36.6),
        (-80.5, 39.2),
        (-77.2, 39.0),
        (-75.9, 36.6),
        (-81.7, 36.6),
        (-82.0, 36.6),
      ],
    ]),
  ),
  _UsState(
    code: 'PA',
    name: 'Pennsylvania',
    region: 'Northeast',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-80.5, 42.0),
        (-75.1, 42.0),
        (-74.9, 39.7),
        (-80.5, 39.7),
        (-80.5, 42.0),
      ],
    ]),
  ),
  _UsState(
    code: 'NY',
    name: 'New York',
    region: 'Northeast',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-79.0, 43.2),
        (-76.2, 44.1),
        (-74.8, 45.0),
        (-73.4, 45.0),
        (-73.5, 41.0),
        (-74.9, 41.3),
        (-75.1, 42.0),
        (-79.8, 42.0),
        (-79.0, 43.2),
      ],
    ]),
  ),
  _UsState(
    code: 'NE-E',
    name: 'New England',
    region: 'Northeast',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-73.4, 45.0),
        (-71.5, 45.0),
        (-70.8, 43.0),
        (-70.0, 41.7),
        (-71.5, 41.3),
        (-73.5, 41.0),
        (-73.4, 45.0),
      ],
    ]),
  ),
  _UsState(
    code: 'ME',
    name: 'Maine',
    region: 'Northeast',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-71.5, 45.0),
        (-69.2, 47.4),
        (-67.8, 47.0),
        (-67.0, 44.8),
        (-69.0, 44.0),
        (-70.8, 43.0),
        (-71.5, 45.0),
      ],
    ]),
  ),
  _UsState(
    code: 'AK',
    name: 'Alaska',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
      ],
    ]),
  ),
  _UsState(
    code: 'HI',
    name: 'Hawaii',
    region: 'West',
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-158.3, 21.6),
        (-155.8, 20.6),
        (-154.8, 19.5),
        (-155.7, 18.9),
        (-158.2, 21.2),
        (-158.3, 21.6),
      ],
    ]),
  ),
];

final d3g.GeoGeometryCollection _usCollection = d3g.GeoGeometryCollection(
  <d3g.GeoGeometry>[for (final s in _usStates) s.geometry],
);

final class _ProjectedState({
  required final _UsState state,
  required final Path path,
  required final Rect bounds,
  required final Offset centroid,
});

final class _MapLayout({
  required final List<_ProjectedState> states,
  required final Size size,
});

_MapLayout _buildMapLayout(Size size, {required bool compact}) {
  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  final proj = d3g.geoAlbersUsa()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usCollection);
  final geoPath = d3g.geoPath(proj);

  final items = <_ProjectedState>[];
  for (final s in _usStates) {
    final p = geoPath.toUiPath(s.geometry);
    final ((x0, y0), (x1, y1)) = geoPath.bounds(s.geometry);
    final (cx, cy) = geoPath.centroid(s.geometry);
    final rect = x0.isFinite && y0.isFinite && x1.isFinite && y1.isFinite
        ? Rect.fromLTRB(x0, y0, x1, y1)
        : p.getBounds();
    final c = cx.isFinite && cy.isFinite ? Offset(cx, cy) : rect.center;
    items.add(_ProjectedState(state: s, path: p, bounds: rect, centroid: c));
  }
  return _MapLayout(states: items, size: size);
}

final class const _CameraTransform({
  required final double scale,
  required final double tx,
  required final double ty,
});

const _CameraTransform _identityCamera = _CameraTransform(
  scale: 1,
  tx: 0,
  ty: 0,
);

/// Live miniature thumbnail for the Zoom to bounding box gallery card.
class const ZoomToBoundingBoxThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomToBoundingBoxThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomToBboxThumbnailPainter(colorScheme: scheme),
    );
  }
}

/// Thumbnail geometry for one size, computed once: all states but the
/// featured one merged into one fill path, plus the featured state.
final class _ThumbnailGeometry({
  required final Path basePath,
  required final Path? featuredPath,
  required final Rect? featuredBounds,
});

final Map<Size, _ThumbnailGeometry> _thumbnailCache =
    <Size, _ThumbnailGeometry>{};

_ThumbnailGeometry _thumbnailGeometry(Size size) {
  final cached = _thumbnailCache[size];
  if (cached != null) return cached;
  if (_thumbnailCache.length > 8) _thumbnailCache.clear();
  final layout = _buildMapLayout(size, compact: true);
  final base = Path();
  _ProjectedState? featured;
  for (final item in layout.states) {
    if (item.state.code == 'CO') {
      featured = item;
    } else {
      base.addPath(item.path, Offset.zero);
    }
  }
  return _thumbnailCache[size] = _ThumbnailGeometry(
    basePath: base,
    featuredPath: featured?.path,
    featuredBounds: featured?.bounds,
  );
}

class _ZoomToBboxThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // One fill for all states and one for the featured state; the sub-pixel
    // state borders (surface-colored separators) are left out at card size.
    final geometry = _thumbnailGeometry(size);
    final dark = colorScheme.brightness == Brightness.dark;
    final baseFill = dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    canvas.drawPath(geometry.basePath, Paint()..color = baseFill);

    final featuredPath = geometry.featuredPath;
    final featuredBounds = geometry.featuredBounds;
    if (featuredPath != null && featuredBounds != null) {
      canvas
        ..drawPath(featuredPath, Paint()..color = colorScheme.primary)
        ..drawRect(
          featuredBounds.inflate(3),
          Paint()
            ..color = colorScheme.tertiary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ZoomToBboxThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Zoom to bounding box US map (`@d3/zoom-to-bounding-box`).
class const ZoomToBoundingBoxPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomToBoundingBoxPage].
  this;

  @override
  State<ZoomToBoundingBoxPage> createState() => _ZoomToBoundingBoxPageState();
}

class _ZoomToBoundingBoxPageState()
    extends State<ZoomToBoundingBoxPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..addListener(_onTick);

  final ValueNotifier<_CameraTransform> _camera =
      ValueNotifier<_CameraTransform>(_identityCamera);

  _CameraTransform _from = _identityCamera;
  _CameraTransform _to = _identityCamera;
  String? _selectedCode;
  String? _hoveredCode;
  Size _lastSize = Size.zero;
  _MapLayout? _cachedLayout;

  _MapLayout _layoutFor(Size size) {
    if (_cachedLayout != null && _lastSize == size) {
      return _cachedLayout!;
    }
    _lastSize = size;
    _cachedLayout = _buildMapLayout(size, compact: false);
    if (_selectedCode != null) {
      final match = _cachedLayout!.states.where(
        (s) => s.state.code == _selectedCode,
      );
      if (match.isNotEmpty) {
        final target = _cameraForBounds(match.first.bounds, size);
        _from = target;
        _to = target;
        _camera.value = target;
      }
    }
    return _cachedLayout!;
  }

  _CameraTransform _cameraForBounds(Rect b, Size size) {
    final bw = math.max<double>(1, b.width);
    final bh = math.max<double>(1, b.height);
    final k = math.min<double>(
      8,
      0.78 / math.max<double>(bw / size.width, bh / size.height),
    );
    final tx = size.width * 0.5 - k * b.center.dx;
    final ty = size.height * 0.5 - k * b.center.dy;
    return _CameraTransform(scale: k, tx: tx, ty: ty);
  }

  void _animateTo(_CameraTransform target) {
    _from = _camera.value;
    _to = target;
    _controller
      ..stop()
      ..value = 0
      ..forward();
  }

  void _onTick() {
    final t = easeCubicInOut(_controller.value);
    _camera.value = _CameraTransform(
      scale: interpolateNumber(_from.scale, _to.scale)(t),
      tx: interpolateNumber(_from.tx, _to.tx)(t),
      ty: interpolateNumber(_from.ty, _to.ty)(t),
    );
  }

  void _selectState(_ProjectedState? target, Size size) {
    if (target == null || target.state.code == _selectedCode) {
      setState(() => _selectedCode = null);
      _animateTo(_identityCamera);
    } else {
      setState(() => _selectedCode = target.state.code);
      _animateTo(_cameraForBounds(target.bounds, size));
    }
  }

  _ProjectedState? _hitTest(Offset local, _MapLayout layout) {
    final cam = _camera.value;
    final mapPt = Offset(
      (local.dx - cam.tx) / cam.scale,
      (local.dy - cam.ty) / cam.scale,
    );
    for (var i = layout.states.length - 1; i >= 0; --i) {
      if (layout.states[i].path.contains(mapPt)) {
        return layout.states[i];
      }
    }
    return null;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const quickPicks = <String>['CA', 'TX', 'NY', 'FL', 'AK', 'HI'];

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _selectedCode == null
                ? null
                : () {
                    setState(() => _selectedCode = null);
                    _animateTo(_identityCamera);
                  },
            icon: const Icon(Icons.zoom_out_map, size: 16),
            label: const Text('Reset View'),
          ),
          Text(
            'Jump to',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final code in quickPicks)
            ChoiceChip(
              label: Text(code),
              selected: _selectedCode == code,
              onSelected: (_) {
                final layout = _cachedLayout;
                if (layout == null) return;
                final match = layout.states
                    .where((s) => s.state.code == code)
                    .firstOrNull;
                if (match != null) _selectState(match, _lastSize);
              },
            ),
        ],
      ),
      readout: ValueListenableBuilder<_CameraTransform>(
        valueListenable: _camera,
        builder: (context, cam, _) {
          final activeCode = _selectedCode ?? _hoveredCode;
          final state = activeCode == null
              ? null
              : _usStates.where((s) => s.code == activeCode).firstOrNull;
          final detail = state == null
              ? 'Click any state to zoom to its geoPath.bounds · '
                    'Click empty space to reset'
              : '${state.name} (${state.code}, ${state.region}) · '
                    '${_selectedCode == state.code ? 'Selected' : 'Hover'}';
          return Text(
            '$detail · Zoom ${cam.scale.toStringAsFixed(2)}×',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _layoutFor(size);
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) {
              final hit = _hitTest(e.localPosition, layout);
              final code = hit?.state.code;
              if (code != _hoveredCode) {
                setState(() => _hoveredCode = code);
              }
            },
            onExit: (_) {
              if (_hoveredCode != null) {
                setState(() => _hoveredCode = null);
              }
            },
            child: GestureDetector(
              onTapDown: (d) {
                final hit = _hitTest(d.localPosition, layout);
                _selectState(hit, size);
              },
              child: ClipRect(
                child: ValueListenableBuilder<_CameraTransform>(
                  valueListenable: _camera,
                  builder: (context, cam, _) => CustomPaint(
                    size: size,
                    painter: _ZoomToBboxPainter(
                      layout: layout,
                      camera: cam,
                      selectedCode: _selectedCode,
                      hoveredCode: _hoveredCode,
                      colorScheme: scheme,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, '
          'GeoPath.bounds, GeoPath.centroid), flutter_d3_ease_port '
          '(easeCubicInOut), and flutter_d3_interpolate_port.',
    );
  }
}

class _ZoomToBboxPainter({
  required final _MapLayout layout,
  required final _CameraTransform camera,
  required final String? selectedCode,
  required final String? hoveredCode,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..color = dark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      )
      ..save()
      ..translate(camera.tx, camera.ty)
      ..scale(camera.scale);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = dark ? const Color(0xFF0F172A) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.2 / camera.scale;

    _ProjectedState? selectedItem;

    for (final item in layout.states) {
      final isSelected = item.state.code == selectedCode;
      final isHovered = item.state.code == hoveredCode;
      if (isSelected) selectedItem = item;

      fillPaint.color = isSelected
          ? colorScheme.primary
          : isHovered
          ? (dark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))
          : (dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1));

      canvas
        ..drawPath(item.path, fillPaint)
        ..drawPath(item.path, borderPaint);
    }

    // Highlight bounding box around the selected state.
    if (selectedItem != null) {
      canvas.drawRect(
        selectedItem.bounds,
        Paint()
          ..color = colorScheme.tertiary.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 / camera.scale,
      );
    }

    // Crisp state code labels scaled in inverse proportion to zoom.
    for (final item in layout.states) {
      final isSelected = item.state.code == selectedCode;
      final bw = item.bounds.width * camera.scale;
      if (bw < 22 && !isSelected) continue;
      final label = isSelected ? item.state.name : item.state.code;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: isSelected
                ? colorScheme.onPrimary
                : (dark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B)),
            fontSize: (isSelected ? 12.5 : 9.5) / camera.scale,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          item.centroid.dx - tp.width * 0.5,
          item.centroid.dy - tp.height * 0.5,
        ),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomToBboxPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      camera != oldDelegate.camera ||
      selectedCode != oldDelegate.selectedCode ||
      hoveredCode != oldDelegate.hoveredCode ||
      colorScheme != oldDelegate.colorScheme;
}
