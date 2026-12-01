// Original code, not ported from D3: Spilhaus shoreline map (@d3/spilhaus-shoreline-map).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart' as d3c;
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

/// Canonical Spilhaus world-ocean rotation centering near the Southern Indian /
/// Antarctic ocean opposite North America so the Pacific, Atlantic, Indian, and
/// Southern oceans unify into one continuous body.
const double _spilhausLambda = -66.95;
const double _spilhausPhi = 49.56;
const double _spilhausGamma = -40.18;

const double _earthRadiusKm = 6371;

/// Simplified Natural Earth low-resolution landmasses (clockwise spherical
/// winding for d3-geo).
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
    // Sumatra & Java
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (95, 5),
        (100, 2),
        (105, -6),
        (114, -8),
        (114, -7),
        (105, -4),
        (97, 3),
        (95, 5),
      ],
    ],
    // Borneo
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (109, 1),
        (116, 6),
        (119, 1),
        (116, -3),
        (110, -3),
        (109, 1),
      ],
    ],
    // New Guinea
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (131, -1),
        (141, -3),
        (150, -10),
        (145, -8),
        (135, -5),
        (131, -1),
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
    // Antarctica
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

final d3g.GeoMultiLineString _graticule = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

/// Precomputed unit-sphere coastline samples (3D `(x, y, z)` flattened) for
/// ultra-fast spherical geodesic distance-to-shoreline field evaluation.
final Float64List _coastUnitPoints = _buildCoastUnitPoints();

Float64List _buildCoastUnitPoints() {
  final pts = <double>[];
  for (final polygon in _worldLand.coordinates) {
    for (final ring in polygon) {
      for (var i = 0; i < ring.length - 1; i++) {
        final a = ring[i];
        final b = ring[i + 1];
        final dLon = (b.$1 - a.$1).abs();
        final dLat = (b.$2 - a.$2).abs();
        final steps = math.max(1, ((dLon + dLat) / 7.5).ceil());
        for (var s = 0; s < steps; s++) {
          final t = s / steps;
          final lon = (a.$1 + (b.$1 - a.$1) * t) * math.pi / 180;
          final lat = (a.$2 + (b.$2 - a.$2) * t) * math.pi / 180;
          final cl = math.cos(lat);
          pts
            ..add(cl * math.cos(lon))
            ..add(cl * math.sin(lon))
            ..add(math.sin(lat));
        }
      }
    }
  }
  return Float64List.fromList(pts);
}

double _shorelineDistanceKm(double lonDeg, double latDeg) {
  final lon = lonDeg * math.pi / 180;
  final lat = latDeg * math.pi / 180;
  final cl = math.cos(lat);
  final px = cl * math.cos(lon);
  final py = cl * math.sin(lon);
  final pz = math.sin(lat);

  var maxDot = -1.0;
  final n = _coastUnitPoints.length;
  for (var i = 0; i < n; i += 3) {
    final dot =
        px * _coastUnitPoints[i] +
        py * _coastUnitPoints[i + 1] +
        pz * _coastUnitPoints[i + 2];
    if (dot > maxDot) maxDot = dot;
  }
  final clamped = maxDot.clamp(-1.0, 1.0);
  return math.acos(clamped) * _earthRadiusKm;
}

enum _SpilhausPalette(final String label) {
  gnBu('GnBu'),
  ylGnBu('YlGnBu'),
  blues('Blues'),
  viridis('Viridis'),
  cividis('Cividis'),
}

Color Function(double) _oceanInterpolator(_SpilhausPalette p) => switch (p) {
  _SpilhausPalette.gnBu => interpolateGnBu.toUiColorInterpolator(),
  _SpilhausPalette.ylGnBu => interpolateYlGnBu.toUiColorInterpolator(),
  _SpilhausPalette.blues => interpolateBlues.toUiColorInterpolator(),
  _SpilhausPalette.viridis => interpolateViridis.toUiColorInterpolator(),
  _SpilhausPalette.cividis => interpolateCividis.toUiColorInterpolator(),
};

enum _FrameShape(final String label) {
  square('Spilhaus Square'),
  disc('Ocean Disc'),
}

const List<double> _contourThresholds = <double>[
  180,
  420,
  700,
  1020,
  1380,
  1780,
  2220,
  2700,
];

