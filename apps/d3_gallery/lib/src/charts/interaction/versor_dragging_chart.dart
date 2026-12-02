// Original code, not ported from D3: Versor dragging globe (@d3/versor-dragging).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:material_ui/material_ui.dart';

const double _rad = math.pi / 180;
const double _deg = 180 / math.pi;

typedef _Vec3 = (double, double, double);
typedef _Quat = (double, double, double, double);
typedef _Euler = (double, double, double);

_Vec3 _cartesian(d3g.GeoPosition lonLat) {
  final l = lonLat.$1 * _rad;
  final p = lonLat.$2 * _rad;
  final cp = math.cos(p);
  return (cp * math.cos(l), cp * math.sin(l), math.sin(p));
}

/// Converts d3-geo Euler angles `(lambda, phi, gamma)` in degrees into a unit
/// versor matching `R_x(gamma) * R_y(-phi) * R_z(lambda)`.
_Quat _versorFromAngles(_Euler e) {
  final l = e.$1 * _rad * 0.5;
  final p = e.$2 * _rad * 0.5;
  final g = e.$3 * _rad * 0.5;
  final sl = math.sin(l);
  final cl = math.cos(l);
  final sp = math.sin(p);
  final cp = math.cos(p);
  final sg = math.sin(g);
  final cg = math.cos(g);
  return (
    cl * cp * cg + sl * sp * sg,
    cl * cp * sg - sl * sp * cg,
    -cl * sp * cg - sl * cp * sg,
    sl * cp * cg - cl * sp * sg,
  );
}

/// Converts a unit versor back into d3-geo Euler angles `(lambda, phi, gamma)`
/// in degrees.
_Euler _versorToAngles(_Quat q) {
  final (w, x, y, z) = q;
  return (
    math.atan2(2 * (w * z - x * y), 1 - 2 * (y * y + z * z)) * _deg,
    math.asin((-2 * (w * y + x * z)).clamp(-1.0, 1.0)) * _deg,
    math.atan2(2 * (w * x - y * z), 1 - 2 * (x * x + y * y)) * _deg,
  );
}

/// Shortest-arc quaternion rotating unit vector [v0] onto [v1].
_Quat _versorDelta(_Vec3 v0, _Vec3 v1) {
  final (x0, y0, z0) = v0;
  final (x1, y1, z1) = v1;
  final cx = y0 * z1 - z0 * y1;
  final cy = z0 * x1 - x0 * z1;
  final cz = x0 * y1 - y0 * x1;
  final d = math.sqrt(cx * cx + cy * cy + cz * cz);
  if (d < 1e-12) return (1, 0, 0, 0);
  final dot = (x0 * x1 + y0 * y1 + z0 * z1).clamp(-1.0, 1.0);
  final halfAngle = math.acos(dot) * 0.5;
  final s = math.sin(halfAngle) / d;
  return (math.cos(halfAngle), cx * s, cy * s, cz * s);
}

/// Hamilton product of two quaternions [a] and [b].
_Quat _versorMultiply(_Quat a, _Quat b) {
  final (aw, ax, ay, az) = a;
  final (bw, bx, by, bz) = b;
  return (
    aw * bw - ax * bx - ay * by - az * bz,
    aw * bx + ax * bw + ay * bz - az * by,
    aw * by - ax * bz + ay * bw + az * bx,
    aw * bz + ax * by - ay * bx + az * bw,
  );
}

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
    // Indonesia / Borneo & New Guinea
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(109, 2), (117, 5), (118, -3), (111, -3), (109, 2)],
    ],
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (131, -2),
        (141, -3),
        (150, -10),
        (142, -9),
        (135, -5),
        (131, -2),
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

final d3g.GeoMultiLineString _graticule10 = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();
const _Euler _initialRotation = (-22, -22, 0);

enum _VersorProjection(final String label) {
  orthographic('Orthographic'),
  naturalEarth1('Natural Earth'),
  equirectangular('Equirectangular'),
}

