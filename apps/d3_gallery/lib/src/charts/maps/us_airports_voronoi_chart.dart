// Original code, not ported from D3: US airports Voronoi diagram (@d3/us-airports-voronoi).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_polygon_port/flutter_d3_polygon_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

class const _UsAirport(
  final String iata,
  final String city,
  final String state,
  final double lon,
  final double lat,
  final bool isMajorHub,
);

/// 50 major commercial US airports spanning the Lower 48, Alaska, and Hawaii.
const List<_UsAirport> _usAirports = <_UsAirport>[
  _UsAirport('ATL', 'Atlanta', 'GA', -84.4277, 33.6407, true),
  _UsAirport('DFW', 'Dallas/Fort Worth', 'TX', -97.0403, 32.8998, true),
  _UsAirport('DEN', 'Denver', 'CO', -104.6737, 39.8561, true),
  _UsAirport('ORD', 'Chicago O’Hare', 'IL', -87.9073, 41.9742, true),
  _UsAirport('LAX', 'Los Angeles', 'CA', -118.4085, 33.9416, true),
  _UsAirport('JFK', 'New York JFK', 'NY', -73.7781, 40.6413, true),
  _UsAirport('LAS', 'Las Vegas', 'NV', -115.1537, 36.0840, false),
  _UsAirport('MCO', 'Orlando', 'FL', -81.3081, 28.4312, false),
  _UsAirport('MIA', 'Miami', 'FL', -80.2870, 25.7959, true),
  _UsAirport('CLT', 'Charlotte', 'NC', -80.9473, 35.2140, false),
  _UsAirport('SEA', 'Seattle', 'WA', -122.3088, 47.4502, true),
  _UsAirport('PHX', 'Phoenix', 'AZ', -112.0116, 33.4342, true),
  _UsAirport('EWR', 'Newark', 'NJ', -74.1745, 40.6895, false),
  _UsAirport('SFO', 'San Francisco', 'CA', -122.3790, 37.6213, true),
  _UsAirport('IAH', 'Houston', 'TX', -95.3368, 29.9902, true),
  _UsAirport('BOS', 'Boston', 'MA', -71.0096, 42.3656, true),
  _UsAirport('MSP', 'Minneapolis', 'MN', -93.2223, 44.8848, true),
  _UsAirport('DTW', 'Detroit', 'MI', -83.3554, 42.2162, true),
  _UsAirport('PHL', 'Philadelphia', 'PA', -75.2424, 39.8729, false),
  _UsAirport('SLC', 'Salt Lake City', 'UT', -111.9791, 40.7899, true),
  _UsAirport('DCA', 'Washington Reagan', 'DC', -77.0377, 38.8512, false),
  _UsAirport('SAN', 'San Diego', 'CA', -117.1933, 32.7338, false),
  _UsAirport('TPA', 'Tampa', 'FL', -82.5332, 27.9755, false),
  _UsAirport('BNA', 'Nashville', 'TN', -86.6782, 36.1245, false),
  _UsAirport('AUS', 'Austin', 'TX', -97.6664, 30.1975, false),
  _UsAirport('PDX', 'Portland', 'OR', -122.5951, 45.5898, false),
  _UsAirport('STL', 'St. Louis', 'MO', -90.3700, 38.7487, false),
  _UsAirport('MCI', 'Kansas City', 'MO', -94.7139, 39.2976, false),
  _UsAirport('MSY', 'New Orleans', 'LA', -90.2580, 29.9934, true),
  _UsAirport('RDU', 'Raleigh-Durham', 'NC', -78.7880, 35.8801, false),
  _UsAirport('IND', 'Indianapolis', 'IN', -86.2944, 39.7173, false),
  _UsAirport('PIT', 'Pittsburgh', 'PA', -80.2329, 40.4915, false),
  _UsAirport('CVG', 'Cincinnati', 'OH', -84.6678, 39.0488, false),
  _UsAirport('CLE', 'Cleveland', 'OH', -81.8498, 41.4117, false),
  _UsAirport('MKE', 'Milwaukee', 'WI', -87.8966, 42.9472, false),
  _UsAirport('OMA', 'Omaha', 'NE', -95.8941, 41.3032, false),
  _UsAirport('OKC', 'Oklahoma City', 'OK', -97.6007, 35.3931, false),
  _UsAirport('ABQ', 'Albuquerque', 'NM', -106.6092, 35.0402, true),
  _UsAirport('ELP', 'El Paso', 'TX', -106.3776, 31.8072, false),
  _UsAirport('BOI', 'Boise', 'ID', -116.2229, 43.5644, false),
  _UsAirport('BIL', 'Billings', 'MT', -108.5429, 45.8077, true),
  _UsAirport('FAR', 'Fargo', 'ND', -96.8158, 46.9207, false),
  _UsAirport('FSD', 'Sioux Falls', 'SD', -96.7420, 43.5820, false),
  _UsAirport('BUF', 'Buffalo', 'NY', -78.7322, 42.9405, false),
  _UsAirport('PWM', 'Portland', 'ME', -70.3093, 43.6462, false),
  _UsAirport('MEM', 'Memphis', 'TN', -89.9767, 35.0424, false),
  _UsAirport('ANC', 'Anchorage', 'AK', -149.9964, 61.1743, true),
  _UsAirport('FAI', 'Fairbanks', 'AK', -147.8564, 64.8151, false),
  _UsAirport('HNL', 'Honolulu', 'HI', -157.9225, 21.3187, true),
  _UsAirport('OGG', 'Kahului', 'HI', -156.4305, 20.8986, false),
];

