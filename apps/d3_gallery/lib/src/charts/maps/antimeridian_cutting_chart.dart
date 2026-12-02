// Original code, not ported from D3: Antimeridian cutting (@d3/antimeridian-cutting).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// World landmasses (excluding Antarctica which is rendered separately to
/// emphasize polar antimeridian cutting).
const d3g.GeoMultiPolygon _continents = d3g.GeoMultiPolygon(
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
    // Eurasia (west of Chukotka)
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
        (166, 68),
        (164, 58),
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
  ],
);

/// Antarctica polar cap spanning all 360° across the ±180° antimeridian.
const d3g.GeoPolygon _antarctica = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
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
]);

/// Chukotka / Bering Strait region crossing ±180° in the Northern Hemisphere.
const d3g.GeoPolygon _chukotkaCrossing = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
  <d3g.GeoPosition>[
    (165, 68),
    (176, 70),
    (-174, 67),
    (-169, 64),
    (178, 61),
    (166, 61),
    (165, 68),
  ],
]);

/// Fiji / South Pacific archipelago zone straddling the 180th meridian.
const d3g.GeoPolygon _fijiCrossing = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
  <d3g.GeoPosition>[
    (173, -13),
    (-175, -13),
    (-175, -23),
    (173, -23),
    (173, -13),
  ],
]);

/// Great-circle spherical cap centered right on the 180th meridian to showcase
/// live spherical cutting and rejoining as the map rotates.
final d3g.GeoPolygon _crossingGreatCircleBand = (d3g.geoCircle()
  ..center = (180, 14)
  ..radius = 24
  ..precision = 3)();

/// The 180th meridian line itself (antimeridian) for visual reference.
final d3g.GeoLineString _meridian180 = d3g.GeoLineString(<d3g.GeoPosition>[
  for (var lat = -85; lat <= 85; lat += 5) (180, lat.toDouble()),
]);

const d3g.GeoSphere _sphere = d3g.GeoSphere();
final d3g.GeoMultiLineString _graticule = (d3g.geoGraticule()
  ..step = (20, 20))();
const d3g.GeoPolygon _mercatorBox = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
  <d3g.GeoPosition>[
    (-179, 78),
    (0, 78),
    (179, 78),
    (179, -76),
    (0, -76),
    (-179, -76),
    (-179, 78),
  ],
]);

enum _CutProjMode(final String label) {
  equirectangular('Equirectangular'),
  naturalEarth1('Natural Earth'),
  mercator('Mercator'),
}