d3g.GeoProjection _buildProjection(
  _VersorProjection mode,
  _Euler rotation,
  Size size, {
  required bool compact,
}) {
  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  final proj = switch (mode) {
    _VersorProjection.orthographic => d3g.geoOrthographic(),
    _VersorProjection.naturalEarth1 => d3g.geoNaturalEarth1(),
    _VersorProjection.equirectangular => d3g.geoEquirectangular(),
  };
  return proj
    ..rotate = rotation
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
}

/// Live miniature thumbnail for the Versor dragging gallery card.
class const VersorDraggingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VersorDraggingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VersorGlobePainter(
        mode: _VersorProjection.orthographic,
        rotation: _initialRotation,
        showGraticule: true,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Versor dragging globe (`@d3/versor-dragging`).
class const VersorDraggingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VersorDraggingPage].
  this;

  @override
  State<VersorDraggingPage> createState() => _VersorDraggingPageState();
}

class _VersorDraggingPageState() extends State<VersorDraggingPage> {
  _VersorProjection _mode = _VersorProjection.orthographic;
  _Euler _rotation = _initialRotation;
  bool _showGraticule = true;

  // Snapshot captured at drag start for true spherical versor tracking.
  _Vec3? _dragV0;
  _Quat? _dragQ0;
  _Euler? _dragR0;

