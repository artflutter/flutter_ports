// Original code, not ported from D3: flutter_d3_geo_port interactive demo.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:material_ui/material_ui.dart';

const double _earthRadiusKm = 6371.0088;

// The stroke widths of the map layers. Each stroke is drawn as filled
// geometry (`_StrokeOutline`), so a scroll frame draws cached fill paths.
const double _sphereStrokeWidth = 1.25;
const double _graticuleStrokeWidth = 0.75;
const double _landStrokeWidth = 0.9;
const double _tissotStrokeWidth = 1.1;
const double _arcStrokeWidth = 2.5;

enum _GeoProjectionKind(final String label) {
  orthographic('Orthographic'),
  naturalEarth1('NaturalEarth1'),
  equalEarth('EqualEarth'),
  mercator('Mercator'),
  stereographic('Stereographic'),
  albers('Albers'),
  conicEqualArea('ConicEqualArea'),
}

final class const _City(final String name, final d3g.GeoPosition coords);

const List<_City> _cities = <_City>[
  _City('San Francisco', (-122.4194, 37.7749)),
  _City('New York', (-74.0060, 40.7128)),
  _City('London', (-0.1276, 51.5072)),
  _City('Tokyo', (139.6917, 35.6895)),
  _City('Sydney', (151.2093, -33.8688)),
  _City('Rio de Janeiro', (-43.1729, -22.9068)),
  _City('Cape Town', (18.4241, -33.9249)),
  _City('Reykjavik', (-21.9426, 64.1466)),
];

/// Lightweight embedded Natural Earth low-res landmass polygons (clockwise
/// spherical winding).
const d3g.GeoMultiPolygon _worldLand = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    // North America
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
    // Greenland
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
    // Cuba
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(-85, 22), (-80, 23), (-74, 20), (-82, 21), (-85, 22)],
    ],
    // South America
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
    // Africa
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
    // Madagascar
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
    // Eurasia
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
    // Great Britain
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
    // Iceland
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-24, 65),
        (-18, 66),
        (-14, 65),
        (-19, 63.5),
        (-24, 65),
      ],
    ],
    // Japan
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
    // Australia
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
    // New Zealand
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
    // Sumatra & Java
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (95, 5),
        (100, 1),
        (106, -6),
        (114, -8),
        (105, -7),
        (99, -1),
        (95, 5),
      ],
    ],
    // Borneo
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (109, 1),
        (117, 6),
        (119, 1),
        (116, -3),
        (110, -3),
        (109, 1),
      ],
    ],
    // New Guinea
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (132, -1),
        (141, -3),
        (150, -10),
        (142, -9),
        (135, -5),
        (132, -1),
      ],
    ],
    // Antarctica (true spherical ring enclosing the South Pole, no ±180° seam)
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-160, -74),
        (-120, -73),
        (-80, -73),
        (-60, -64),
        (-40, -72),
        (0, -70),
        (40, -68),
        (80, -67),
        (120, -67),
        (165, -72),
        (-160, -74),
      ],
    ],
  ],
);

