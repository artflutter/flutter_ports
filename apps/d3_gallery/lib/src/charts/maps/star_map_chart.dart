// Original code, not ported from D3: Celestial stereographic star map (@d3/star-map).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

class const _Star(
  final String name,
  final String constellation,
  final double raHours,
  final double decDeg,
  final double vmag,
  final String spectral,
) {
  double get lonDeg => raHours * 15.0;
}

/// 74 bright named and constellation-defining stars across both hemispheres.
const List<_Star> _starCatalog = <_Star>[
  // Canis Major (0..4)
  _Star('Sirius', 'Canis Major', 6.752, -16.72, -1.46, 'A'),
  _Star('Adhara', 'Canis Major', 6.977, -28.97, 1.50, 'B'),
  _Star('Wezen', 'Canis Major', 7.140, -26.39, 1.83, 'F'),
  _Star('Mirzam', 'Canis Major', 6.378, -17.96, 1.98, 'B'),
  _Star('Aludra', 'Canis Major', 7.402, -29.30, 2.45, 'B'),
  // Orion (5..11)
  _Star('Rigel', 'Orion', 5.242, -8.20, 0.13, 'B'),
  _Star('Betelgeuse', 'Orion', 5.919, 7.41, 0.50, 'M'),
  _Star('Bellatrix', 'Orion', 5.419, 6.35, 1.64, 'B'),
  _Star('Alnilam', 'Orion', 5.604, -1.20, 1.69, 'B'),
  _Star('Alnitak', 'Orion', 5.679, -1.94, 1.77, 'O'),
  _Star('Saiph', 'Orion', 5.796, -9.67, 2.09, 'B'),
  _Star('Mintaka', 'Orion', 5.533, -0.30, 2.23, 'O'),
  // Ursa Major (12..18)
  _Star('Alioth', 'Ursa Major', 12.900, 55.96, 1.77, 'A'),
  _Star('Dubhe', 'Ursa Major', 11.062, 61.75, 1.79, 'K'),
  _Star('Alkaid', 'Ursa Major', 13.792, 49.31, 1.86, 'B'),
  _Star('Mizar', 'Ursa Major', 13.399, 54.93, 2.23, 'A'),
  _Star('Merak', 'Ursa Major', 11.031, 56.38, 2.37, 'A'),
  _Star('Phecda', 'Ursa Major', 11.897, 53.69, 2.44, 'A'),
  _Star('Megrez', 'Ursa Major', 12.257, 57.03, 3.31, 'A'),
  // Ursa Minor (19..22)
  _Star('Polaris', 'Ursa Minor', 2.530, 89.26, 1.98, 'F'),
  _Star('Kochab', 'Ursa Minor', 14.845, 74.16, 2.08, 'K'),
  _Star('Pherkad', 'Ursa Minor', 15.345, 71.83, 3.05, 'A'),
  _Star('Yildun', 'Ursa Minor', 17.537, 86.59, 4.35, 'A'),
  // Cassiopeia (23..27)
  _Star('Schedar', 'Cassiopeia', 0.675, 56.54, 2.23, 'K'),
  _Star('Caph', 'Cassiopeia', 0.153, 59.15, 2.27, 'F'),
  _Star('Gamma Cas', 'Cassiopeia', 0.945, 60.72, 2.47, 'B'),
  _Star('Ruchbah', 'Cassiopeia', 1.430, 60.24, 2.68, 'A'),
  _Star('Segin', 'Cassiopeia', 1.907, 63.67, 3.37, 'B'),
  // Cygnus (28..32)
  _Star('Deneb', 'Cygnus', 20.691, 45.28, 1.25, 'A'),
  _Star('Sadr', 'Cygnus', 20.371, 40.26, 2.20, 'F'),
  _Star('Gienah Cyg', 'Cygnus', 20.770, 33.97, 2.46, 'K'),
  _Star('Fawaris', 'Cygnus', 19.750, 45.13, 2.87, 'B'),
  _Star('Albireo', 'Cygnus', 19.512, 27.96, 3.08, 'K'),
  // Lyra & Aquila (33..38)
  _Star('Vega', 'Lyra', 18.616, 38.78, 0.03, 'A'),
  _Star('Sheliak', 'Lyra', 18.835, 33.36, 3.52, 'B'),
  _Star('Sulafat', 'Lyra', 18.982, 32.69, 3.24, 'B'),
  _Star('Altair', 'Aquila', 19.846, 8.87, 0.76, 'A'),
  _Star('Tarazed', 'Aquila', 19.771, 10.61, 2.72, 'K'),
  _Star('Alshain', 'Aquila', 19.922, 6.41, 3.71, 'G'),
  // Leo (39..43)
  _Star('Regulus', 'Leo', 10.140, 11.97, 1.35, 'B'),
  _Star('Algieba', 'Leo', 10.333, 19.84, 2.08, 'K'),
  _Star('Denebola', 'Leo', 11.818, 14.57, 2.13, 'A'),
  _Star('Zosma', 'Leo', 11.235, 20.52, 2.56, 'A'),
  _Star('Chertan', 'Leo', 11.237, 15.43, 3.33, 'A'),
  // Scorpius (44..49)
  _Star('Antares', 'Scorpius', 16.490, -26.43, 0.96, 'M'),
  _Star('Shaula', 'Scorpius', 17.560, -37.10, 1.63, 'B'),
  _Star('Sargas', 'Scorpius', 17.622, -43, 1.87, 'F'),
  _Star('Dschubba', 'Scorpius', 16.006, -22.62, 2.32, 'B'),
  _Star('Larawag', 'Scorpius', 16.836, -34.29, 2.29, 'K'),
  _Star('Acrab', 'Scorpius', 16.091, -19.81, 2.62, 'B'),
  // Crux & Centaurus (50..55)
  _Star('Acrux', 'Crux', 12.443, -63.10, 0.76, 'B'),
  _Star('Mimosa', 'Crux', 12.795, -59.69, 1.25, 'B'),
  _Star('Gacrux', 'Crux', 12.519, -57.11, 1.64, 'M'),
  _Star('Imai', 'Crux', 12.252, -58.75, 2.79, 'B'),
  _Star('Rigil Kentaurus', 'Centaurus', 14.660, -60.84, -0.01, 'G'),
  _Star('Hadar', 'Centaurus', 14.064, -60.37, 0.61, 'B'),
  // Gemini, Taurus, Auriga, Bootes, Virgo, Pegasus, Southern Gems (56..73)
  _Star('Pollux', 'Gemini', 7.755, 28.03, 1.14, 'K'),
  _Star('Castor', 'Gemini', 7.577, 31.89, 1.58, 'A'),
  _Star('Alhena', 'Gemini', 6.629, 16.40, 1.93, 'A'),
  _Star('Aldebaran', 'Taurus', 4.599, 16.51, 0.86, 'K'),
  _Star('Elnath', 'Taurus', 5.438, 28.61, 1.65, 'B'),
  _Star('Capella', 'Auriga', 5.278, 45.99, 0.08, 'G'),
  _Star('Menkalinan', 'Auriga', 5.992, 44.95, 1.90, 'A'),
  _Star('Arcturus', 'Bootes', 14.261, 19.18, -0.05, 'K'),
  _Star('Izar', 'Bootes', 14.750, 27.07, 2.37, 'K'),
  _Star('Spica', 'Virgo', 13.420, -11.16, 0.97, 'B'),
  _Star('Procyon', 'Canis Minor', 7.655, 5.22, 0.34, 'F'),
  _Star('Canopus', 'Carina', 6.399, -52.70, -0.74, 'A'),
  _Star('Achernar', 'Eridanus', 1.629, -57.24, 0.46, 'B'),
  _Star('Fomalhaut', 'Piscis Austrinus', 22.961, -29.62, 1.16, 'A'),
  _Star('Markab', 'Pegasus', 23.079, 15.21, 2.49, 'B'),
  _Star('Scheat', 'Pegasus', 23.063, 28.08, 2.42, 'M'),
  _Star('Algenib', 'Pegasus', 0.220, 15.18, 2.83, 'B'),
  _Star('Alpheratz', 'Andromeda', 0.140, 29.09, 2.06, 'B'),
];