/// Simplified United States boundary (Lower 48, Alaska, Hawaii) with clockwise
/// spherical winding for `geoAlbersUsa`.
const d3g.GeoMultiPolygon _usBoundary = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    // Contiguous 48 states
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.7, 48.4),
        (-122.8, 49.0),
        (-116.0, 49.0),
        (-104.0, 49.0),
        (-95.1, 49.0),
        (-89.5, 48.0),
        (-84.5, 46.5),
        (-82.5, 45.8),
        (-82.4, 43.0),
        (-83.1, 42.0),
        (-79.0, 43.2),
        (-76.0, 44.2),
        (-73.3, 45.0),
        (-71.0, 45.2),
        (-69.2, 47.4),
        (-67.8, 47.0),
        (-67.0, 44.9),
        (-69.8, 43.7),
        (-70.8, 42.7),
        (-70.0, 41.7),
        (-72.0, 41.3),
        (-74.0, 40.5),
        (-74.9, 38.9),
        (-75.5, 37.0),
        (-75.5, 35.2),
        (-78.0, 33.9),
        (-80.8, 32.1),
        (-81.4, 30.6),
        (-80.1, 26.8),
        (-80.3, 25.2),
        (-81.8, 25.8),
        (-82.7, 27.9),
        (-83.2, 29.8),
        (-85.5, 29.7),
        (-87.5, 30.3),
        (-89.2, 29.1),
        (-91.5, 29.5),
        (-94.0, 29.7),
        (-97.2, 27.8),
        (-97.2, 25.9),
        (-99.5, 27.5),
        (-101.4, 29.8),
        (-103.5, 29.0),
        (-106.5, 31.8),
        (-109.0, 31.3),
        (-111.1, 31.3),
        (-114.8, 32.7),
        (-117.1, 32.5),
        (-118.5, 34.0),
        (-120.6, 34.6),
        (-121.9, 36.6),
        (-122.5, 37.8),
        (-123.8, 39.5),
        (-124.4, 40.5),
        (-124.5, 42.8),
        (-124.0, 45.0),
        (-124.2, 47.0),
        (-124.7, 48.4),
      ],
    ],
    // Alaska
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-166.0, 60.0),
        (-165.0, 65.5),
        (-163.0, 68.5),
        (-156.5, 71.3),
        (-146.0, 70.2),
        (-141.0, 69.6),
        (-141.0, 60.2),
        (-136.5, 58.2),
        (-131.0, 55.2),
        (-133.5, 55.0),
        (-139.0, 59.2),
        (-146.5, 60.5),
        (-151.0, 59.5),
        (-156.5, 56.8),
        (-162.0, 55.2),
        (-161.5, 58.5),
        (-166.0, 60.0),
      ],
    ],
    // Hawaii (main island chain silhouette)
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-160.2, 22.1),
        (-159.3, 22.2),
        (-157.7, 21.5),
        (-156.1, 20.9),
        (-154.8, 19.6),
        (-155.6, 18.9),
        (-156.2, 19.6),
        (-156.8, 20.6),
        (-158.3, 21.3),
        (-159.8, 21.8),
        (-160.2, 22.1),
      ],
    ],
  ],
);

