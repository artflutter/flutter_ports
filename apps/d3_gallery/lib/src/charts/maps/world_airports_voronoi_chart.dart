// Original code, not ported from D3: World airports Voronoi & great-circle routes (@d3/world-airports-voronoi).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

class const _WorldHub(
  final String iata,
  final String city,
  final String country,
  final double lon,
  final double lat,
  final int region,
);

/// 56 major international hub airports across all continents.
const List<_WorldHub> _worldHubs = <_WorldHub>[
  // North America (0)
  _WorldHub('JFK', 'New York', 'USA', -73.78, 40.64, 0),
  _WorldHub('LAX', 'Los Angeles', 'USA', -118.41, 33.94, 0),
  _WorldHub('ORD', 'Chicago', 'USA', -87.91, 41.97, 0),
  _WorldHub('ATL', 'Atlanta', 'USA', -84.43, 33.64, 0),
  _WorldHub('SFO', 'San Francisco', 'USA', -122.38, 37.62, 0),
  _WorldHub('DFW', 'Dallas', 'USA', -97.04, 32.90, 0),
  _WorldHub('MIA', 'Miami', 'USA', -80.29, 25.80, 0),
  _WorldHub('YYZ', 'Toronto', 'Canada', -79.63, 43.68, 0),
  _WorldHub('YVR', 'Vancouver', 'Canada', -123.18, 49.19, 0),
  _WorldHub('MEX', 'Mexico City', 'Mexico', -99.07, 19.44, 0),
  _WorldHub('ANC', 'Anchorage', 'USA', -149.99, 61.17, 0),
  _WorldHub('HNL', 'Honolulu', 'USA', -157.92, 21.32, 0),
  // South America (1)
  _WorldHub('GRU', 'São Paulo', 'Brazil', -46.47, -23.43, 1),
  _WorldHub('EZE', 'Buenos Aires', 'Argentina', -58.54, -34.82, 1),
  _WorldHub('BOG', 'Bogotá', 'Colombia', -74.15, 4.70, 1),
  _WorldHub('LIM', 'Lima', 'Peru', -77.11, -12.02, 1),
  _WorldHub('SCL', 'Santiago', 'Chile', -70.79, -33.39, 1),
  _WorldHub('PTY', 'Panama City', 'Panama', -79.38, 9.07, 1),
  // Europe (2)
  _WorldHub('LHR', 'London', 'UK', -0.46, 51.47, 2),
  _WorldHub('CDG', 'Paris', 'France', 2.55, 49.01, 2),
  _WorldHub('FRA', 'Frankfurt', 'Germany', 8.57, 50.03, 2),
  _WorldHub('AMS', 'Amsterdam', 'Netherlands', 4.76, 52.31, 2),
  _WorldHub('MAD', 'Madrid', 'Spain', -3.57, 40.47, 2),
  _WorldHub('FCO', 'Rome', 'Italy', 12.25, 41.80, 2),
  _WorldHub('IST', 'Istanbul', 'Türkiye', 28.75, 41.28, 2),
  _WorldHub('ZRH', 'Zurich', 'Switzerland', 8.55, 47.46, 2),
  _WorldHub('ARN', 'Stockholm', 'Sweden', 17.92, 59.65, 2),
  _WorldHub('KEF', 'Reykjavik', 'Iceland', -22.61, 63.99, 2),
  _WorldHub('SVO', 'Moscow', 'Russia', 37.41, 55.97, 2),
  _WorldHub('ATH', 'Athens', 'Greece', 23.94, 37.94, 2),
  // Africa (3)
  _WorldHub('CAI', 'Cairo', 'Egypt', 31.41, 30.12, 3),
  _WorldHub('JNB', 'Johannesburg', 'South Africa', 28.25, -26.14, 3),
  _WorldHub('CPT', 'Cape Town', 'South Africa', 18.60, -33.96, 3),
  _WorldHub('ADD', 'Addis Ababa', 'Ethiopia', 38.80, 8.98, 3),
  _WorldHub('NBO', 'Nairobi', 'Kenya', 36.93, -1.32, 3),
  _WorldHub('LOS', 'Lagos', 'Nigeria', 3.32, 6.58, 3),
  _WorldHub('CMN', 'Casablanca', 'Morocco', -7.59, 33.37, 3),
  // Middle East (4)
  _WorldHub('DXB', 'Dubai', 'UAE', 55.36, 25.25, 4),
  _WorldHub('DOH', 'Doha', 'Qatar', 51.61, 25.27, 4),
  _WorldHub('RUH', 'Riyadh', 'Saudi Arabia', 46.70, 24.96, 4),
  // Asia (5)
  _WorldHub('HND', 'Tokyo', 'Japan', 139.78, 35.55, 5),
  _WorldHub('ICN', 'Seoul', 'South Korea', 126.45, 37.46, 5),
  _WorldHub('PEK', 'Beijing', 'China', 116.58, 40.08, 5),
  _WorldHub('PVG', 'Shanghai', 'China', 121.81, 31.14, 5),
  _WorldHub('HKG', 'Hong Kong', 'China', 113.91, 22.31, 5),
  _WorldHub('SIN', 'Singapore', 'Singapore', 103.99, 1.36, 5),
  _WorldHub('BKK', 'Bangkok', 'Thailand', 100.75, 13.69, 5),
  _WorldHub('DEL', 'Delhi', 'India', 77.10, 28.56, 5),
  _WorldHub('BOM', 'Mumbai', 'India', 72.87, 19.09, 5),
  _WorldHub('CGK', 'Jakarta', 'Indonesia', 106.66, -6.13, 5),
  _WorldHub('MNL', 'Manila', 'Philippines', 121.02, 14.51, 5),
  _WorldHub('TPE', 'Taipei', 'Taiwan', 121.23, 25.08, 5),
  // Oceania (6)
  _WorldHub('SYD', 'Sydney', 'Australia', 151.18, -33.95, 6),
  _WorldHub('MEL', 'Melbourne', 'Australia', 144.84, -37.67, 6),
  _WorldHub('PER', 'Perth', 'Australia', 115.97, -31.94, 6),
  _WorldHub('AKL', 'Auckland', 'New Zealand', 174.79, -37.01, 6),
];