/// Constellation stick-figure index pairs referencing [_starCatalog].
const List<(int, int)> _constellationLines = <(int, int)>[
  // Canis Major
  (0, 3), (0, 2), (2, 1), (2, 4),
  // Orion
  (6, 7), (7, 11), (11, 8), (8, 9), (9, 6), (11, 5), (9, 10), (5, 10),
  // Ursa Major (Big Dipper)
  (13, 16), (16, 17), (17, 18), (18, 13), (18, 12), (12, 15), (15, 14),
  // Ursa Minor
  (19, 22), (22, 20), (20, 21),
  // Cassiopeia (W shape)
  (24, 23), (23, 25), (25, 26), (26, 27),
  // Cygnus (Northern Cross)
  (28, 29), (29, 32), (31, 29), (29, 30),
  // Lyra
  (33, 34), (34, 35), (35, 33),
  // Aquila
  (37, 36), (36, 38),
  // Leo
  (39, 40), (40, 42), (42, 41), (41, 43), (43, 39), (42, 43),
  // Scorpius
  (49, 47), (47, 44), (44, 48), (48, 46), (46, 45),
  // Crux (Southern Cross)
  (50, 52), (51, 53),
  // Centaurus pointers
  (54, 55),
  // Gemini
  (57, 56), (56, 58),
  // Taurus & Auriga
  (59, 60), (61, 62),
  // Bootes
  (63, 64),
  // Great Square of Pegasus
  (70, 71), (71, 73), (73, 72), (72, 70),
];