const double _usTotalLandKm2 = 9147593;

d3g.GeoAlbersUsaProjection _makeUsProjection(Size size, bool compact) {
  final pad = compact ? 6.0 : 22.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  return d3g.geoAlbersUsa()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usBoundary);
}

/// The projected US map, the Delaunay triangulation of the airports and their
/// Voronoi cells cut to the US outline, for one size.
final class _UsVoronoiGeometry({
  required final Path usPath,
  required final double totalPxArea,
  required final List<(double, double)> pts,
  required final List<int> idxMap,
  required final Delaunay delaunay,
  required final Voronoi voronoi,
  required final List<Path> cells,
  required final List<double> cellAreas,
});

/// The last geometry of the thumbnail and of the page, one for each size.
final List<_UsVoronoiGeometry?> _geometryCache = <_UsVoronoiGeometry?>[
  null,
  null,
];
final List<Size?> _geometryCacheSize = <Size?>[null, null];

_UsVoronoiGeometry _usVoronoiGeometry(Size size, {required bool compact}) {
  final slot = compact ? 0 : 1;
  final cached = _geometryCache[slot];
  if (cached != null && _geometryCacheSize[slot] == size) return cached;

  final proj = _makeUsProjection(size, compact);
  final geoPath = d3g.geoPath(proj);
  final usPath = geoPath.toUiPath(_usBoundary);
  final pts = <(double, double)>[];
  final idxMap = <int>[];
  for (var i = 0; i < _usAirports.length; i++) {
    final a = _usAirports[i];
    final p = proj((a.lon, a.lat));
    if (p != null) {
      pts.add(p);
      idxMap.add(i);
    }
  }
  final delaunay = Delaunay.from(pts);
  final voronoi = delaunay.voronoi((0, 0, size.width, size.height));
  final cells = <Path>[];
  final cellAreas = <double>[];
  for (var i = 0; i < pts.length; i++) {
    final poly = voronoi.cellPolygon(i);
    cellAreas.add(poly == null ? 0.0 : polygonArea(poly).abs());
    // Each cell is cut to the US outline once here, so the painter needs no
    // path clip for the fills.
    cells.add(
      Path.combine(PathOperation.intersect, voronoi.cellToUiPath(i), usPath),
    );
  }
  _geometryCacheSize[slot] = size;
  return _geometryCache[slot] = _UsVoronoiGeometry(
    usPath: usPath,
    totalPxArea: math.max<double>(1, geoPath.area(_usBoundary)),
    pts: pts,
    idxMap: idxMap,
    delaunay: delaunay,
    voronoi: voronoi,
    cells: cells,
    cellAreas: cellAreas,
  );
}