/// Indices of major global gateway hubs connected via intercontinental routes.
const List<int> _megaHubIndices = <int>[
  0, // JFK
  1, // LAX
  12, // GRU
  18, // LHR
  20, // FRA
  24, // IST
  31, // JNB
  37, // DXB
  40, // HND
  45, // SIN
  47, // DEL
  52, // SYD
];

/// Returns destination hub indices for a given origin hub: its 3 nearest
/// neighbors plus 5 major intercontinental gateways.
List<int> _routesForHub(int originIdx) {
  final origin = _worldHubs[originIdx];
  final originPos = (origin.lon, origin.lat);
  final byDist = <(int, double)>[
    for (var i = 0; i < _worldHubs.length; i++)
      if (i != originIdx)
        (i, d3g.geoDistance(originPos, (_worldHubs[i].lon, _worldHubs[i].lat))),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  final dests = <int>{for (final (idx, _) in byDist.take(3)) idx};
  for (final mega in _megaHubIndices) {
    if (mega == originIdx) continue;
    if (dests.length >= 9) break;
    dests.add(mega);
  }
  return dests.toList();
}

d3g.GeoLineString _greatCircleArc(
  d3g.GeoPosition a,
  d3g.GeoPosition b, {
  int steps = 28,
}) {
  final interp = d3g.geoInterpolate(a, b);
  return d3g.GeoLineString(<d3g.GeoPosition>[
    for (var i = 0; i <= steps; i++) interp(i / steps),
  ]);
}

const d3g.GeoMultiPolygon _worldLand = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-168, 65),
        (-162, 70),
        (-141, 70),
        (-125, 70),
        (-110, 68),
        (-95, 68),
        (-82, 66),
        (-78, 62),
        (-64, 60),
        (-56, 52),
        (-60, 46),
        (-67, 45),
        (-70, 42),
        (-75, 38),
        (-80, 32),
        (-81, 25),
        (-83, 30),
        (-90, 29),
        (-97, 26),
        (-96, 19),
        (-88, 21),
        (-83, 15),
        (-83, 10),
        (-78, 8),
        (-80, 9),
        (-85, 11),
        (-92, 15),
        (-105, 20),
        (-110, 24),
        (-114, 31),
        (-117, 33),
        (-122, 37),
        (-124, 42),
        (-124, 48),
        (-130, 54),
        (-138, 59),
        (-150, 60),
        (-160, 56),
        (-165, 60),
        (-168, 65),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-44, 60),
        (-52, 64),
        (-55, 70),
        (-68, 76),
        (-62, 81),
        (-35, 83),
        (-18, 81),
        (-20, 74),
        (-25, 70),
        (-36, 65),
        (-44, 60),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-78, 9),
        (-72, 11),
        (-62, 10),
        (-50, 2),
        (-35, -6),
        (-38, -14),
        (-42, -23),
        (-52, -33),
        (-58, -38),
        (-65, -43),
        (-68, -55),
        (-74, -52),
        (-73, -40),
        (-71, -30),
        (-70, -18),
        (-81, -5),
        (-79, 2),
        (-78, 9),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-17, 15),
        (-13, 28),
        (-6, 36),
        (10, 37),
        (15, 32),
        (25, 32),
        (33, 31),
        (40, 20),
        (43, 12),
        (51, 11),
        (41, -2),
        (40, -15),
        (35, -24),
        (28, -33),
        (18, -34),
        (14, -22),
        (12, -6),
        (9, 4),
        (2, 6),
        (-8, 5),
        (-16, 11),
        (-17, 15),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (49, -12),
        (50, -16),
        (47, -25),
        (44, -25),
        (44, -18),
        (49, -12),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-9, 37),
        (-9, 43),
        (-2, 43),
        (-4, 48),
        (2, 51),
        (8, 54),
        (10, 58),
        (5, 61),
        (15, 68),
        (28, 71),
        (40, 67),
        (55, 69),
        (70, 73),
        (104, 77),
        (140, 73),
        (178, 66),
        (170, 60),
        (160, 56),
        (140, 53),
        (135, 44),
        (129, 35),
        (122, 39),
        (122, 31),
        (114, 22),
        (108, 16),
        (105, 10),
        (100, 13),
        (103, 2),
        (98, 8),
        (90, 22),
        (80, 8),
        (73, 19),
        (66, 25),
        (56, 26),
        (59, 22),
        (44, 13),
        (35, 29),
        (36, 36),
        (27, 37),
        (23, 38),
        (14, 45),
        (8, 44),
        (3, 42),
        (-5, 36),
        (-9, 37),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-5, 50),
        (-3, 54),
        (-5, 58),
        (-2, 58),
        (1, 53),
        (1, 51),
        (-5, 50),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (130, 31),
        (131, 34),
        (136, 37),
        (139, 40),
        (141, 45),
        (145, 43),
        (141, 41),
        (141, 36),
        (135, 34),
        (130, 31),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (114, -22),
        (122, -18),
        (131, -12),
        (136, -12),
        (142, -11),
        (149, -20),
        (153, -28),
        (150, -37),
        (141, -38),
        (135, -34),
        (129, -32),
        (115, -34),
        (113, -26),
        (114, -22),
      ],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (173, -35),
        (178, -38),
        (175, -41),
        (171, -44),
        (167, -46),
        (170, -41),
        (174, -39),
        (173, -35),
      ],
    ],
  ],
);