Color _spectralColor(String spectral) => switch (spectral) {
  'O' => const Color(0xFF93B4FF),
  'B' => const Color(0xFFAAC4FF),
  'A' => const Color(0xFFF5F8FF),
  'F' => const Color(0xFFFFF4E0),
  'G' => const Color(0xFFFFE599),
  'K' => const Color(0xFFFFC88A),
  'M' => const Color(0xFFFF9B63),
  _ => Colors.white,
};

final ScalePow<double> _magRadiusScale = scaleSqrt(
  domain: const <double>[4.5, -1.5],
  range: const <double>[1.2, 6.2],
)..clamp = true;

final d3g.GeoMultiLineString _celestialGraticule = (d3g.geoGraticule()
  ..stepMinor = (15, 15)
  ..stepMajor = (90, 30))();

final d3g.GeoLineString _eclipticLine = () {
  const eps = 23.4393 * math.pi / 180.0;
  final cosE = math.cos(eps);
  final sinE = math.sin(eps);
  final pts = <d3g.GeoPosition>[];
  for (var lam = 0.0; lam <= 360.0; lam += 4.0) {
    final l = lam * math.pi / 180.0;
    final ra = math.atan2(math.sin(l) * cosE, math.cos(l)) * 180.0 / math.pi;
    final dec = math.asin(math.sin(l) * sinE) * 180.0 / math.pi;
    pts.add((ra, dec));
  }
  return d3g.GeoLineString(pts);
}();

enum _SkyPreset(final String label, final double lambda, final double phi) {
  northSky('North Sky', 0, -90),
  southSky('South Sky', 0, 90),
  orion('Orion', -84, 0),
}

(d3g.GeoProjection, Offset, double) _makeStarProjection(
  double lambda,
  double phi,
  Size size,
  bool compact,
) {
  final pad = compact ? 6.0 : 28.0;
  final radius = math.max<double>(
    16,
    math.min(size.width, size.height) / 2 - pad,
  );
  final cx = size.width / 2;
  final cy = size.height / 2;
  // Reflect X so looking up at the sky increases RA counter-clockwise.
  final proj = d3g.geoStereographic()
    ..reflectX = true
    ..clipAngle = 90
    ..rotate = (lambda, phi, 0)
    ..scale = radius
    ..translate = (cx, cy);
  return (proj, Offset(cx, cy), radius);
}

bool _isStarVisible(double lambda, double phi, _Star star) {
  final viewCenter = (-lambda, -phi);
  return d3g.geoDistance(viewCenter, (star.lonDeg, star.decDeg)) <
      math.pi / 2 - 0.015;
}

String _formatRa(double raHours) {
  final h = raHours.floor() % 24;
  final m = ((raHours - raHours.floor()) * 60).round() % 60;
  return '${h}h ${m.toString().padLeft(2, '0')}m';
}

/// Static miniature thumbnail for the Star map gallery card.
class const StarMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StarMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _StarMapPainter(
        lambda: 0,
        phi: -90,
        showConstellations: true,
        showLabels: false,
        showEcliptic: true,
        hoveredStar: null,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive stereographic celestial star chart (`@d3/star-map`).
class const StarMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StarMapPage].
  this;

  @override
  State<StarMapPage> createState() => _StarMapPageState();
}