d3g.GeoProjection _buildSpilhausProjection({
  required Rect frameRect,
  required _FrameShape frameShape,
  required double lambda,
  required double phi,
  required double gamma,
}) {
  if (frameShape == _FrameShape.square) {
    // Oblique stereographic ocean-centered projection cropped cleanly to the
    // iconic Spilhaus square frame so continents form the outer border.
    final side = math.min(frameRect.width, frameRect.height);
    return d3g.geoStereographic()
      ..rotate = (lambda, phi, gamma)
      ..clipAngle = 154
      ..scale = side * 0.255
      ..translate = (frameRect.center.dx, frameRect.center.dy);
  }
  return d3g.geoAzimuthalEqualArea()
    ..rotate = (lambda, phi, gamma)
    ..fitExtent((
      (frameRect.left, frameRect.top),
      (frameRect.right, frameRect.bottom),
    ), _sphere);
}

final class _ContourLayerCache() {
  String key = '';
  List<(double, Path)> bands = <(double, Path)>[];

  /// The outlines of every band merged into one path, stroked once.
  Path bandEdges = Path();
  Path landPath = Path();
  Path graticulePath = Path();
  Path spherePath = Path();
}

void _ensureContourCache({
  required _ContourLayerCache cache,
  required Rect frameRect,
  required _FrameShape frameShape,
  required double lambda,
  required double phi,
  required double gamma,
  required int gridN,
}) {
  final key =
      '${frameRect.width.round()}x${frameRect.height.round()}|$frameShape|'
      '${lambda.toStringAsFixed(1)}|${phi.toStringAsFixed(1)}|'
      '${gamma.toStringAsFixed(1)}|$gridN';
  if (cache.key == key) return;
  cache.key = key;

  final proj = _buildSpilhausProjection(
    frameRect: frameRect,
    frameShape: frameShape,
    lambda: lambda,
    phi: phi,
    gamma: gamma,
  );
  final pathGen = d3g.geoPath(proj);
  cache
    ..landPath = pathGen.toUiPath(_worldLand)
    ..graticulePath = pathGen.toUiPath(_graticule)
    ..spherePath = pathGen.toUiPath(_sphere);

  final values = Float64List(gridN * gridN);
  final cellW = frameRect.width / gridN;
  final cellH = frameRect.height / gridN;

  for (var gy = 0; gy < gridN; gy++) {
    final py = frameRect.top + (gy + 0.5) * cellH;
    for (var gx = 0; gx < gridN; gx++) {
      final px = frameRect.left + (gx + 0.5) * cellW;
      final geo = proj.invert((px, py));
      if (geo == null || !geo.$1.isFinite || !geo.$2.isFinite) {
        values[gy * gridN + gx] = 0;
      } else {
        values[gy * gridN + gx] = _shorelineDistanceKm(geo.$1, geo.$2);
      }
    }
  }

  final generator = d3c.contours(
    size: (gridN, gridN),
    thresholdsValues: _contourThresholds,
  );
  final polys = generator(values);
  final bands = <(double, Path)>[];
  for (final mp in polys) {
    final uiPath = Path();
    for (final polygon in mp.coordinates) {
      for (final ring in polygon) {
        if (ring.isEmpty) continue;
        final (x0, y0) = ring[0];
        uiPath.moveTo(frameRect.left + x0 * cellW, frameRect.top + y0 * cellH);
        for (var i = 1; i < ring.length; i++) {
          final (xi, yi) = ring[i];
          uiPath.lineTo(
            frameRect.left + xi * cellW,
            frameRect.top + yi * cellH,
          );
        }
        uiPath.close();
      }
    }
    bands.add((mp.value, uiPath));
  }
  final bandEdges = Path();
  for (final (_, bandPath) in bands) {
    bandEdges.addPath(bandPath, Offset.zero);
  }
  cache
    ..bands = bands
    ..bandEdges = bandEdges;
}

final _ContourLayerCache _thumbCache = _ContourLayerCache();

/// Kept across page visits: the default view at one size is computed once.
final _ContourLayerCache _pageCache = _ContourLayerCache();