const d3g.GeoSphere _sphere = d3g.GeoSphere();
final d3g.GeoMultiLineString _graticule = (d3g.geoGraticule()
  ..stepMinor = (20, 20))();

enum _WorldAirportProj(final String label) {
  orthographic('Orthographic'),
  naturalEarth('Natural Earth'),
}

d3g.GeoProjection _makeWorldHubProjection(
  _WorldAirportProj mode,
  double lambda,
  double phi,
  Size size,
  bool compact,
) {
  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  return switch (mode) {
      _WorldAirportProj.orthographic => d3g.geoOrthographic(),
      _WorldAirportProj.naturalEarth => d3g.geoNaturalEarth1(),
    }
    ..rotate = (lambda, mode == _WorldAirportProj.orthographic ? phi : 0, 0)
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
}

bool _isHubVisible(
  _WorldAirportProj mode,
  double lambda,
  double phi,
  _WorldHub hub,
) {
  if (mode != _WorldAirportProj.orthographic) return true;
  final center = (-lambda, -phi);
  return d3g.geoDistance(center, (hub.lon, hub.lat)) < math.pi / 2 - 0.02;
}

/// Static miniature thumbnail for the World airports Voronoi gallery card.
class const WorldAirportsVoronoiThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WorldAirportsVoronoiThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _WorldAirportsVoronoiPainter(
        mode: _WorldAirportProj.orthographic,
        lambda: -12,
        phi: -26,
        selectedHub: 18, // LHR
        hoveredHub: null,
        showVoronoi: true,
        showRoutes: true,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive global hub airports Voronoi tessellation & great-circle routes
/// (`@d3/world-airports-voronoi`).
class const WorldAirportsVoronoiPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WorldAirportsVoronoiPage].
  this;

  @override
  State<WorldAirportsVoronoiPage> createState() =>
      _WorldAirportsVoronoiPageState();
}