class _StarMapPageState() extends State<StarMapPage> {
  double _lambda = 0;
  double _phi = -90;
  bool _showConstellations = true;
  bool _showLabels = true;
  bool _showEcliptic = true;
  final ValueNotifier<int?> _hoveredStar = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredStar.dispose();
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
          for (final p in _SkyPreset.values)
            ChoiceChip(
              label: Text(p.label),
              selected:
                  (_lambda - p.lambda).abs() < 2 && (_phi - p.phi).abs() < 2,
              onSelected: (_) => setState(() {
                _lambda = p.lambda;
                _phi = p.phi;
                _hoveredStar.value = null;
              }),
            ),
          FilterChip(
            label: const Text('Constellations'),
            selected: _showConstellations,
            onSelected: (v) => setState(() => _showConstellations = v),
          ),
          FilterChip(
            label: const Text('Star names'),
            selected: _showLabels,
            onSelected: (v) => setState(() => _showLabels = v),
          ),
          FilterChip(
            label: const Text('Ecliptic'),
            selected: _showEcliptic,
            onSelected: (v) => setState(() => _showEcliptic = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredStar,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Drag to pan the celestial sphere · Hover any star to inspect '
              'magnitude, spectral class, RA & Dec',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final s = _starCatalog[idx];
          final decSign = s.decDeg >= 0 ? '+' : '';
          final magStr = s.vmag.toStringAsFixed(2);
          return Text(
            '${s.name} (${s.constellation}) · Mag $magStr · '
            'Class ${s.spectral} · RA ${_formatRa(s.raHours)}, '
            'Dec $decSign${s.decDeg.toStringAsFixed(1)}°',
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
          final (proj, center, radius) = _makeStarProjection(
            _lambda,
            _phi,
            size,
            false,
          );

          void findStar(Offset pos) {
            if ((pos - center).distance > radius) {
              _hoveredStar.value = null;
              return;
            }
            int? bestIdx;
            var bestDist = 22.0;
            for (var i = 0; i < _starCatalog.length; i++) {
              final s = _starCatalog[i];
              if (!_isStarVisible(_lambda, _phi, s)) continue;
              final pt = proj((s.lonDeg, s.decDeg));
              if (pt == null) continue;
              final d = (Offset(pt.$1, pt.$2) - pos).distance;
              if (d < bestDist) {
                bestDist = d;
                bestIdx = i;
              }
            }
            _hoveredStar.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => findStar(e.localPosition),
            onExit: (_) => _hoveredStar.value = null,
            child: GestureDetector(
              onTapDown: (d) => findStar(d.localPosition),
              onPanUpdate: (d) {
                setState(() {
                  _lambda = (_lambda - d.delta.dx * 0.45) % 360;
                  _phi = (_phi - d.delta.dy * 0.45).clamp(-90.0, 90.0);
                });
                _hoveredStar.value = null;
              },
              child: CustomPaint(
                size: size,
                painter: _StarMapPainter(
                  lambda: _lambda,
                  phi: _phi,
                  showConstellations: _showConstellations,
                  showLabels: _showLabels,
                  showEcliptic: _showEcliptic,
                  hoveredStar: _hoveredStar,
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
          'Built with flutter_d3_geo_port (geoStereographic with reflectX & '
          'clipAngle 90°, geoGraticule, geoDistance, geoPath) and '
          'flutter_d3_scale_port (scaleSqrt for visual magnitude sizing).',
    );
  }
}

/// Records the straight lines of a path as segments for one
/// `drawRawPoints(PointMode.lines)` call: a stroked path with joins costs far
/// more to render on the web than the same lines as segments with flat ends.
/// The thin strokes of the page are under 2.5 px wide, so the joints do not
/// show.
final class _SegmentRecorder() implements d3p.CanvasPath {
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

/// The line segments of the page strokes for `drawRawPoints`: the graticule,
/// the ecliptic and the constellation figures.
typedef _SkyLines = (Float32List, Float32List, Float32List);

/// The sky lines of the last page view: a hover repaint projects no line
/// again.
(double, double, Size, bool)? _skyLinesKey;
_SkyLines? _skyLines;

_SkyLines _pageSkyLines(
  d3g.GeoPath path,
  double lambda,
  double phi,
  Size size, {
  required bool showConstellations,
}) {
  final key = (lambda, phi, size, showConstellations);
  final cached = _skyLines;
  if (cached != null && _skyLinesKey == key) return cached;
  final graticule = _SegmentRecorder();
  final ecliptic = _SegmentRecorder();
  path
    ..draw(_celestialGraticule, graticule)
    ..draw(_eclipticLine, ecliptic);
  // The constellation sticks were one path: one recorder keeps them.
  final sticks = _SegmentRecorder();
  if (showConstellations) {
    for (final (i0, i1) in _constellationLines) {
      final a = _starCatalog[i0];
      final b = _starCatalog[i1];
      if (!_isStarVisible(lambda, phi, a) && !_isStarVisible(lambda, phi, b)) {
        continue;
      }
      path.draw(
        d3g.GeoLineString(<d3g.GeoPosition>[
          (a.lonDeg, a.decDeg),
          (b.lonDeg, b.decDeg),
        ]),
        sticks,
      );
    }
  }
  _skyLinesKey = key;
  return _skyLines = (graticule.segments, ecliptic.segments, sticks.segments);
}

class _StarMapPainter({
  required final double lambda,
  required final double phi,
  required final bool showConstellations,
  required final bool showLabels,
  required final bool showEcliptic,
  required final ValueNotifier<int?>? hoveredStar,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thin strokes are hairlines
  /// whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  this : super(repaint: hoveredStar);

  @override
  void paint(Canvas canvas, Size size) {
    final (proj, center, radius) = _makeStarProjection(
      lambda,
      phi,
      size,
      compact,
    );
    final path = d3g.geoPath(proj);

    // The thin strokes (the page graticule and each thumbnail line) are
    // hairlines (width 0, one device pixel), the cheapest stroke on the web
    // renderer; the alpha scaled by width * devicePixelRatio keeps the ink of
    // the old logical width.
    double ink(double alpha, double width) =>
        (alpha * width * devicePixelRatio).clamp(0.0, 1.0);

    // Deep night-sky celestial dome backdrop (always dark indigo/obsidian for
    // astronomical legibility in both light and dark UI themes).
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(center, radius, const <Color>[
            Color(0xFF0E1B38),
            Color(0xFF050A17),
          ]),
      )
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: center, radius: radius),
          Radius.circular(radius),
        ),
      );
    // The page draws its lines as straight segments with flat ends, one
    // drawRawPoints call per path: a stroked path with joins costs far more
    // to render on the web.
    final lines = compact
        ? null
        : _pageSkyLines(
            path,
            lambda,
            phi,
            size,
            showConstellations: showConstellations,
          );
    // RA / Dec celestial graticule (the thumbnail drops the faint sub-pixel
    // lines).
    if (lines != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        lines.$1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0
          ..color = const Color(0xFF60A5FA).withValues(alpha: ink(0.18, 0.6)),
      );
    }

    // Ecliptic plane great circle.
    if (showEcliptic) {
      final eclipticPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.15
        ..color = const Color(0xFFFBBF24)
            .withValues(alpha: compact ? ink(0.48, 0.7) : 0.48);
      if (lines != null) {
        canvas.drawRawPoints(
          ui.PointMode.lines,
          lines.$2,
          eclipticPaint..strokeCap = StrokeCap.butt,
        );
      } else {
        canvas.drawPath(path.toUiPath(_eclipticLine), eclipticPaint);
      }
    }

    // Constellation stick-figure segments, one path: segments meet only at
    // stars, which the opaque star discs cover.
    if (showConstellations && lines != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        lines.$3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 1.0
          ..color = const Color(0xFF93C5FD).withValues(alpha: 0.45),
      );
    } else if (showConstellations) {
      final segments = Path();
      for (final (i0, i1) in _constellationLines) {
        final a = _starCatalog[i0];
        final b = _starCatalog[i1];
        if (!_isStarVisible(lambda, phi, a) &&
            !_isStarVisible(lambda, phi, b)) {
          continue;
        }
        final seg = d3g.GeoLineString(<d3g.GeoPosition>[
          (a.lonDeg, a.decDeg),
          (b.lonDeg, b.decDeg),
        ]);
        segments.addPath(path.toUiPath(seg), Offset.zero);
      }
      canvas.drawPath(
        segments,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.0
          ..color = const Color(0xFF93C5FD)
              .withValues(alpha: compact ? ink(0.45, 0.7) : 0.45),
      );
    }

    // Stars sized by visual magnitude (`scaleSqrt`) and spectral class color.
    final hovered = hoveredStar?.value;
    if (compact) {
      // The thumbnail has no hover and no labels: one glow path and one disc
      // path for each color.
      final discs = <Color, Path>{};
      final glows = <Color, Path>{};
      for (final star in _starCatalog) {
        if (!_isStarVisible(lambda, phi, star)) continue;
        final pt = proj((star.lonDeg, star.decDeg));
        if (pt == null) continue;
        final pos = Offset(pt.$1, pt.$2);
        final baseR = _magRadiusScale(star.vmag) * 0.55;
        final col = _spectralColor(star.spectral);
        if (star.vmag < 1.5) {
          (glows[col] ??= Path()).addOval(
            Rect.fromCircle(center: pos, radius: baseR * 2.3),
          );
        }
        (discs[col] ??= Path()).addOval(
          Rect.fromCircle(center: pos, radius: baseR),
        );
      }
      final paint = Paint();
      for (final MapEntry(key: col, value: glowPath) in glows.entries) {
        canvas.drawPath(glowPath, paint..color = col.withValues(alpha: 0.2));
      }
      for (final MapEntry(key: col, value: discPath) in discs.entries) {
        canvas.drawPath(discPath, paint..color = col);
      }
    } else {
      for (var i = 0; i < _starCatalog.length; i++) {
        final star = _starCatalog[i];
        if (!_isStarVisible(lambda, phi, star)) continue;
        final pt = proj((star.lonDeg, star.decDeg));
        if (pt == null) continue;
        final pos = Offset(pt.$1, pt.$2);
        final baseR = _magRadiusScale(star.vmag);
        final col = _spectralColor(star.spectral);
        final isHovered = hovered == i;

        // Subtle glow for bright stars (mag < 1.5).
        if (star.vmag < 1.5 || isHovered) {
          canvas.drawCircle(
            pos,
            baseR * (isHovered ? 3.2 : 2.3),
            Paint()..color = col.withValues(alpha: isHovered ? 0.35 : 0.2),
          );
        }
        canvas.drawCircle(pos, baseR, Paint()..color = col);

        if (isHovered) {
          canvas.drawCircle(
            pos,
            baseR + 4.5,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..color = const Color(0xFFFDE047),
          );
        }

        if (showLabels &&
            (star.vmag <= 1.35 || isHovered || star.name == 'Polaris')) {
          final tp = TextPainter(
            text: TextSpan(
              text: star.name,
              style: TextStyle(
                fontSize: isHovered ? 11.0 : 9.5,
                fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
                color: isHovered
                    ? const Color(0xFFFDE047)
                    : Colors.white.withValues(alpha: 0.82),
              ),
            ),
            textDirection: ui.TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(pos.dx + baseR + 4, pos.dy - tp.height / 2));
        }
      }
    }

    canvas
      ..restore()
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.6
          ..color = const Color(0xFF93C5FD)
              .withValues(alpha: compact ? ink(0.55, 1) : 0.55),
      );

    // Spectral class key & RA hour markers around the outer rim.
    if (!compact) {
      _paintRimHours(canvas, proj, center, radius);
      _paintSpectralLegend(canvas, size);
    }
  }