/// Live miniature thumbnail for the Antimeridian cutting gallery card.
class const AntimeridianCuttingThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [AntimeridianCuttingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _AntimeridianCuttingPainter(
        mode: _CutProjMode.equirectangular,
        lambda: 0,
        showGreatCircle: true,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive spherical antimeridian cutting demonstration
/// (`@d3/antimeridian-cutting`).
class const AntimeridianCuttingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [AntimeridianCuttingPage].
  this;

  @override
  State<AntimeridianCuttingPage> createState() =>
      _AntimeridianCuttingPageState();
}

class _AntimeridianCuttingPageState() extends State<AntimeridianCuttingPage> {
  _CutProjMode _mode = _CutProjMode.equirectangular;
  double _lambda = 0;
  bool _showGreatCircle = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    var cutLon = 180 - _lambda;
    while (cutLon > 180) {
      cutLon -= 360;
    }
    while (cutLon <= -180) {
      cutLon += 360;
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Projection',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final m in _CutProjMode.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() => _mode = m),
            ),
          FilterChip(
            label: const Text('Great-Circle Band'),
            selected: _showGreatCircle,
            onSelected: (v) => setState(() => _showGreatCircle = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Rotate λ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  min: -180,
                  max: 180,
                  value: _lambda,
                  onChanged: (v) => setState(() => _lambda = v),
                ),
              ),
            ],
          ),
          ActionChip(
            label: const Text('Cut 180°'),
            onPressed: () => setState(() => _lambda = 0),
          ),
          ActionChip(
            label: const Text('Center 180°'),
            onPressed: () => setState(() => _lambda = 180),
          ),
        ],
      ),
      readout: Text(
        'Drag horizontally or slide λ · rotate = '
        '(${_lambda.toStringAsFixed(1)}°, 0°, 0°) · '
        'Seam cuts along ${cutLon.toStringAsFixed(1)}° meridian · '
        'Amber: Fiji, Chukotka & Antarctica · Violet: 24° Great-Circle cap',
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          color: scheme.onSurfaceVariant,
        ),
      ),
      chart: GestureDetector(
        onHorizontalDragUpdate: (d) {
          setState(() {
            var next = _lambda + d.delta.dx * 0.45;
            if (next > 180) next -= 360;
            if (next < -180) next += 360;
            _lambda = next;
          });
        },
        child: ClipRect(
          child: CustomPaint(
            painter: _AntimeridianCuttingPainter(
              mode: _mode,
              lambda: _lambda,
              showGreatCircle: _showGreatCircle,
              colorScheme: scheme,
              compact: false,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoEquirectangular, '
          'geoNaturalEarth1, geoMercator, geoCircle, geoGraticule, and '
          'spherical antimeridian clipping at ±180°).',
    );
  }
}

/// The projected paths of one frame of the map.
final class _CutPaths({
  required final Path sphere,
  required final bool rectangular,
  required final Path graticule,
  required final Path land,
  required final Path crossings,
  required final Path band,
  required final Path meridian,
  required final Path seams,
});

/// The thumbnail paths by size: the thumbnail never rotates, so its six
/// copies project the map once.
final Map<Size, _CutPaths> _thumbnailPaths = <Size, _CutPaths>{};

_CutPaths _thumbnailCutPaths(Size size) {
  final cached = _thumbnailPaths[size];
  if (cached != null) return cached;
  if (_thumbnailPaths.length > 8) _thumbnailPaths.clear();
  return _thumbnailPaths[size] = _buildCutPaths(
    size,
    mode: _CutProjMode.equirectangular,
    lambda: 0,
    compact: true,
  );
}

_CutPaths _buildCutPaths(
  Size size, {
  required _CutProjMode mode,
  required double lambda,
  required bool compact,
}) {
  final padH = compact ? 6.0 : 28.0;
  final padV = compact ? 6.0 : 22.0;
  final w = math.max<double>(20, size.width - padH * 2);
  final h = math.max<double>(20, size.height - padV * 2);
  final clipRect = Rect.fromLTWH(padH, padV, w, h);
  final extent = ((padH, padV), (padH + w, padV + h));

  final d3g.GeoProjection proj;
  switch (mode) {
    case _CutProjMode.equirectangular:
      proj = d3g.geoEquirectangular()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CutProjMode.naturalEarth1:
      proj = d3g.geoNaturalEarth1()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CutProjMode.mercator:
      proj = d3g.geoMercator()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _mercatorBox)
        ..clipExtent = extent;
  }

  final geoPath = d3g.geoPath(proj);
  final crossings = Path();
  for (final poly in <d3g.GeoPolygon>[
    _antarctica,
    _chukotkaCrossing,
    _fijiCrossing,
  ]) {
    crossings.addPath(geoPath.toUiPath(poly), Offset.zero);
  }
  // Both ±180° seams as dashes of one path.
  final seams = Path();
  _addSeamDashes(seams, proj, mode, lambda, -180 + 1e-4);
  _addSeamDashes(seams, proj, mode, lambda, 180 - 1e-4);
  return _CutPaths(
    sphere: mode == _CutProjMode.mercator
        ? (Path()..addRect(clipRect))
        : geoPath.toUiPath(_sphere),
    // The equirectangular and Mercator frames are rectangles: a rect clip.
    rectangular: mode != _CutProjMode.naturalEarth1,
    graticule: compact ? Path() : geoPath.toUiPath(_graticule),
    land: geoPath.toUiPath(_continents),
    crossings: crossings,
    band: geoPath.toUiPath(_crossingGreatCircleBand),
    meridian: geoPath.toUiPath(_meridian180),
    seams: seams,
  );
}

/// Adds the dashes of the projected cut seam at [rotatedLon] to [target].
void _addSeamDashes(
  Path target,
  d3g.GeoProjection proj,
  _CutProjMode mode,
  double lambda,
  double rotatedLon,
) {
  // Convert rotated antimeridian back to geographic longitude so proj maps
  // it directly onto the left/right cutting seam.
  var geoLon = rotatedLon - lambda;
  while (geoLon > 180) {
    geoLon -= 360;
  }
  while (geoLon < -180) {
    geoLon += 360;
  }
  final maxLat = mode == _CutProjMode.mercator ? 78.0 : 89.5;
  final pts = <Offset>[];
  for (var lat = -maxLat; lat <= maxLat; lat += 3) {
    final p = proj((geoLon, lat));
    if (p != null && p.$1.isFinite && p.$2.isFinite) {
      pts.add(Offset(p.$1, p.$2));
    }
  }
  if (pts.length < 2) return;

  // Dashed seam line.
  const dash = 6.0;
  const gap = 4.0;
  for (var i = 0; i < pts.length - 1; ++i) {
    final a = pts[i];
    final b = pts[i + 1];
    final dist = (b - a).distance;
    if (dist > 80 || dist < 0.1) continue;
    var d = 0.0;
    while (d < dist) {
      final t0 = d / dist;
      final t1 = math.min<double>(1, (d + dash) / dist);
      final p0 = Offset.lerp(a, b, t0)!;
      final p1 = Offset.lerp(a, b, t1)!;
      target
        ..moveTo(p0.dx, p0.dy)
        ..lineTo(p1.dx, p1.dy);
      d += dash + gap;
    }
  }
}