  d3g.GeoPosition? _invertClamped(
    d3g.GeoProjection proj,
    Offset pos,
    Size size,
  ) {
    final direct = proj.invert((pos.dx, pos.dy));
    if (direct != null && direct.$1.isFinite && direct.$2.isFinite) {
      return direct;
    }
    if (_mode != _VersorProjection.orthographic) return null;
    // Clamp points slightly outside the orthographic disk onto the limb.
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final dx = pos.dx - cx;
    final dy = pos.dy - cy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < 1e-6) return null;
    final r = proj.scale * 0.995;
    final clamped = (cx + dx / dist * r, cy + dy / dist * r);
    final inv = proj.invert(clamped);
    if (inv != null && inv.$1.isFinite && inv.$2.isFinite) return inv;
    return null;
  }

  void _onPanStart(DragStartDetails details, Size size) {
    final proj = _buildProjection(_mode, _rotation, size, compact: false);
    final geo = _invertClamped(proj, details.localPosition, size);
    if (geo == null) return;
    _dragV0 = _cartesian(geo);
    _dragR0 = _rotation;
    _dragQ0 = _versorFromAngles(_rotation);
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    final v0 = _dragV0;
    final q0 = _dragQ0;
    final r0 = _dragR0;
    if (v0 == null || q0 == null || r0 == null) return;
    final proj = _buildProjection(_mode, r0, size, compact: false);
    final geo = _invertClamped(proj, details.localPosition, size);
    if (geo == null) return;
    final v1 = _cartesian(geo);
    final q1 = _versorMultiply(q0, _versorDelta(v0, v1));
    setState(() {
      _rotation = _versorToAngles(q1);
    });
  }

  void _onPanEnd(DragEndDetails _) {
    _dragV0 = null;
    _dragQ0 = null;
    _dragR0 = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (lambda, phi, gamma) = _rotation;
    final (qw, qx, qy, qz) = _versorFromAngles(_rotation);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Projection',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _VersorProjection.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _mode == mode,
              onSelected: (_) => setState(() => _mode = mode),
            ),
          FilterChip(
            label: const Text('Graticule'),
            selected: _showGraticule,
            onSelected: (v) => setState(() => _showGraticule = v),
          ),
          FilledButton.tonalIcon(
            onPressed: () => setState(() => _rotation = _initialRotation),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reset'),
          ),
        ],
      ),
      readout: Text(
        'Drag the globe for 3-axis versor rotation · '
        'λ ${lambda.toStringAsFixed(1)}° · '
        'φ ${phi.toStringAsFixed(1)}° · '
        'γ ${gamma.toStringAsFixed(1)}° · '
        'q(${qw.toStringAsFixed(2)}, ${qx.toStringAsFixed(2)}, '
        '${qy.toStringAsFixed(2)}, ${qz.toStringAsFixed(2)})',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: GestureDetector(
              onPanStart: (d) => _onPanStart(d, size),
              onPanUpdate: (d) => _onPanUpdate(d, size),
              onPanEnd: _onPanEnd,
              child: CustomPaint(
                size: size,
                painter: _VersorGlobePainter(
                  mode: _mode,
                  rotation: _rotation,
                  showGraticule: _showGraticule,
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
          'geoEquirectangular, geoGraticule10, geoPath, GeoProjection.invert) '
          'and unit-quaternion versor tracking so the point under the pointer '
          'sticks to the sphere without gimbal lock.',
    );
  }
}

/// Records the straight lines of a path as segments for one
/// `drawRawPoints(PointMode.lines)` call, and into [path] for a fill when it
/// is given: a stroked path with joins costs far more to render on the web
/// than the same lines as segments with flat ends. The thin strokes of the
/// page are under 2.5 px wide, so the joints do not show. The segments merge
/// where a line stays within 0.1 px of a straight line: fewer segments render
/// faster with the same look (the measured page: 9.8 -> 7.2 ms per frame).
final class _SegmentRecorder([final Path? path]) implements d3p.CanvasPath {
  /// The recorded lines, each as x, y pairs.
  final List<List<double>> _lines = <List<double>>[];
  double _x0 = 0;
  double _y0 = 0;
  double _x = 0;
  double _y = 0;
  bool _started = false;

  /// The recorded segments, four coordinates for each.
  Float32List get segments {
    final xy = <double>[];
    for (final line in _lines) {
      final kept = _simplifyPolyline(line, 0.1);
      for (var k = 0; k + 3 < kept.length; k += 2) {
        xy
          ..add(kept[k])
          ..add(kept[k + 1])
          ..add(kept[k + 2])
          ..add(kept[k + 3]);
      }
    }
    return Float32List.fromList(xy);
  }

  @override
  void moveTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    path?.moveTo(x, y);
    _lines.add(<double>[x, y]);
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
    _lines.last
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
      _lines.last
        ..add(_x0)
        ..add(_y0);
    }
    // A line after the close starts again at the first point.
    _lines.add(<double>[_x0, _y0]);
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

class _VersorGlobePainter({
  required final _VersorProjection mode,
  required final _Euler rotation,
  required final bool showGraticule,
  required final ColorScheme colorScheme,
  required final bool compact,
  required final double devicePixelRatio,
}) extends CustomPainter {
  /// The projected sphere and land of the thumbnail (fixed rotation), with the
  /// projection scale, for the last thumbnail size.
  static final Map<(_VersorProjection, _Euler, Size), (Path, Path, double)>
  _compactCache = {};

  static (Path, Path, double) _compactGeometry(
    _VersorProjection mode,
    _Euler rotation,
    Size size,
  ) {
    final key = (mode, rotation, size);
    final cached = _compactCache[key];
    if (cached != null) return cached;
    // A coarser adaptive resampling is invisible at thumbnail size.
    final projection = _buildProjection(mode, rotation, size, compact: true)
      ..precision = 1.5;
    final path = d3g.geoPath(projection);
    final geometry = (
      path.toUiPath(_sphere),
      path.toUiPath(_worldLand),
      projection.scale,
    );
    _compactCache
      ..clear()
      ..[key] = geometry;
    return geometry;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (compact) {
      _paintCompact(canvas, size);
      return;
    }
    final projection = _buildProjection(mode, rotation, size, compact: false);
    final path = d3g.geoPath(projection);
    // The thin strokes draw as straight segments with flat ends, one
    // drawRawPoints call per path: a stroked path with joins costs far more
    // to render on the web. The globe turns on each drag frame, so the
    // segments come from the same projection pass as the fill paths.
    final sphere = _SegmentRecorder(Path());
    path.draw(_sphere, sphere);
    final spherePath = sphere.path!;
    final dark = colorScheme.brightness == Brightness.dark;

    if (mode == _VersorProjection.orthographic) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final r = projection.scale;
      final oceanPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.28),
          radius: 1.05,
          colors: dark
              ? const [Color(0xFF1E3A5F), Color(0xFF0C1A2E)]
              : const [Color(0xFFEFF6FF), Color(0xFFBFDBFE)],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawPath(spherePath, oceanPaint);
    } else {
      final oceanColor = dark
          ? const Color(0xFF13263E)
          : const Color(0xFFDBEAFE);
      canvas.drawPath(spherePath, Paint()..color = oceanColor);
    }

    if (showGraticule) {
      final graticuleColor = dark
          ? Colors.white.withValues(alpha: 0.14)
          : const Color(0xFF64748B).withValues(alpha: 0.28);
      final graticule = _SegmentRecorder();
      path.draw(_graticule10, graticule);
      canvas.drawRawPoints(
        ui.PointMode.lines,
        graticule.segments,
        Paint()
          ..color = graticuleColor
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.75,
      );
    }

    final landColor = dark ? const Color(0xFF34D399) : const Color(0xFF2B6CB0);
    final land = _SegmentRecorder(Path());
    path.draw(_worldLand, land);
    canvas
      ..drawPath(land.path!, Paint()..color = landColor.withValues(alpha: 0.86))
      ..drawRawPoints(
        ui.PointMode.lines,
        land.segments,
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 1.0,
      )
      ..drawRawPoints(
        ui.PointMode.lines,
        sphere.segments,
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 1.5,
      );
  }

  /// The thumbnail: the faint graticule and the thin land outline vanish at
  /// this size, so only the ocean, the land and the sphere outline draw.
  void _paintCompact(Canvas canvas, Size size) {
    final (spherePath, landPath, r) = _compactGeometry(mode, rotation, size);
    final dark = colorScheme.brightness == Brightness.dark;
    if (mode == _VersorProjection.orthographic) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final oceanPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.28),
          radius: 1.05,
          colors: dark
              ? const [Color(0xFF1E3A5F), Color(0xFF0C1A2E)]
              : const [Color(0xFFEFF6FF), Color(0xFFBFDBFE)],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawPath(spherePath, oceanPaint);
    } else {
      final oceanColor = dark
          ? const Color(0xFF13263E)
          : const Color(0xFFDBEAFE);
      canvas.drawPath(spherePath, Paint()..color = oceanColor);
    }
    final landColor = dark ? const Color(0xFF34D399) : const Color(0xFF2B6CB0);
    // The sphere outline is a hairline, the cheapest stroke on the web
    // renderer; the alpha keeps the ink of the old 1 logical px outline.
    canvas
      ..drawPath(landPath, Paint()..color = landColor.withValues(alpha: 0.86))
      ..drawPath(
        spherePath,
        Paint()
          ..color = colorScheme.onSurface.withValues(
            alpha: (0.45 * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0,
      );
  }

  @override
  bool shouldRepaint(covariant _VersorGlobePainter oldDelegate) =>
      mode != oldDelegate.mode ||
      rotation != oldDelegate.rotation ||
      showGraticule != oldDelegate.showGraticule ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Removes the points of the polyline [xy] (x, y pairs) that lie within
/// [tolerance] of the straight line that replaces them.
List<double> _simplifyPolyline(List<double> xy, double tolerance) {
  final n = xy.length ~/ 2;
  if (n < 3) return xy;
  final out = <double>[xy[0], xy[1]];
  final limit = tolerance * tolerance;
  var a = 0;
  var e = 2;
  while (e < n) {
    final ax = xy[2 * a];
    final ay = xy[2 * a + 1];
    final dx = xy[2 * e] - ax;
    final dy = xy[2 * e + 1] - ay;
    final length2 = dx * dx + dy * dy;
    var fits = e - a <= 64;
    for (var k = a + 1; fits && k < e; k++) {
      final px = xy[2 * k] - ax;
      final py = xy[2 * k + 1] - ay;
      final t = length2 == 0
          ? 0.0
          : ((px * dx + py * dy) / length2).clamp(0.0, 1.0);
      final qx = px - t * dx;
      final qy = py - t * dy;
      fits = qx * qx + qy * qy <= limit;
    }
    if (fits) {
      e++;
    } else {
      a = e - 1;
      out
        ..add(xy[2 * a])
        ..add(xy[2 * a + 1]);
      e = a + 2;
    }
  }
  return out
    ..add(xy[2 * n - 2])
    ..add(xy[2 * n - 1]);
}
