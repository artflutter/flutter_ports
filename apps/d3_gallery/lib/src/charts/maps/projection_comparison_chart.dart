// Original code, not ported from D3: Projection comparison (@d3/projection-comparison).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// Simplified world landmass polygons (clockwise spherical winding for d3-geo).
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
const d3g.GeoPolygon _mercatorBox = d3g.GeoPolygon(<List<d3g.GeoPosition>>[
  <d3g.GeoPosition>[
    (-179, 78),
    (0, 78),
    (179, 78),
    (179, -72),
    (0, -72),
    (-179, -72),
    (-179, 78),
  ],
]);

enum _CompareProj(final String label) {
  equalEarth('Equal Earth'),
  naturalEarth1('Natural Earth'),
  mercator('Mercator'),
  equirectangular('Equirectangular'),
  azimuthalEqualArea('Azimuthal Equal Area'),
  orthographic('Orthographic'),
  stereographic('Stereographic'),
}

d3g.GeoProjection _fitProjection(
  _CompareProj kind,
  Rect bounds,
  double lambda,
) {
  final extent = ((bounds.left, bounds.top), (bounds.right, bounds.bottom));
  switch (kind) {
    case _CompareProj.equalEarth:
      return d3g.geoEqualEarth()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CompareProj.naturalEarth1:
      return d3g.geoNaturalEarth1()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CompareProj.mercator:
      return d3g.geoMercator()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _mercatorBox)
        ..clipExtent = extent;
    case _CompareProj.equirectangular:
      return d3g.geoEquirectangular()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CompareProj.azimuthalEqualArea:
      return d3g.geoAzimuthalEqualArea()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CompareProj.orthographic:
      return d3g.geoOrthographic()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
    case _CompareProj.stereographic:
      return d3g.geoStereographic()
        ..rotate = (lambda, 0, 0)
        ..fitExtent(extent, _sphere);
  }
}

/// The projected paths of one layer.
final class _LayerPaths({
  required final Path sphere,
  required final bool rectangular,
  required final Path land,
  required final Path? graticule,
});

_LayerPaths _buildLayerPaths(
  _CompareProj kind,
  Rect bounds,
  double lambda, {
  required bool compact,
}) {
  final proj = _fitProjection(kind, bounds, lambda);
  // A coarser resampling is invisible at thumbnail size.
  if (compact) proj.precision = 2;
  final path = d3g.geoPath(proj);
  return _LayerPaths(
    sphere: kind == _CompareProj.mercator
        ? (Path()..addRect(bounds))
        : path.toUiPath(_sphere),
    // The equirectangular and Mercator frames are rectangles: a rect clip.
    rectangular:
        kind == _CompareProj.mercator || kind == _CompareProj.equirectangular,
    land: path.toUiPath(_worldLand),
    graticule: compact ? null : path.toUiPath(_graticule10),
  );
}

/// The thumbnail layers by projection and bounds: the thumbnail view is
/// fixed, so its six copies project the map once.
final Map<(_CompareProj, Rect), _LayerPaths> _thumbnailLayers =
    <(_CompareProj, Rect), _LayerPaths>{};

_LayerPaths _thumbnailLayerPaths(_CompareProj kind, Rect bounds) {
  final key = (kind, bounds);
  final cached = _thumbnailLayers[key];
  if (cached != null) return cached;
  if (_thumbnailLayers.length > 8) _thumbnailLayers.clear();
  return _thumbnailLayers[key] = _buildLayerPaths(
    kind,
    bounds,
    0,
    compact: true,
  );
}

/// Live miniature thumbnail for the Projection comparison gallery card.
class const ProjectionComparisonThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ProjectionComparisonThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ProjectionComparisonPainter(
        projA: _CompareProj.equalEarth,
        projB: _CompareProj.equirectangular,
        splitMode: false,
        showGraticule: true,
        lambda: 0,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive visual overlay & split comparison of two D3 projections
/// (`@d3/projection-comparison`).
class const ProjectionComparisonPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ProjectionComparisonPage].
  this;

  @override
  State<ProjectionComparisonPage> createState() =>
      _ProjectionComparisonPageState();
}