/// Live miniature thumbnail for the Spilhaus shoreline map gallery card.
class const SpilhausShorelineMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SpilhausShorelineMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SpilhausPainter(
        cache: _thumbCache,
        frameShape: _FrameShape.square,
        palette: _SpilhausPalette.ylGnBu,
        lambda: _spilhausLambda,
        phi: _spilhausPhi,
        gamma: _spilhausGamma,
        showGraticule: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Spilhaus ocean-centric shoreline contour map
/// (`@d3/spilhaus-shoreline-map`).
class const SpilhausShorelineMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SpilhausShorelineMapPage].
  this;

  @override
  State<SpilhausShorelineMapPage> createState() =>
      _SpilhausShorelineMapPageState();
}

class _SpilhausShorelineMapPageState() extends State<SpilhausShorelineMapPage> {
  final _ContourLayerCache _cache = _pageCache;

  _FrameShape _frameShape = _FrameShape.square;
  _SpilhausPalette _palette = _SpilhausPalette.ylGnBu;
  double _lambda = _spilhausLambda;
  double _phi = _spilhausPhi;
  double _gamma = _spilhausGamma;
  bool _showGraticule = true;
  String? _hoverText;

  void _resetView() {
    setState(() {
      _lambda = _spilhausLambda;
      _phi = _spilhausPhi;
      _gamma = _spilhausGamma;
    });
  }

  Rect _frameForSize(Size size) {
    const pad = 18.0;
    final side = math.max<double>(
      60,
      math.min(size.width - pad * 2, size.height - pad * 2),
    );
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
  }