class _WorldAirportsVoronoiPageState() extends State<WorldAirportsVoronoiPage> {
  _WorldAirportProj _mode = _WorldAirportProj.orthographic;
  double _lambda = -12;
  double _phi = -26;
  int _selectedHub = 18; // LHR
  bool _showVoronoi = true;
  bool _showRoutes = true;
  final ValueNotifier<int?> _hoveredHub = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredHub.dispose();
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
          for (final m in _WorldAirportProj.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() {
                _mode = m;
                _hoveredHub.value = null;
              }),
            ),
          FilterChip(
            label: const Text('Voronoi cells'),
            selected: _showVoronoi,
            onSelected: (v) => setState(() => _showVoronoi = v),
          ),
          FilterChip(
            label: const Text('Great-circle arcs'),
            selected: _showRoutes,
            onSelected: (v) => setState(() => _showRoutes = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredHub,
        builder: (context, hovered, _) {
          final activeIdx = hovered ?? _selectedHub;
          final hub = _worldHubs[activeIdx];
          final routes = _routesForHub(activeIdx);
          var maxKm = 0.0;
          var farthestIata = '';
          for (final rIdx in routes) {
            final d = _worldHubs[rIdx];
            final interp = d3g.geoInterpolate(
              (hub.lon, hub.lat),
              (d.lon, d.lat),
            );
            final km = interp.distance * 6371.0;
            if (km > maxKm) {
              maxKm = km;
              farthestIata = d.iata;
            }
          }
          return Text(
            '${hub.iata} · ${hub.city}, ${hub.country} · '
            '${routes.length} routes · Longest: $farthestIata '
            '(${maxKm.round()} km) · Drag to spin',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final proj = _makeWorldHubProjection(
            _mode,
            _lambda,
            _phi,
            size,
            false,
          );
          final spherePath = d3g.geoPath(proj).toUiPath(_sphere);

          final pts = <(double, double)>[];
          final idxMap = <int>[];
          for (var i = 0; i < _worldHubs.length; i++) {
            final h = _worldHubs[i];
            if (!_isHubVisible(_mode, _lambda, _phi, h)) continue;
            final p = proj((h.lon, h.lat));
            if (p != null) {
              pts.add(p);
              idxMap.add(i);
            }
          }
          final delaunay = pts.length >= 3 ? Delaunay.from(pts) : null;

          int? hitTest(Offset pos) {
            if (delaunay == null || !spherePath.contains(pos)) return null;
            final localIdx = delaunay.find(pos.dx, pos.dy);
            if (localIdx < 0 || localIdx >= idxMap.length) return null;
            return idxMap[localIdx];
          }

          return MouseRegion(
            onHover: (e) => _hoveredHub.value = hitTest(e.localPosition),
            onExit: (_) => _hoveredHub.value = null,
            child: GestureDetector(
              onTapDown: (d) {
                final hit = hitTest(d.localPosition);
                if (hit != null) {
                  setState(() => _selectedHub = hit);
                }
              },
              onPanUpdate: (d) {
                setState(() {
                  _lambda = (_lambda + d.delta.dx * 0.45) % 360;
                  if (_mode == _WorldAirportProj.orthographic) {
                    _phi = (_phi - d.delta.dy * 0.45).clamp(-80.0, 80.0);
                  }
                });
                _hoveredHub.value = null;
              },
              child: CustomPaint(
                size: size,
                painter: _WorldAirportsVoronoiPainter(
                  mode: _mode,
                  lambda: _lambda,
                  phi: _phi,
                  selectedHub: _selectedHub,
                  hoveredHub: _hoveredHub,
                  showVoronoi: _showVoronoi,
                  showRoutes: _showRoutes,
                  colorScheme: scheme,
                  compact: false,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoOrthographic, geoNaturalEarth1, '
          'geoInterpolate, geoDistance, geoPath) and flutter_d3_delaunay_port '
          '(Delaunay.from, Voronoi, Delaunay.find).',
    );
  }
}

/// The projected paths of one world airports frame. The page has its
/// strokes as line segments for `drawRawPoints` (the graticule, the cell
/// edges and the sphere outline); the route arcs and the thumbnail strokes
/// are paths.
final class _WorldHubGeometry({
  required final Path sphere,
  required final Float32List? sphereEdge,
  required final Rect? sphereCircle,
  required final Float32List? graticule,
  required final Path land,
  required final List<(double, double)> pts,
  required final List<int> visIndices,
  required final Map<int, Path> cellsByRegion,
  required final Path? activeCell,
  required final Float32List? cellEdges,
  required final List<Path>? arcs,
  required final Map<int, Path> dotsByRegion,
  required final Path destDots,
  required final Offset? activePos,
});

_WorldHubGeometry _buildWorldHubGeometry(
  _WorldAirportProj mode,
  double lambda,
  double phi,
  Size size, {
  required int activeIdx,
  required bool showVoronoi,
  required bool showRoutes,
  required bool compact,
}) {
  final proj = _makeWorldHubProjection(mode, lambda, phi, size, compact);
  final path = d3g.geoPath(proj);
  final regionCount = _WorldAirportsVoronoiPainter._regionColors.length;

  // Visible airports in projected space.
  final pts = <(double, double)>[];
  final visIndices = <int>[];
  for (var i = 0; i < _worldHubs.length; i++) {
    final h = _worldHubs[i];
    if (!_isHubVisible(mode, lambda, phi, h)) continue;
    final p = proj((h.lon, h.lat));
    if (p != null) {
      pts.add(p);
      visIndices.add(i);
    }
  }

  final cellsByRegion = <int, Path>{};
  Path? activeCell;
  Float32List? cellEdges;
  if (showVoronoi && pts.length >= 3) {
    final delaunay = Delaunay.from(pts);
    final voronoi = delaunay.voronoi((0, 0, size.width, size.height));
    for (var i = 0; i < pts.length; i++) {
      final hubIdx = visIndices[i];
      if (hubIdx == activeIdx) {
        activeCell = voronoi.cellToUiPath(i);
      } else {
        (cellsByRegion[_worldHubs[hubIdx].region % regionCount] ??= Path())
            .addPath(voronoi.cellToUiPath(i), Offset.zero);
      }
    }
    // The thumbnail drops the sub-pixel cell borders.
    if (!compact) {
      final recorder = _SegmentRecorder();
      voronoi.render(recorder);
      cellEdges = recorder.segments;
    }
  }

  List<Path>? arcs;
  final activeRoutes = _routesForHub(activeIdx).toSet();
  if (showRoutes) {
    final origin = _worldHubs[activeIdx];
    final arcPaths = <Path>[
      for (final dIdx in _routesForHub(activeIdx))
        path.toUiPath(
          _greatCircleArc(
            (origin.lon, origin.lat),
            (_worldHubs[dIdx].lon, _worldHubs[dIdx].lat),
          ),
        ),
    ];
    if (compact) {
      final merged = Path();
      for (final arcPath in arcPaths) {
        merged.addPath(arcPath, Offset.zero);
      }
      arcs = <Path>[merged];
    } else {
      arcs = arcPaths;
    }
  }

  final dotR = compact ? 1.5 : 2.6;
  final dotsByRegion = <int, Path>{};
  final destDots = Path();
  Offset? activePos;
  for (var i = 0; i < pts.length; i++) {
    final (x, y) = pts[i];
    final hubIdx = visIndices[i];
    if (hubIdx == activeIdx) {
      activePos = Offset(x, y);
    } else if (showRoutes && activeRoutes.contains(hubIdx)) {
      destDots.addOval(
        Rect.fromCircle(center: Offset(x, y), radius: dotR * 1.25),
      );
    } else {
      (dotsByRegion[_worldHubs[hubIdx].region % regionCount] ??= Path())
          .addOval(Rect.fromCircle(center: Offset(x, y), radius: dotR * 0.85));
    }
  }

  // The page records the sphere path and its outline segments in one pass.
  final sphere = compact ? null : _SegmentRecorder(Path());
  if (sphere != null) path.draw(_sphere, sphere);
  Float32List? graticule;
  // The thumbnail drops the faint sub-pixel graticule.
  if (!compact) {
    final recorder = _SegmentRecorder();
    path.draw(_graticule, recorder);
    graticule = recorder.segments;
  }
  final (tx, ty) = proj.translate;
  return _WorldHubGeometry(
    sphere: sphere?.path ?? path.toUiPath(_sphere),
    sphereEdge: sphere?.segments,
    sphereCircle: mode == _WorldAirportProj.orthographic
        ? Rect.fromCircle(center: Offset(tx, ty), radius: proj.scale)
        : null,
    graticule: graticule,
    land: path.toUiPath(_worldLand),
    pts: pts,
    visIndices: visIndices,
    cellsByRegion: cellsByRegion,
    activeCell: activeCell,
    cellEdges: cellEdges,
    arcs: arcs,
    dotsByRegion: dotsByRegion,
    destDots: destDots,
    activePos: activePos,
  );
}

/// Records the straight lines of a path as segments for one
/// `drawRawPoints(PointMode.lines)` call, and into [path] for a fill when it
/// is given: a stroked path with joins costs far more to render on the web
/// than the same lines as segments with flat ends. The thin strokes of the
/// page are under 2.5 px wide, so the joints do not show.
final class _SegmentRecorder([final Path? path]) implements d3p.CanvasPath {
  final List<double> _xy = <double>[];
  double _x0 = 0;
  double _y0 = 0;
  double _x = 0;
  double _y = 0;
  bool _started = false;

  /// The recorded segments, four coordinates for each.
  Float32List get segments => Float32List.fromList(_xy);

  @override
  void moveTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    path?.moveTo(x, y);
    _x0 = _x = x;
    _y0 = _y = y;
    _started = true;
  }

  @override
  void lineTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    if (!_started) {
      moveTo(x, y);
      return;
    }
    path?.lineTo(x, y);
    _xy
      ..add(_x)
      ..add(_y)
      ..add(x)
      ..add(y);
    _x = x;
    _y = y;
  }

  @override
  void closePath() {
    if (!_started) return;
    path?.close();
    if (_x != _x0 || _y != _y0) {
      _xy
        ..add(_x)
        ..add(_y)
        ..add(_x0)
        ..add(_y0);
    }
    _x = _x0;
    _y = _y0;
  }

  // The geometry of the page streams lines and rings only.

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) =>
      throw UnsupportedError('quadraticCurveTo');

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) => throw UnsupportedError('bezierCurveTo');

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('arcTo');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) => throw UnsupportedError('arc');

  @override
  void rect(double x, double y, double w, double h) =>
      throw UnsupportedError('rect');
}