  void _paintRimHours(
    Canvas canvas,
    d3g.GeoProjection proj,
    Offset center,
    double radius,
  ) {
    // Only paint RA rim labels cleanly near polar orientation.
    if (phi.abs() < 65) return;
    for (var h = 0; h < 24; h += 3) {
      final pt = proj((h * 15.0, 0));
      if (pt == null) continue;
      final dir = Offset(pt.$1 - center.dx, pt.$2 - center.dy);
      final len = dir.distance;
      if (len < 1) continue;
      final labelPos = center + (dir / len) * (radius + 14);
      final tp = TextPainter(
        text: TextSpan(
          text: '${h}h',
          style: TextStyle(
            fontSize: 10,
            fontFamily: 'monospace',
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2),
      );
    }
  }

  void _paintSpectralLegend(Canvas canvas, Size size) {
    if (size.width < 340) return;
    const classes = <String>['O', 'B', 'A', 'F', 'G', 'K', 'M'];
    var y = 14.0;
    TextPainter(
        text: TextSpan(
          text: 'Spectral',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(14, y));
    y += 16;
    for (final cls in classes) {
      canvas.drawCircle(
        Offset(20, y + 5),
        4,
        Paint()..color = _spectralColor(cls),
      );
      TextPainter(
          text: TextSpan(
            text: cls,
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(29, y - 1));
      y += 14;
    }
  }

  @override
  bool shouldRepaint(covariant _StarMapPainter oldDelegate) =>
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      showConstellations != oldDelegate.showConstellations ||
      showLabels != oldDelegate.showLabels ||
      showEcliptic != oldDelegate.showEcliptic ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
