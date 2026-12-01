// Original code, not ported from D3: World map example (@d3/world-map).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// Simplified Natural Earth low-resolution world landmass polygons (clockwise
/// spherical winding for d3-geo).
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

enum _MapProjectionMode(final String label) {
  orthographic('Orthographic'),
  naturalEarth1('Natural Earth'),
  equalEarth('Equal Earth'),
  equirectangular('Equirectangular'),
}

d3g.GeoProjection _makeProjection(_MapProjectionMode mode) => switch (mode) {
  _MapProjectionMode.orthographic => d3g.geoOrthographic(),
  _MapProjectionMode.naturalEarth1 => d3g.geoNaturalEarth1(),
  _MapProjectionMode.equalEarth => d3g.geoEqualEarth(),
  _MapProjectionMode.equirectangular => d3g.geoEquirectangular(),
};

/// Live miniature thumbnail for the World map gallery card.
class const WorldMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WorldMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _WorldMapPainter(
        mode: _MapProjectionMode.orthographic,
        lambda: -20,
        phi: -18,
        showGraticule: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive World map & rotatable globe (`@d3/world-map`).
class const WorldMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WorldMapPage].
  this;

  @override
  State<WorldMapPage> createState() => _WorldMapPageState();
}

class _WorldMapPageState() extends State<WorldMapPage> {
  _MapProjectionMode _mode = _MapProjectionMode.orthographic;
  double _lambda = -18;
  double _phi = -18;
  bool _showGraticule = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
          for (final mode in _MapProjectionMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _mode == mode,
              onSelected: (_) => setState(() {
                _mode = mode;
                if (mode != _MapProjectionMode.orthographic) {
                  _phi = 0;
                } else {
                  _phi = -18;
                }
              }),
            ),
          FilterChip(
            label: const Text('Graticule'),
            selected: _showGraticule,
            onSelected: (v) => setState(() => _showGraticule = v),
          ),
        ],
      ),
      readout: Text(
        'Drag anywhere on the map to rotate · '
        'λ = ${_lambda.toStringAsFixed(1)}°, φ = ${_phi.toStringAsFixed(1)}°',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _lambda = (_lambda + details.delta.dx * 0.45) % 360;
            if (_mode == _MapProjectionMode.orthographic) {
              _phi = (_phi - details.delta.dy * 0.45).clamp(-85.0, 85.0);
            }
          });
        },
        child: CustomPaint(
          painter: _WorldMapPainter(
            mode: _mode,
            lambda: _lambda,
            phi: _phi,
            showGraticule: _showGraticule,
            colorScheme: scheme,
            compact: false,
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoOrthographic, geoNaturalEarth1, '
          'geoEqualEarth, geoEquirectangular, geoGraticule10, geoPath, '
          'GeoPathUi.toUiPath).',
    );
  }
}

class _WorldMapPainter({
  required final _MapProjectionMode mode,
  required final double lambda,
  required final double phi,
  required final bool showGraticule,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static Size? _compactSize;
  static (Path, Path?, Path)? _compactPaths;

  /// The sphere, graticule and land paths. The thumbnail has fixed inputs:
  /// its paths depend on the size only, and it drops the faint sub-pixel
  /// graticule.
  (Path, Path?, Path) _paths(Size size) {
    if (compact) {
      final cached = _compactPaths;
      if (cached != null && _compactSize == size) return cached;
    }
    final pad = compact ? 6.0 : 24.0;
    final w = math.max<double>(20, size.width - pad * 2);
    final h = math.max<double>(20, size.height - pad * 2);

    final projection = _makeProjection(mode)
      ..rotate = (lambda, phi, 0)
      ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
    // The thumbnail resamples coarser: fewer path points, no visible change.
    if (compact) projection.precision = 1;
    final path = d3g.geoPath(projection);
    final paths = (
      path.toUiPath(_sphere),
      showGraticule && !compact ? path.toUiPath(_graticule10) : null,
      path.toUiPath(_worldLand),
    );
    if (compact) {
      _compactSize = size;
      _compactPaths = paths;
    }
    return paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (spherePath, graticulePath, landPath) = _paths(size);
    final dark = colorScheme.brightness == Brightness.dark;
    final oceanColor = dark ? const Color(0xFF13263E) : const Color(0xFFDBEAFE);
    final landColor = dark ? const Color(0xFF4ADE80) : const Color(0xFF2F855A);
    final graticuleColor = dark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFF64748B).withValues(alpha: 0.25);

    canvas.drawPath(spherePath, Paint()..color = oceanColor);

    if (graticulePath != null) {
      canvas.drawPath(
        graticulePath,
        Paint()
          ..color = graticuleColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
    }

    canvas.drawPath(
      landPath,
      Paint()..color = landColor.withValues(alpha: 0.85),
    );
    // The thumbnail drops the sub-pixel coastline separator.
    if (!compact) {
      canvas.drawPath(
        landPath,
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
    canvas.drawPath(
      spherePath,
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.0 : 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _WorldMapPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      showGraticule != oldDelegate.showGraticule ||
      colorScheme != oldDelegate.colorScheme;
}