class _ProjectionComparisonPageState() extends State<ProjectionComparisonPage> {
  _CompareProj _projA = _CompareProj.equalEarth;
  _CompareProj _projB = _CompareProj.mercator;
  bool _splitMode = false;
  bool _showGraticule = true;
  double _lambda = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final colorA = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final colorB = dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colorA,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'A: ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              DropdownButton<_CompareProj>(
                value: _projA,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final p in _CompareProj.values)
                    DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _projA = v);
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colorB,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'B: ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              DropdownButton<_CompareProj>(
                value: _projB,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final p in _CompareProj.values)
                    DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _projB = v);
                },
              ),
            ],
          ),
          FilterChip(
            label: const Text('Side-by-side Split'),
            selected: _splitMode,
            onSelected: (v) => setState(() => _splitMode = v),
          ),
          FilterChip(
            label: const Text('Graticule'),
            selected: _showGraticule,
            onSelected: (v) => setState(() => _showGraticule = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'λ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 130,
                child: Slider(
                  min: -180,
                  max: 180,
                  value: _lambda,
                  onChanged: (v) => setState(() => _lambda = v),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: Text(
        'A (Blue): ${_projA.label} vs. B (Coral): ${_projB.label} · '
        '${_splitMode ? 'Split view' : 'Superimposed overlay'} · '
        'λ = ${_lambda.toStringAsFixed(0)}° (drag map to rotate)',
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
            painter: _ProjectionComparisonPainter(
              projA: _projA,
              projB: _projB,
              splitMode: _splitMode,
              showGraticule: _showGraticule,
              lambda: _lambda,
              colorScheme: scheme,
              compact: false,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port comparing two simultaneous '
          'GeoProjection instances with shared rotation and graticule.',
    );
  }
}

class _ProjectionComparisonPainter({
  required final _CompareProj projA,
  required final _CompareProj projB,
  required final bool splitMode,
  required final bool showGraticule,
  required final double lambda,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final colorA = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);
    final colorB = dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
    final pad = compact ? 6.0 : 20.0;

    if (splitMode && !compact) {
      final halfW = math.max<double>(40, (size.width - pad * 3) * 0.5);
      final h = math.max<double>(40, size.height - pad * 2 - 22);
      final rectA = Rect.fromLTWH(pad, pad + 20, halfW, h);
      final rectB = Rect.fromLTWH(pad * 2 + halfW, pad + 20, halfW, h);

      _paintLayer(
        canvas,
        projA,
        rectA,
        colorA,
        fillAlpha: 0.34,
        strokeWidth: 1.15,
      );
      _paintLayer(
        canvas,
        projB,
        rectB,
        colorB,
        fillAlpha: 0.34,
        strokeWidth: 1.15,
      );

      // Divider line between split views.
      canvas.drawLine(
        Offset(size.width * 0.5, pad),
        Offset(size.width * 0.5, size.height - pad),
        Paint()
          ..color = colorScheme.outlineVariant
          ..strokeWidth = 1,
      );

      _paintSplitHeader(canvas, 'A · ${projA.label}', colorA, rectA.topCenter);
      _paintSplitHeader(canvas, 'B · ${projB.label}', colorB, rectB.topCenter);
    } else {
      final bounds = Rect.fromLTWH(
        pad,
        pad,
        math.max<double>(20, size.width - pad * 2),
        math.max<double>(20, size.height - pad * 2),
      );
      _paintLayer(
        canvas,
        projA,
        bounds,
        colorA,
        fillAlpha: compact ? 0.32 : 0.28,
        strokeWidth: compact ? 0.8 : 1.25,
      );
      _paintLayer(
        canvas,
        projB,
        bounds,
        colorB,
        fillAlpha: compact ? 0.3 : 0.26,
        strokeWidth: compact ? 0.8 : 1.25,
      );
    }
  }

  void _paintLayer(
    Canvas canvas,
    _CompareProj kind,
    Rect bounds,
    Color accent, {
    required double fillAlpha,
    required double strokeWidth,
  }) {
    final paths = compact
        ? _thumbnailLayerPaths(kind, bounds)
        : _buildLayerPaths(kind, bounds, lambda, compact: false);
    final spherePath = paths.sphere;

    canvas.save();
    if (paths.rectangular) {
      canvas.clipRect(spherePath.getBounds());
    } else {
      canvas.clipPath(spherePath);
    }

    // The graticule is a thin separator: a thumbnail leaves it out.
    if (showGraticule && paths.graticule != null) {
      canvas.drawPath(
        paths.graticule!,
        Paint()
          ..color = accent.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
    }

    // The thumbnail strokes are hairlines (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    double inkAlpha(double alpha, double width) =>
        compact ? (alpha * width * devicePixelRatio).clamp(0.0, 1.0) : alpha;
    final landPath = paths.land;
    canvas
      ..drawPath(landPath, Paint()..color = accent.withValues(alpha: fillAlpha))
      ..drawPath(
        landPath,
        Paint()
          ..color = accent.withValues(alpha: inkAlpha(0.85, strokeWidth))
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : strokeWidth,
      )
      ..restore()
      ..drawPath(
        spherePath,
        Paint()
          ..color = accent.withValues(alpha: inkAlpha(0.65, 0.85))
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.3,
      );
  }

  void _paintSplitHeader(
    Canvas canvas,
    String text,
    Color accent,
    Offset topCenter,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: accent,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(topCenter.dx - tp.width * 0.5, topCenter.dy - 18));
  }

  @override
  bool shouldRepaint(covariant _ProjectionComparisonPainter oldDelegate) =>
      projA != oldDelegate.projA ||
      projB != oldDelegate.projB ||
      splitMode != oldDelegate.splitMode ||
      showGraticule != oldDelegate.showGraticule ||
      lambda != oldDelegate.lambda ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