class _AntimeridianCuttingPainter({
  required final _CutProjMode mode,
  required final double lambda,
  required final bool showGreatCircle,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thin thumbnail strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    // The thin thumbnail strokes are hairlines (width 0, one device pixel),
    // the cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    Color hairline(Color color, double width) => color.withValues(
      alpha: (color.a * width * devicePixelRatio).clamp(0.0, 1.0),
    );
    final paths = compact
        ? _thumbnailCutPaths(size)
        : _buildCutPaths(size, mode: mode, lambda: lambda, compact: false);
    final spherePath = paths.sphere;

    final oceanColor = dark ? const Color(0xFF0F1B2D) : const Color(0xFFF1F5F9);
    final landColor = dark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final seamColor = dark ? const Color(0xFFF97316) : const Color(0xFFEA580C);
    final cutPolyColor = dark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFD97706);
    final circleColor = dark
        ? const Color(0xFFA78BFA)
        : const Color(0xFF7C3AED);

    canvas.save();
    if (paths.rectangular) {
      canvas.clipRect(spherePath.getBounds());
    } else {
      canvas.clipPath(spherePath);
    }
    canvas.drawPath(spherePath, Paint()..color = oceanColor);
    // The graticule and the coast outline are thin separators: a thumbnail
    // leaves them out.
    if (!compact) {
      canvas.drawPath(
        paths.graticule,
        Paint()
          ..color = (dark ? Colors.white : const Color(0xFF64748B)).withValues(
            alpha: 0.2,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
    }

    // Base continents.
    canvas.drawPath(paths.land, Paint()..color = landColor);
    if (!compact) {
      canvas.drawPath(
        paths.land,
        Paint()
          ..color = colorScheme.surface.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    // Highlighted crossing polygons: Antarctica, Chukotka, Fiji.
    canvas
      ..drawPath(
        paths.crossings,
        Paint()..color = cutPolyColor.withValues(alpha: 0.62),
      )
      ..drawPath(
        paths.crossings,
        Paint()
          ..color = compact ? hairline(cutPolyColor, 0.8) : cutPolyColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.5,
      );

    // Highlighted spherical great-circle cap centered on 180°.
    if (showGreatCircle) {
      canvas
        ..drawPath(
          paths.band,
          Paint()..color = circleColor.withValues(alpha: 0.36),
        )
        ..drawPath(
          paths.band,
          Paint()
            ..color = compact ? hairline(circleColor, 0.9) : circleColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 0 : 1.75,
        );
    }

    // Geographic 180° meridian line (moves with the globe when rotated),
    // followed by restoring the sphere clip and stroking the outline.
    final meridianColor =
        (dark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7)).withValues(
          alpha: 0.85,
        );
    final outlineColor = colorScheme.onSurface.withValues(alpha: 0.38);
    canvas
      ..drawPath(
        paths.meridian,
        Paint()
          ..color = compact ? hairline(meridianColor, 0.9) : meridianColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.5,
      )
      ..restore()
      ..drawPath(
        spherePath,
        Paint()
          ..color = compact ? hairline(outlineColor, 0.8) : outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.15,
      )
      // Highlighted ±180° projected antimeridian seam curves (left and right
      // cut boundaries of the projection).
      ..drawPath(
        paths.seams,
        Paint()
          ..color = seamColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.4 : 2.3
          ..strokeCap = StrokeCap.round,
      );

    if (!compact) {
      final sphereBounds = spherePath.getBounds();
      _paintSeamBadge(
        canvas,
        '−180° cut',
        Offset(sphereBounds.left + 32, sphereBounds.top + 14),
        seamColor,
      );
      _paintSeamBadge(
        canvas,
        '+180° cut',
        Offset(sphereBounds.right - 32, sphereBounds.top + 14),
        seamColor,
      );
    }
  }

  void _paintSeamBadge(
    Canvas canvas,
    String text,
    Offset center,
    Color seamColor,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: seamColor,
          fontSize: 10,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = Rect.fromCenter(
      center: center,
      width: tp.width + 10,
      height: tp.height + 6,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas
      ..drawRRect(
        rrect,
        Paint()..color = colorScheme.surface.withValues(alpha: 0.9),
      )
      ..drawRRect(
        rrect,
        Paint()
          ..color = seamColor.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    tp.paint(canvas, Offset(rect.left + 5, rect.top + 3));
  }

  @override
  bool shouldRepaint(covariant _AntimeridianCuttingPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      lambda != oldDelegate.lambda ||
      showGreatCircle != oldDelegate.showGreatCircle ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