/// Static miniature thumbnail for the US airports Voronoi gallery card.
class const UsAirportsVoronoiThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [UsAirportsVoronoiThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _UsAirportsVoronoiPainter(
        hoveredIndex: null,
        showDelaunay: false,
        showLabels: false,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive US airports Voronoi tessellation (`@d3/us-airports-voronoi`).
class const UsAirportsVoronoiPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [UsAirportsVoronoiPage].
  this;

  @override
  State<UsAirportsVoronoiPage> createState() => _UsAirportsVoronoiPageState();
}

class _UsAirportsVoronoiPageState() extends State<UsAirportsVoronoiPage> {
  bool _showDelaunay = false;
  bool _showLabels = true;
  final ValueNotifier<_AirportHover?> _hovered = ValueNotifier<_AirportHover?>(
    null,
  );

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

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
          FilterChip(
            label: const Text('Delaunay triangulation'),
            selected: _showDelaunay,
            onSelected: (v) => setState(() => _showDelaunay = v),
          ),
          FilterChip(
            label: const Text('Hub labels'),
            selected: _showLabels,
            onSelected: (v) => setState(() => _showLabels = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_AirportHover?>(
        valueListenable: _hovered,
        builder: (context, info, _) {
          if (info == null) {
            return Text(
              'Hover or tap anywhere on the US map to find the nearest of '
              '${_usAirports.length} major airports via Delaunay.find().',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final a = _usAirports[info.index];
          final areaStr = info.areaKm2.round().toString().replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]},',
          );
          return Text(
            '${a.iata} · ${a.city}, ${a.state} · '
            'Cell ≈ $areaStr km² · ${info.neighbors} neighbors',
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
          final geometry = _usVoronoiGeometry(size, compact: false);
          final usPath = geometry.usPath;
          final totalPxArea = geometry.totalPxArea;
          final idxMap = geometry.idxMap;
          final delaunay = geometry.delaunay;
          final voronoi = geometry.voronoi;

          void locate(Offset pos) {
            if (!usPath.contains(pos)) {
              _hovered.value = null;
              return;
            }
            final localIdx = delaunay.find(pos.dx, pos.dy);
            if (localIdx < 0 || localIdx >= idxMap.length) {
              _hovered.value = null;
              return;
            }
            final poly = voronoi.cellPolygon(localIdx);
            final cellPxArea = poly == null ? 0.0 : polygonArea(poly).abs();
            // Estimate real-world km² using Albers equal-area ratio.
            final estKm2 = (cellPxArea / totalPxArea) * _usTotalLandKm2;
            final neighborCount = delaunay.neighbors(localIdx).length;
            _hovered.value = _AirportHover(
              index: idxMap[localIdx],
              localIndex: localIdx,
              areaKm2: estKm2,
              neighbors: neighborCount,
            );
          }

          return MouseRegion(
            onHover: (e) => locate(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => locate(d.localPosition),
              onPanUpdate: (d) => locate(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _UsAirportsVoronoiPainter(
                  hoveredIndex: _hovered,
                  showDelaunay: _showDelaunay,
                  showLabels: _showLabels,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath), '
          'flutter_d3_delaunay_port (Delaunay.from, Voronoi, Delaunay.find), '
          'flutter_d3_polygon_port (polygonArea), and '
          'flutter_d3_scale_chromatic_port (interpolateGnBu).',
    );
  }
}

class const _AirportHover({
  required final int index,
  required final int localIndex,
  required final double areaKm2,
  required final int neighbors,
});

class _UsAirportsVoronoiPainter({
  required final ValueNotifier<_AirportHover?>? hoveredIndex,
  required final bool showDelaunay,
  required final bool showLabels,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail outline is a hairline
  /// whose alpha keeps the ink of its logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final Color Function(double) _cellPalette = interpolateGnBu
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = _usVoronoiGeometry(size, compact: compact);
    final usPath = geometry.usPath;
    final pts = geometry.pts;
    if (pts.length < 3) return;
    final delaunay = geometry.delaunay;
    final hovered = hoveredIndex?.value;
    final dark = colorScheme.brightness == Brightness.dark;

    // Base land silhouette & Voronoi cells cut to the US border.
    canvas.drawPath(
      usPath,
      Paint()..color = dark ? const Color(0xFF162032) : const Color(0xFFF1F5F9),
    );

    final cellFill = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < pts.length; i++) {
      final area = geometry.cellAreas[i];
      final t = (math.sqrt(area) / math.max<double>(40, size.width * 0.22))
          .clamp(0.12, 0.92);
      final isHovered = hovered?.localIndex == i;
      cellFill.color = isHovered
          ? colorScheme.primary.withValues(alpha: 0.65)
          : _cellPalette(dark ? 1.0 - t * 0.65 : t)
                .withValues(alpha: compact ? 0.55 : (dark ? 0.34 : 0.42));
      canvas.drawPath(geometry.cells[i], cellFill);
    }

    // The thumbnail drops the sub-pixel cell borders, so it needs no clip.
    if (!compact) {
      canvas
        ..save()
        ..clipPath(usPath)
        ..drawPath(
          geometry.voronoi.toUiPath(),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9
            ..color = (dark ? Colors.white : const Color(0xFF1E293B))
                .withValues(alpha: 0.36),
        );

      if (showDelaunay) {
        canvas.drawPath(
          delaunay.toUiPath(),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.85
            ..color = colorScheme.tertiary.withValues(alpha: 0.45),
        );
      }

      // Highlight Delaunay edges to hovered airport's neighbors.
      if (hovered != null) {
        final (hx, hy) = pts[hovered.localIndex];
        final neighborPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = colorScheme.primary.withValues(alpha: 0.7);
        for (final nIdx in delaunay.neighbors(hovered.localIndex)) {
          final (nx, ny) = pts[nIdx];
          canvas.drawLine(Offset(hx, hy), Offset(nx, ny), neighborPaint);
        }
      }
      canvas.restore();
    }

    // Crisp US outer boundary. In the thumbnail it is a hairline (width 0,
    // one device pixel), the cheapest stroke on the web renderer; the alpha
    // scaled by width * devicePixelRatio keeps the ink of the old 0.9 px.
    canvas.drawPath(
      usPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.35
        ..strokeJoin = StrokeJoin.round
        ..color = colorScheme.onSurface.withValues(
          alpha: compact ? (0.6 * 0.9 * devicePixelRatio).clamp(0.0, 1.0) : 0.6,
        ),
    );

    // Airport markers: one path for each paint.
    final dotR = compact ? 1.4 : 2.6;
    final dotPaint = Paint()
      ..color = dark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final hubPaint = Paint()..color = colorScheme.primary;
    final dots = Path();
    final hubs = Path();
    for (var i = 0; i < pts.length; i++) {
      if (hovered?.localIndex == i) continue;
      final (x, y) = pts[i];
      final hub = _usAirports[geometry.idxMap[i]].isMajorHub;
      (hub ? hubs : dots).addOval(
        Rect.fromCircle(
          center: Offset(x, y),
          radius: hub ? dotR * 1.15 : dotR * 0.85,
        ),
      );
    }
    canvas
      ..drawPath(dots, dotPaint)
      ..drawPath(hubs, hubPaint);
    if (hovered != null) {
      final (x, y) = pts[hovered.localIndex];
      canvas
        ..drawCircle(
          Offset(x, y),
          dotR * 3.8,
          Paint()..color = colorScheme.primary.withValues(alpha: 0.28),
        )
        ..drawCircle(
          Offset(x, y),
          dotR * 1.9,
          Paint()..color = colorScheme.onPrimary,
        )
        ..drawCircle(Offset(x, y), dotR * 1.35, hubPaint);
    }

    if (!compact && showLabels) {
      final labelStyle = TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        fontFamily: 'monospace',
        color: colorScheme.onSurface.withValues(alpha: 0.85),
      );
      for (var i = 0; i < pts.length; i++) {
        final a = _usAirports[geometry.idxMap[i]];
        final isHovered = hovered?.localIndex == i;
        if (!a.isMajorHub && !isHovered) continue;
        final (x, y) = pts[i];
        final tp = TextPainter(
          text: TextSpan(
            text: a.iata,
            style: isHovered
                ? labelStyle.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  )
                : labelStyle,
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 5, y - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _UsAirportsVoronoiPainter oldDelegate) =>
      showDelaunay != oldDelegate.showDelaunay ||
      showLabels != oldDelegate.showLabels ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