/// Interactive showcase for `flutter_d3_geo_port`: live drag-to-rotate 3D
/// Orthographic globe & world map projections, graticule & Tissot `geoCircle`
/// overlays, and great-circle `geoDistance` / `geoInterpolate` city routes
/// drawn directly via `UiPathContext`.
class const GeoDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-geo` demo page.
  this;

  @override
  State<GeoDemoPage> createState() => _GeoDemoPageState();
}

class _GeoDemoPageState()
    extends State<GeoDemoPage>
    with SingleTickerProviderStateMixin {
  _GeoProjectionKind _kind = _GeoProjectionKind.orthographic;
  bool _autoSpin = false;
  bool _showGraticule = true;
  bool _showTissot = false;
  double _circleRadius = 15;
  int _cityA = 0; // San Francisco
  int _cityB = 3; // Tokyo

  /// The rotation `(lon, lat)`. A drag or a spin tick changes only this, so
  /// only the map and the rotation chip rebuild, not the whole page.
  final ValueNotifier<(double, double)> _rotation = ValueNotifier((10, -22));

  late final AnimationController _spinController =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))
        ..addListener(() {
          if (!mounted || !_autoSpin) return;
          final (lon, lat) = _rotation.value;
          var next = (lon + 0.45) % 360;
          if (next > 180) next -= 360;
          _rotation.value = (next, lat);
        });

  final d3g.GeoMultiLineString _graticule = d3g.geoGraticule10();

  // One projection, one geoPath and one path context for the page, so the
  // stream caches of the library hit across the layers of a scene.
  d3g.GeoProjection? _projection;
  _GeoProjectionKind? _projectionKind;
  final d3g.GeoPath _pathGen = d3g.geoPath();
  final d3p.UiPathContext _ctx = d3p.UiPathContext();

  // The projected scene, rebuilt only when one of its inputs changes.
  _GeoScene? _scene;
  Object? _sceneKey;

  // The laid-out city labels, by city name and brightness.
  final Map<(String, bool), TextPainter> _labels = {};

  // A web font that loads late changes the metrics: the labels lay out again.
  void _onSystemFontsChange() {
    for (final label in _labels.values) {
      label.dispose();
    }
    setState(_labels.clear);
  }

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onSystemFontsChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible) {
      if (_spinController.isAnimating) {
        _spinController.stop(canceled: false);
      }
    } else if (_autoSpin && !_spinController.isAnimating) {
      _spinController.repeat();
    }
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onSystemFontsChange);
    _spinController.dispose();
    _rotation.dispose();
    for (final label in _labels.values) {
      label.dispose();
    }
    super.dispose();
  }

  void _toggleSpin(bool value) {
    setState(() {
      _autoSpin = value;
      if (value) {
        _spinController.repeat();
      } else {
        _spinController.stop();
      }
    });
  }

  d3g.GeoProjection _projectionFor(Size size) {
    final w = size.width;
    final h = size.height;
    final minDim = math.min(w, h);
    const pad = 16.0;
    final extent = ((pad, pad), (w - pad, h - pad));
    final (rotLon, rotLat) = _rotation.value;

    var p = _projection;
    if (p == null || _projectionKind != _kind) {
      p = _projection = switch (_kind) {
        _GeoProjectionKind.orthographic => d3g.geoOrthographic(),
        _GeoProjectionKind.naturalEarth1 => d3g.geoNaturalEarth1(),
        _GeoProjectionKind.equalEarth => d3g.geoEqualEarth(),
        _GeoProjectionKind.mercator => d3g.geoMercator(),
        _GeoProjectionKind.stereographic => d3g.geoStereographic(),
        _GeoProjectionKind.albers => d3g.geoAlbers(),
        _GeoProjectionKind.conicEqualArea =>
          d3g.geoConicEqualArea()..parallels = const (20, 60),
      };
      _projectionKind = _kind;
      _pathGen.projection = p;
    }

    switch (_kind) {
      case _GeoProjectionKind.orthographic:
        p
          ..rotate = (rotLon, rotLat, 0)
          ..translate = (w / 2, h / 2)
          ..scale = minDim * 0.43;
      case _GeoProjectionKind.naturalEarth1:
      case _GeoProjectionKind.equalEarth:
        p
          ..rotate = (rotLon, 0, 0)
          ..fitExtent(extent, const d3g.GeoSphere());
      case _GeoProjectionKind.mercator:
        p
          ..rotate = (rotLon, 0, 0)
          ..translate = (w / 2, h / 2)
          ..scale = minDim * 0.165
          ..clipExtent = extent;
      case _GeoProjectionKind.stereographic:
        p
          ..rotate = (rotLon, rotLat, 0)
          ..translate = (w / 2, h / 2)
          ..scale = minDim * 0.34
          ..clipExtent = extent;
      case _GeoProjectionKind.albers:
        p
          ..rotate = (rotLon + 96, 0, 0)
          ..translate = (w / 2, h / 2)
          ..scale = minDim * 0.48
          ..clipExtent = extent;
      case _GeoProjectionKind.conicEqualArea:
        p
          ..rotate = (rotLon, 0, 0)
          ..translate = (w / 2, h / 2)
          ..scale = minDim * 0.34
          ..clipExtent = extent;
    }
    return p;
  }

  /// Streams [object] through the projection into a new [Path], and into
  /// [outline] when given.
  Path _trace(d3g.GeoJsonObject object, [_StrokeOutline? outline]) {
    _ctx.reset();
    if (outline == null) {
      _pathGen.draw(object, _ctx);
    } else {
      outline.forward = _ctx;
      _pathGen.draw(object, outline);
      outline
        ..finish()
        ..forward = null;
    }
    return Path.from(_ctx.path);
  }

  /// Streams [object] through the projection into the filled stroke outline
  /// of [width] only.
  Path _outline(
    d3g.GeoJsonObject object,
    double width, {
    bool roundCaps = false,
  }) {
    final outline = _StrokeOutline(width, roundCaps: roundCaps);
    _pathGen.draw(object, outline);
    return (outline..finish()).path;
  }

  /// The projected scene for [size] and the current inputs, from the cache
  /// when no input changed.
  _GeoScene _sceneFor(Size size) {
    final (rotLon, rotLat) = _rotation.value;
    final key = (
      _kind,
      rotLon,
      rotLat,
      size,
      _showGraticule,
      _showTissot,
      _circleRadius,
      _cityA,
      _cityB,
    );
    final cached = _scene;
    if (cached != null && key == _sceneKey) return cached;

    final projection = _projectionFor(size);
    final fromCity = _cities[_cityA];
    final toCity = _cities[_cityB];

    final sphereOutline = _StrokeOutline(_sphereStrokeWidth);
    final sphere = _trace(const d3g.GeoSphere(), sphereOutline);
    final graticule = _showGraticule
        ? _outline(_graticule, _graticuleStrokeWidth)
        : null;
    final landOutline = _StrokeOutline(_landStrokeWidth);
    final land = _trace(_worldLand, landOutline);
    final tissot = <(Path, Path)>[];
    if (_showTissot) {
      final circleGen = d3g.geoCircle(radius: _circleRadius, precision: 6);
      // Selected city range circle + classic Tissot grid
      final centers = <d3g.GeoPosition>[
        fromCity.coords,
        toCity.coords,
        const (-90, 0),
        const (0, 0),
        const (90, 0),
        const (0, 45),
        const (0, -45),
      ];
      for (final c in centers) {
        circleGen.center = c;
        final outline = _StrokeOutline(_tissotStrokeWidth);
        tissot.add((_trace(circleGen(), outline), outline.path));
      }
    }

    final interp = d3g.geoInterpolate(fromCity.coords, toCity.coords);
    const steps = 64;
    final arcCoords = <d3g.GeoPosition>[
      for (var i = 0; i <= steps; ++i) interp(i / steps),
    ];
    final arc = _outline(
      d3g.GeoLineString(arcCoords),
      _arcStrokeWidth,
      roundCaps: true,
    );

    // City markers, clipped by the projection stream (hidden on the far
    // side of the globe).
    d3g.GeoPosition? projected;
    final pointStream = projection.stream(
      d3g.GeoStreamCallbacks(point: (x, y, [z]) => projected = (x, y)),
    );
    final markers = <(Offset, _City)>[];
    for (final city in _cities) {
      projected = null;
      d3g.geoStream(d3g.GeoPoint(city.coords), pointStream);
      final pos = projected;
      if (pos == null) continue;
      markers.add((Offset(pos.$1, pos.$2), city));
    }

    _sceneKey = key;
    return _scene = _GeoScene(
      projection: projection,
      sphere: sphere,
      sphereOutline: sphereOutline.path,
      graticule: graticule,
      land: land,
      landOutline: landOutline.path,
      tissot: tissot,
      arc: arc,
      markers: markers,
      fromCity: fromCity,
      toCity: toCity,
    );
  }

  TextPainter _label(String name, bool isDark) =>
      _labels.putIfAbsent((name, isDark), () {
        return TextPainter(
          text: TextSpan(
            text: name,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              shadows: [
                Shadow(
                  color: isDark ? Colors.black : Colors.white,
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
      });

  void _handleTap(Offset localPos, Size size) {
    final proj = _sceneFor(size).projection;
    var bestIdx = -1;
    var bestDist = 26.0;
    for (var i = 0; i < _cities.length; ++i) {
      final p = proj(_cities[i].coords);
      if (p == null) continue;
      final d = (Offset(p.$1, p.$2) - localPos).distance;
      if (d < bestDist) {
        bestDist = d;
        bestIdx = i;
      }
    }
    if (bestIdx >= 0 && bestIdx != _cityB) {
      setState(() {
        _cityA = _cityB;
        _cityB = bestIdx;
      });
    }
  }

  void _selectCityChip(int index) {
    if (index == _cityB) return;
    setState(() {
      _cityA = _cityB;
      _cityB = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fromCity = _cities[_cityA];
    final toCity = _cities[_cityB];
    final distRad = d3g.geoDistance(fromCity.coords, toCity.coords);
    final distKm = distRad * _earthRadiusKm;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Interactive World Projections, 3D Globe & Spherical Geometry',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Drag to rotate the sphere, switch between 7 built-in projections, '
          'toggle graticule and geoCircle overlays, and click any two cities '
          'to inspect their great-circle geoInterpolate route — rendered '
          'directly to Flutter Canvas via UiPathContext.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final kind in _GeoProjectionKind.values)
                      ChoiceChip(
                        label: Text(kind.label),
                        selected: _kind == kind,
                        onSelected: (_) => setState(() => _kind = kind),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilterChip(
                      label: const Text('Graticule'),
                      selected: _showGraticule,
                      onSelected: (v) => setState(() => _showGraticule = v),
                    ),
                    FilterChip(
                      label: const Text('Tissot / Circles'),
                      selected: _showTissot,
                      onSelected: (v) => setState(() => _showTissot = v),
                    ),
                    FilterChip(
                      label: const Text('Auto-spin'),
                      selected: _autoSpin,
                      onSelected: _toggleSpin,
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reset rotation'),
                      onPressed: () => _rotation.value = (10, -22),
                    ),
                  ],
                ),
                if (_showTissot) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Circle radius: ${_circleRadius.round()}°',
                        style: theme.textTheme.labelLarge,
                      ),
                      Expanded(
                        child: Slider(
                          value: _circleRadius,
                          min: 5,
                          max: 45,
                          divisions: 40,
                          onChanged: (v) => setState(() => _circleRadius = v),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = math.min<double>(
                      460,
                      math.max<double>(300, width * 0.55),
                    );
                    final size = Size(width, height);
                    final isDark = scheme.brightness == Brightness.dark;
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          final (lon, lat) = _rotation.value;
                          var nextLon = (lon + details.delta.dx * 0.35) % 360;
                          if (nextLon > 180) nextLon -= 360;
                          _rotation.value = (
                            nextLon,
                            (lat - details.delta.dy * 0.35).clamp(-85.0, 85.0),
                          );
                        },
                        onTapUp: (details) =>
                            _handleTap(details.localPosition, size),
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: RepaintBoundary(
                            child: ValueListenableBuilder<(double, double)>(
                              valueListenable: _rotation,
                              builder: (context, _, _) => CustomPaint(
                                painter: _GeoMapPainter(
                                  scene: _sceneFor(size),
                                  fromLabel: _label(fromCity.name, isDark),
                                  toLabel: _label(toCity.name, isDark),
                                  scheme: scheme,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      avatar: Icon(
                        Icons.flight_takeoff,
                        size: 16,
                        color: scheme.primary,
                      ),
                      label: Text('${fromCity.name} → ${toCity.name}'),
                    ),
                    Chip(
                      avatar: Icon(
                        Icons.straighten,
                        size: 16,
                        color: scheme.secondary,
                      ),
                      label: Text(
                        '${distKm.round()} km '
                        '(${distRad.toStringAsFixed(3)} rad)',
                      ),
                    ),
                    ValueListenableBuilder<(double, double)>(
                      valueListenable: _rotation,
                      builder: (context, rotation, _) => Chip(
                        label: Text(
                          'Rotate: (${rotation.$1.round()}°, '
                          '${rotation.$2.round()}°)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < _cities.length; ++i)
                      ActionChip(
                        avatar: Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: (i == _cityA || i == _cityB)
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        label: Text(_cities[i].name),
                        side: (i == _cityA || i == _cityB)
                            ? BorderSide(color: scheme.primary, width: 1.5)
                            : null,
                        onPressed: () => _selectCityChip(i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The projected geometry of one map state: the paths and the visible city
/// markers, ready to draw.
///
/// Each stroke of the map is a fill path of its outline (`_StrokeOutline`):
/// [sphereOutline], [graticule], [landOutline], the second path of each
/// [tissot] circle and [arc]. The scene keeps the paths, so each paint draws
/// the same Path objects.
final class _GeoScene({
  required final d3g.GeoProjection projection,
  required final Path sphere,
  required final Path sphereOutline,
  required final Path? graticule,
  required final Path land,
  required final Path landOutline,
  required final List<(Path, Path)> tissot,
  required final Path arc,
  required final List<(Offset, _City)> markers,
  required final _City fromCity,
  required final _City toCity,
});

final class _GeoMapPainter({
  required final _GeoScene scene,
  required final TextPainter fromLabel,
  required final TextPainter toLabel,
  required final ColorScheme scheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final isDark = scheme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0B1120) : const Color(0xFFF1F5F9);
    final oceanColor = isDark
        ? const Color(0xFF102A43)
        : const Color(0xFFDCEEFB);
    final landFill = isDark ? const Color(0xFF2D6A4F) : const Color(0xFF52B788);
    final landStroke = isDark
        ? const Color(0xFF95D5B2)
        : const Color(0xFF1B4332);
    final gratColor = (isDark ? Colors.white : const Color(0xFF334155))
        .withValues(alpha: 0.22);

    canvas
      ..drawRect(Offset.zero & size, Paint()..color = bgColor)
      // 1. Sphere (ocean backdrop + horizon outline)
      ..drawPath(scene.sphere, Paint()..color = oceanColor)
      ..drawPath(scene.sphereOutline, Paint()..color = scheme.outline);

    // 2. Graticule
    final graticule = scene.graticule;
    if (graticule != null) {
      canvas.drawPath(graticule, Paint()..color = gratColor);
    }

    // 3. Embedded Natural Earth low-res landmass polygons
    canvas
      ..drawPath(scene.land, Paint()..color = landFill)
      ..drawPath(scene.landOutline, Paint()..color = landStroke);

    // 4. Optional Tissot / spherical geoCircle radius overlays. Each circle
    // draws its fill and then its outline, in order: the translucent fills
    // overlap.
    if (scene.tissot.isNotEmpty) {
      final tissotFill = Paint()
        ..color = scheme.tertiary.withValues(alpha: 0.20);
      final tissotStroke = Paint()..color = scheme.tertiary;
      for (final (fill, outline) in scene.tissot) {
        canvas
          ..drawPath(fill, tissotFill)
          ..drawPath(outline, tissotStroke);
      }
    }

    // 5. Great-circle geoInterpolate flight path between clicked cities
    canvas.drawPath(scene.arc, Paint()..color = scheme.error);

    // 6. Clickable city markers (clipped automatically via geoPath/stream)
    final markerPaint = Paint()..color = scheme.primary;
    final selectedPaint = Paint()..color = scheme.error;
    final ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (final (pos, city) in scene.markers) {
      final isFrom = city.name == scene.fromCity.name;
      final isSelected = isFrom || city.name == scene.toCity.name;
      final r = isSelected ? 6.0 : 4.0;
      canvas
        ..drawCircle(pos, r, isSelected ? selectedPaint : markerPaint)
        ..drawCircle(pos, r, ringPaint);
      if (isSelected) {
        (isFrom ? fromLabel : toLabel).paint(canvas, pos + const Offset(8, -7));
      }
    }
  }

  @override
  bool shouldRepaint(_GeoMapPainter oldDelegate) =>
      !identical(scene, oldDelegate.scene) ||
      !identical(fromLabel, oldDelegate.fromLabel) ||
      !identical(toLabel, oldDelegate.toLabel) ||
      scheme != oldDelegate.scheme;
}

/// A [d3p.CanvasPath] that builds the outline of a stroke of [width] of the
/// lines streamed into it as one fill [path]: a quad for each segment, a
/// miter join (miter limit 4, else a bevel, as the default [Paint]) at each
/// bend that shows, and round caps at the ends of open lines when
/// [roundCaps] is set (else butt caps).
///
/// Skia keeps the triangles of a fill path across frames; a stroked path pays
/// its stroke on each frame. Each part is added clockwise, so the nonzero
/// fill is the union of the parts, as a stroke is.
///
/// Each call also goes to [forward] when set, so one stream builds a fill
/// path and its outline.
final class _StrokeOutline(final double width, {final bool roundCaps = false})
    implements d3p.CanvasPath {
  /// The filled outline.
  final Path path = Path();

  /// The context that gets each call too.
  d3p.CanvasPath? forward;

  final List<double> _xs = [];
  final List<double> _ys = [];

  /// Adds the open line in progress.
  void finish() => _flush(closed: false);

  @override
  void moveTo(double x, double y) {
    forward?.moveTo(x, y);
    if (!x.isFinite || !y.isFinite) return;
    _flush(closed: false);
    _xs.add(x);
    _ys.add(y);
  }

  @override
  void lineTo(double x, double y) {
    forward?.lineTo(x, y);
    if (!x.isFinite || !y.isFinite) return;
    final n = _xs.length;
    if (n > 0 && _xs[n - 1] == x && _ys[n - 1] == y) return;
    _xs.add(x);
    _ys.add(y);
  }

  @override
  void closePath() {
    forward?.closePath();
    _flush(closed: true);
  }

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) =>
      throw UnsupportedError('geoPath streams only lines here');

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) => throw UnsupportedError('geoPath streams only lines here');

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('geoPath streams only lines here');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) => throw UnsupportedError('geoPath streams only lines here');

  @override
  void rect(double x, double y, double w, double h) =>
      throw UnsupportedError('geoPath streams only lines here');

  void _flush({required bool closed}) {
    final xs = _xs;
    final ys = _ys;
    var n = xs.length;
    if (closed && n > 1 && xs[n - 1] == xs[0] && ys[n - 1] == ys[0]) n--;
    if (n < 2) {
      xs.clear();
      ys.clear();
      return;
    }
    final hw = width / 2;
    final segments = closed ? n : n - 1;
    final ux = Float64List(segments);
    final uy = Float64List(segments);
    for (var i = 0; i < segments; ++i) {
      final j = i + 1 == n ? 0 : i + 1;
      final dx = xs[j] - xs[i];
      final dy = ys[j] - ys[i];
      final len = math.sqrt(dx * dx + dy * dy);
      final ax = ux[i] = dx / len;
      final ay = uy[i] = dy / len;
      // The left normal (-ay, ax) by hw: p0 - n, p1 - n, p1 + n, p0 + n is
      // clockwise.
      final nx = -ay * hw;
      final ny = ax * hw;
      path.addPolygon([
        Offset(xs[i] - nx, ys[i] - ny),
        Offset(xs[j] - nx, ys[j] - ny),
        Offset(xs[j] + nx, ys[j] + ny),
        Offset(xs[i] + nx, ys[i] + ny),
      ], true);
    }
    for (var k = closed ? 0 : 1; k < (closed ? n : n - 1); ++k) {
      final incoming = k == 0 ? segments - 1 : k - 1;
      _join(xs[k], ys[k], ux[incoming], uy[incoming], ux[k], uy[k], hw);
    }
    if (roundCaps && !closed) {
      path
        ..addOval(Rect.fromCircle(center: Offset(xs[0], ys[0]), radius: hw))
        ..addOval(
          Rect.fromCircle(center: Offset(xs[n - 1], ys[n - 1]), radius: hw),
        );
    }
    xs.clear();
    ys.clear();
  }

  /// Fills the outer wedge of the bend at (x, y) from the unit direction
  /// (ax, ay) to (bx, by).
  void _join(
    double x,
    double y,
    double ax,
    double ay,
    double bx,
    double by,
    double hw,
  ) {
    final cross = ax * by - ay * bx;
    final dot = ax * bx + ay * by;
    // The wedge of a slight bend covers less than 1/100 of a pixel.
    if (dot > 0 && hw * hw * cross.abs() < 0.01) return;
    // The outer side is the right side of a left turn.
    final s = cross > 0 ? -hw : hw;
    final pa = Offset(x - ay * s, y + ax * s);
    final pb = Offset(x - by * s, y + bx * s);
    final v = Offset(x, y);
    // Miter while its length is at most 4 widths: 1 / cos(turn / 2) <= 4.
    final points = 1 + dot >= 0.125
        ? [
            v,
            pa,
            Offset(
              x - (ay + by) * s / (1 + dot),
              y + (ax + bx) * s / (1 + dot),
            ),
            pb,
          ]
        : [v, pa, pb];
    var area = 0.0;
    for (var i = 0; i < points.length; ++i) {
      final p = points[i];
      final q = points[(i + 1) % points.length];
      area += p.dx * q.dy - q.dx * p.dy;
    }
    path.addPolygon(area < 0 ? points.reversed.toList() : points, true);
  }
}