class _WorldAirportsVoronoiPainter({
  required final _WorldAirportProj mode,
  required final double lambda,
  required final double phi,
  required final int selectedHub,
  required final ValueNotifier<int?>? hoveredHub,
  required final bool showVoronoi,
  required final bool showRoutes,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: a thin stroke is a hairline whose
  /// alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  this : super(repaint: hoveredHub);

  static final List<Color> _regionColors = schemeTableau10.toUiColors();

  static Size? _compactSize;
  static _WorldHubGeometry? _compactGeometry;

  _WorldHubGeometry _geometry(Size size, int activeIdx) {
    _WorldHubGeometry build() => _buildWorldHubGeometry(
      mode,
      lambda,
      phi,
      size,
      activeIdx: activeIdx,
      showVoronoi: showVoronoi,
      showRoutes: showRoutes,
      compact: compact,
    );
    if (!compact) return build();
    // The thumbnail has fixed inputs: its paths depend on the size only.
    final cached = _compactGeometry;
    if (cached != null && _compactSize == size) return cached;
    _compactSize = size;
    return _compactGeometry = build();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final activeIdx = hoveredHub?.value ?? selectedHub;
    final geometry = _geometry(size, activeIdx);
    final spherePath = geometry.sphere;
    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old logical width (the page strokes up to 0.6 px, the
    // thumbnail strokes up to 1 px).
    double ink(double alpha, double width) =>
        (alpha * width * devicePixelRatio).clamp(0.0, 1.0);

    final oceanColor = dark ? const Color(0xFF0E1B2E) : const Color(0xFFE0F2FE);
    final landColor = dark ? const Color(0xFF1F364D) : const Color(0xFFCBD5E1);

    canvas.save();
    // An orthographic sphere is a circle: a rounded clip in place of the
    // path clip.
    if (geometry.sphereCircle case final circle?) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(circle, Radius.circular(circle.width / 2)),
      );
    } else {
      canvas.clipPath(spherePath);
    }
    canvas.drawPath(spherePath, Paint()..color = oceanColor);
    // The page draws its thin strokes as straight segments with flat ends,
    // one drawRawPoints call per path: a stroked path with joins costs far
    // more to render on the web.
    if (geometry.graticule case final graticule?) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        graticule,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0
          ..color = (dark ? Colors.white : const Color(0xFF475569)).withValues(
            alpha: ink(0.14, 0.55),
          ),
      );
    }
    canvas.drawPath(geometry.land, Paint()..color = landColor);

    // Voronoi cells: one path for each region color (the cells never
    // overlap).
    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: region, value: cells)
        in geometry.cellsByRegion.entries) {
      fillPaint.color = _regionColors[region].withValues(
        alpha: compact ? 0.14 : 0.11,
      );
      canvas.drawPath(cells, fillPaint);
    }
    if (geometry.activeCell case final activeCell?) {
      canvas.drawPath(
        activeCell,
        fillPaint..color = colorScheme.primary.withValues(alpha: 0.36),
      );
    }
    if (geometry.cellEdges case final cellEdges?) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        cellEdges,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.75
          ..color = (dark ? Colors.white : const Color(0xFF1E293B)).withValues(
            alpha: 0.25,
          ),
      );
    }

    // Great-circle arcs radiating from the active hub. The page keeps one
    // draw for each arc, so overlapping translucent arcs keep their alpha;
    // the thumbnail draws them all as one path.
    final arcColor = dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
    if (geometry.arcs case final arcs?) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 2.0 : 3.2
        ..strokeCap = StrokeCap.round
        ..color = arcColor.withValues(alpha: 0.22);
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.45
        ..strokeCap = StrokeCap.round
        ..color = arcColor.withValues(alpha: compact ? ink(0.9, 0.9) : 0.9);
      for (final arcPath in arcs) {
        canvas
          ..drawPath(arcPath, glowPaint)
          ..drawPath(arcPath, arcPaint);
      }
    }

    // Airport markers: one path for each color.
    final dotPaint = Paint();
    for (final MapEntry(key: region, value: dots)
        in geometry.dotsByRegion.entries) {
      canvas.drawPath(dots, dotPaint..color = _regionColors[region]);
    }
    canvas.drawPath(
      geometry.destDots,
      dotPaint..color = const Color(0xFFFBBF24),
    );
    final dotR = compact ? 1.5 : 2.6;
    if (geometry.activePos case final pos?) {
      canvas
        ..drawCircle(
          pos,
          dotR * 3.2,
          Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.32),
        )
        ..drawCircle(pos, dotR * 1.7, Paint()..color = const Color(0xFFF59E0B))
        ..drawCircle(
          pos,
          dotR * 1.7,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = Colors.white,
        );
    }

    // Labels of the active hub and its destinations.
    if (!compact) {
      final activeRoutes = _routesForHub(activeIdx).toSet();
      for (var i = 0; i < geometry.pts.length; i++) {
        final hubIdx = geometry.visIndices[i];
        final isActive = hubIdx == activeIdx;
        final isDest = showRoutes && activeRoutes.contains(hubIdx);
        if (!isActive && !isDest) continue;
        final (x, y) = geometry.pts[i];
        final tp = TextPainter(
          text: TextSpan(
            text: _worldHubs[hubIdx].iata,
            style: TextStyle(
              fontSize: isActive ? 10.5 : 9.0,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontFamily: 'monospace',
              color: dark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 5, y - tp.height / 2));
      }
    }

    canvas.restore();
    final spherePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.4
      ..color = colorScheme.onSurface.withValues(
        alpha: compact ? ink(0.48, 0.9) : 0.48,
      );
    if (geometry.sphereEdge case final sphereEdge?) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        sphereEdge,
        spherePaint..strokeCap = StrokeCap.butt,
      );
    } else {
      canvas.drawPath(spherePath, spherePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WorldAirportsVoronoiPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      selectedHub != oldDelegate.selectedHub ||
      showVoronoi != oldDelegate.showVoronoi ||
      showRoutes != oldDelegate.showRoutes ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