  void _inspectHover(Offset? pos, Size size) {
    if (pos == null) {
      if (_hoverText != null) setState(() => _hoverText = null);
      return;
    }
    final frame = _frameForSize(size);
    if (!frame.contains(pos)) {
      if (_hoverText != null) setState(() => _hoverText = null);
      return;
    }
    final proj = _buildSpilhausProjection(
      frameRect: frame,
      frameShape: _frameShape,
      lambda: _lambda,
      phi: _phi,
      gamma: _gamma,
    );
    final geo = proj.invert((pos.dx, pos.dy));
    if (geo == null || !geo.$1.isFinite || !geo.$2.isFinite) {
      if (_hoverText != null) setState(() => _hoverText = null);
      return;
    }
    final (lon, lat) = geo;
    final isLand = d3g.geoContains(_worldLand, geo);
    final distKm = isLand ? 0 : _shorelineDistanceKm(lon, lat).round();
    final lonStr = '${lon.abs().toStringAsFixed(1)}°${lon >= 0 ? 'E' : 'W'}';
    final latStr = '${lat.abs().toStringAsFixed(1)}°${lat >= 0 ? 'N' : 'S'}';
    final next = isLand
        ? '$latStr, $lonStr · Continental landmass'
        : '$latStr, $lonStr · World Ocean ($distKm km from nearest shore)';
    if (next != _hoverText) {
      setState(() => _hoverText = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Frame', style: labelStyle),
              for (final f in _FrameShape.values)
                ChoiceChip(
                  label: Text(f.label),
                  selected: _frameShape == f,
                  onSelected: (_) => setState(() => _frameShape = f),
                ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Palette', style: labelStyle),
              for (final p in _SpilhausPalette.values)
                ChoiceChip(
                  label: Text(p.label),
                  selected: _palette == p,
                  onSelected: (_) => setState(() => _palette = p),
                ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Roll: ${_gamma.round()}°', style: labelStyle),
              SizedBox(
                width: 110,
                child: Slider(
                  value: _gamma,
                  min: -180,
                  max: 180,
                  onChanged: (v) => setState(() => _gamma = v),
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Graticule'),
            selected: _showGraticule,
            onSelected: (v) => setState(() => _showGraticule = v),
          ),
          OutlinedButton.icon(
            onPressed: _resetView,
            icon: const Icon(Icons.explore_outlined, size: 16),
            label: const Text('Spilhaus Default'),
          ),
        ],
      ),
      readout: Text(
        _hoverText ??
            'Drag to rotate the ocean view · '
                'rotate = (${_lambda.toStringAsFixed(1)}°, '
                '${_phi.toStringAsFixed(1)}°, '
                '${_gamma.toStringAsFixed(1)}°)',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) => _inspectHover(e.localPosition, size),
            onExit: (_) => _inspectHover(null, size),
            child: GestureDetector(
              onPanUpdate: (d) {
                setState(() {
                  _lambda = ((_lambda + d.delta.dx * 0.35 + 180) % 360) - 180;
                  _phi = (_phi - d.delta.dy * 0.35).clamp(-85.0, 85.0);
                });
              },
              child: CustomPaint(
                size: size,
                painter: _SpilhausPainter(
                  cache: _cache,
                  frameShape: _frameShape,
                  palette: _palette,
                  lambda: _lambda,
                  phi: _phi,
                  gamma: _gamma,
                  showGraticule: _showGraticule,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Ocean-centric world map inspired by Athelstan Spilhaus (1942) and '
          '@d3/spilhaus-shoreline-map. Built with flutter_d3_geo_port '
          '(geoStereographic, geoAzimuthalEqualArea, geoGraticule10, '
          'geoContains), flutter_d3_contour_port (marching-squares geodesic '
          'distance-from-shore contours), and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _SpilhausPainter({
  required final _ContourLayerCache cache,
  required final _FrameShape frameShape,
  required final _SpilhausPalette palette,
  required final double lambda,
  required final double phi,
  required final double gamma,
  required final bool showGraticule,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 6.0 : 18.0;
    final side = math.max<double>(
      28,
      math.min(size.width - pad * 2, size.height - pad * 2),
    );
    final frame = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );

    _ensureContourCache(
      cache: cache,
      frameRect: frame,
      frameShape: frameShape,
      lambda: lambda,
      phi: phi,
      gamma: gamma,
      // A coarser grid in the thumbnail: its frame is about 50 px wide.
      gridN: compact ? 24 : 58,
    );

    final interp = _oceanInterpolator(palette);
    final dark = colorScheme.brightness == Brightness.dark;
    final landFill = dark ? const Color(0xFF282622) : const Color(0xFFEEE8DC);
    final landStroke = dark ? const Color(0xFF7D7463) : const Color(0xFF5D5345);
    final graticuleColor = dark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.34);

    canvas.save();
    if (frameShape == _FrameShape.square) {
      canvas
        ..clipRRect(
          RRect.fromRectAndRadius(frame, Radius.circular(compact ? 6 : 10)),
        )
        ..drawRect(frame, Paint()..color = interp(0.08));
    } else {
      canvas
        ..clipPath(cache.spherePath)
        ..drawPath(cache.spherePath, Paint()..color = interp(0.08));
    }

    // Concentric ocean distance-from-shoreline contour bands.
    final bandCount = cache.bands.length;
    for (var i = 0; i < bandCount; i++) {
      final (_, bandPath) = cache.bands[i];
      final t = 0.16 + 0.78 * ((i + 1) / math.max(1, bandCount));
      canvas.drawPath(bandPath, Paint()..color = interp(t));
    }
    // The band outlines are nested rings that do not overlap, so one stroke
    // after the fills draws them as the per-band strokes did. The thumbnail
    // drops these sub-pixel separators.
    if (!compact) {
      canvas.drawPath(
        cache.bandEdges,
        Paint()
          ..color = Colors.white.withValues(alpha: dark ? 0.12 : 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
    }

    // Optional spherical graticule over the ocean (a sub-pixel separator in
    // the thumbnail, dropped there).
    if (showGraticule && !compact) {
      canvas.drawPath(
        cache.graticulePath,
        Paint()
          ..color = graticuleColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
    }

    // Continents framing the unified world ocean.
    canvas
      ..drawPath(cache.landPath, Paint()..color = landFill)
      ..drawPath(
        cache.landPath,
        Paint()
          ..color = landStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0.7 : 1.1,
      )
      ..restore();

    // Crisp outer map border.
    final borderPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.0 : 1.5;
    if (frameShape == _FrameShape.square) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(frame, Radius.circular(compact ? 6 : 10)),
        borderPaint,
      );
    } else {
      canvas.drawPath(cache.spherePath, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SpilhausPainter oldDelegate) =>
      frameShape != oldDelegate.frameShape ||
      palette != oldDelegate.palette ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      gamma != oldDelegate.gamma ||
      showGraticule != oldDelegate.showGraticule ||
      colorScheme != oldDelegate.colorScheme;
}
