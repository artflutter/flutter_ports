// Original code, not ported from D3: Web Mercator tiles map.

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// Simplified world continent polygons in `(lon, lat)` degrees.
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
  ],
);

final d3g.GeoMultiLineString _graticule = d3g.geoGraticule10();

String _quadkey(int z, int x, int y) {
  if (z == 0) return '·';
  final buf = StringBuffer();
  for (var i = z; i > 0; i--) {
    var digit = 0;
    final mask = 1 << (i - 1);
    if ((x & mask) != 0) digit += 1;
    if ((y & mask) != 0) digit += 2;
    buf.write(digit);
  }
  return buf.toString();
}

(double west, double south, double east, double north) _tileBounds(
  int z,
  int x,
  int y,
) {
  final n = 1 << z;
  final west = x / n * 360.0 - 180.0;
  final east = (x + 1) / n * 360.0 - 180.0;
  double latFromY(double ty) {
    final rad = math.pi * (1.0 - 2.0 * ty / n);
    return math.atan((math.exp(rad) - math.exp(-rad)) * 0.5) * 180.0 / math.pi;
  }

  final north = latFromY(y.toDouble());
  final south = latFromY((y + 1).toDouble());
  return (west, south, east, north);
}

Rect _mapSquareRect(Size size, {required double pad}) {
  final side = math.max<double>(
    24,
    math.min(size.width, size.height) - pad * 2,
  );
  return Rect.fromLTWH(
    (size.width - side) * 0.5,
    (size.height - side) * 0.5,
    side,
    side,
  );
}

/// Live miniature thumbnail for Web Mercator tiles gallery card.
class const WebMercatorTilesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WebMercatorTilesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _WebMercatorTilesPainter(
        zoom: 2,
        showQuadkeys: false,
        showGraticule: true,
        hoveredTile: const (1, 1),
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Web Mercator slippy-map tile layout (`@d3/web-mercator-tiles`).
class const WebMercatorTilesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WebMercatorTilesPage].
  this;

  @override
  State<WebMercatorTilesPage> createState() => _WebMercatorTilesPageState();
}

class _WebMercatorTilesPageState() extends State<WebMercatorTilesPage> {
  int _zoom = 2;
  bool _showQuadkeys = false;
  bool _showGraticule = true;
  (int x, int y)? _hoveredTile;
  Size _lastSize = const Size(760, 480);

  void _inspectOffset(Offset localPosition) {
    final square = _mapSquareRect(_lastSize, pad: 18);
    if (!square.contains(localPosition)) {
      if (_hoveredTile != null) {
        setState(() => _hoveredTile = null);
      }
      return;
    }
    final n = 1 << _zoom;
    final tilePx = square.width / n;
    final tx = ((localPosition.dx - square.left) / tilePx).floor().clamp(
      0,
      n - 1,
    );
    final ty = ((localPosition.dy - square.top) / tilePx).floor().clamp(
      0,
      n - 1,
    );
    if (_hoveredTile != (tx, ty)) {
      setState(() => _hoveredTile = (tx, ty));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tileCount = 1 << (_zoom * 2);
    final resolutionKm = 40075.016686 / (256.0 * (1 << _zoom));

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Zoom level',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (var z = 0; z <= 4; z++)
            ChoiceChip(
              label: Text('z = $z (${1 << z}×${1 << z})'),
              selected: _zoom == z,
              onSelected: (_) => setState(() {
                _zoom = z;
                _hoveredTile = null;
              }),
            ),
          FilterChip(
            label: const Text('Quadkeys'),
            selected: _showQuadkeys,
            onSelected: (v) => setState(() => _showQuadkeys = v),
          ),
          FilterChip(
            label: const Text('Graticule'),
            selected: _showGraticule,
            onSelected: (v) => setState(() => _showGraticule = v),
          ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          final style = theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          );
          final hovered = _hoveredTile;
          if (hovered == null) {
            return Text(
              'z=$_zoom · $tileCount tiles · '
              '${resolutionKm.toStringAsFixed(1)} km/px at equator · '
              'Hover or tap any tile to inspect bounds & quadkey',
              style: style,
            );
          }
          final (west, south, east, north) = _tileBounds(
            _zoom,
            hovered.$1,
            hovered.$2,
          );
          final qk = _quadkey(_zoom, hovered.$1, hovered.$2);
          return Text(
            'Tile $_zoom/${hovered.$1}/${hovered.$2} · quadkey "$qk" · '
            'lon [${west.toStringAsFixed(1)}°, ${east.toStringAsFixed(1)}°] · '
            'lat [${south.toStringAsFixed(1)}°, ${north.toStringAsFixed(1)}°]',
            style: style,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          _lastSize = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) => _inspectOffset(e.localPosition),
            onExit: (_) => setState(() => _hoveredTile = null),
            child: GestureDetector(
              onTapDown: (d) => _inspectOffset(d.localPosition),
              child: CustomPaint(
                size: _lastSize,
                foregroundPainter: _HoveredTilePainter(
                  zoom: _zoom,
                  hoveredTile: _hoveredTile,
                  colorScheme: scheme,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: _lastSize,
                    painter: _WebMercatorTilesPainter(
                      zoom: _zoom,
                      showQuadkeys: _showQuadkeys,
                      showGraticule: _showGraticule,
                      hoveredTile: null,
                      colorScheme: scheme,
                      compact: false,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoMercator, geoPath, '
          'geoGraticule10). Web Mercator projects [-180°, +180°] × '
          '[-85.0511°, +85.0511°] onto a square subdivided recursively into '
          '2^z × 2^z tiles indexed by (z, x, y) and quadtree quadkeys.',
    );
  }
}

class _WebMercatorTilesPainter({
  required final int zoom,
  required final bool showQuadkeys,
  required final bool showGraticule,
  required final (int x, int y)? hoveredTile,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final pad = compact ? 6.0 : 18.0;
    final square = _mapSquareRect(size, pad: pad);

    final proj = d3g.geoMercator()
      ..scale = square.width / (2 * math.pi)
      ..translate = (square.center.dx, square.center.dy)
      ..clipExtent = ((square.left, square.top), (square.right, square.bottom));
    final path = d3g.geoPath(proj);

    final n = 1 << zoom;
    final tilePx = square.width / n;
    final oceanA = dark ? const Color(0xFF0E2138) : const Color(0xFFD5E9FB);
    final oceanB = dark ? const Color(0xFF132A46) : const Color(0xFFC6E1F8);
    final landFill = dark ? const Color(0xFF316952) : const Color(0xFFCEE3BE);
    final landStroke = dark ? const Color(0xFF6EE7B7) : const Color(0xFF4D7C5F);
    final gratColor = dark
        ? Colors.white.withValues(alpha: 0.11)
        : const Color(0xFF334155).withValues(alpha: 0.16);
    final gridColor = dark
        ? const Color(0xFF38BDF8).withValues(alpha: 0.48)
        : const Color(0xFF0284C7).withValues(alpha: 0.45);

    canvas
      ..save()
      ..clipRect(square);

    // The checkerboard: the square in one ocean color, then the odd tiles
    // as one path.
    final oddTiles = Path();
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if ((x + y).isEven) continue;
        oddTiles.addRect(
          Rect.fromLTWH(
            square.left + x * tilePx,
            square.top + y * tilePx,
            tilePx,
            tilePx,
          ),
        );
      }
    }
    canvas
      ..drawRect(square, Paint()..color = oceanA)
      ..drawPath(oddTiles, Paint()..color = oceanB);

    // The thumbnail drops the faint sub-pixel graticule.
    if (showGraticule && !compact) {
      canvas.drawPath(
        path.toUiPath(_graticule),
        Paint()
          ..color = gratColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }

    final landPath = path.toUiPath(_worldLand);
    canvas
      ..drawPath(landPath, Paint()..color = landFill)
      ..drawPath(
        landPath,
        Paint()
          ..color = landStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0.65 : 1.0,
      );

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.7 : 1.0;

    // The thumbnail draws its tile grid as one path.
    final compactGrid = compact ? Path() : null;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final tileRect = Rect.fromLTWH(
          square.left + x * tilePx,
          square.top + y * tilePx,
          tilePx,
          tilePx,
        );
        if (compactGrid != null) {
          compactGrid.addRect(tileRect);
        } else {
          canvas.drawRect(tileRect, gridPaint);
        }

        if (!compact && tilePx >= 26) {
          final text = showQuadkeys
              ? _quadkey(zoom, x, y)
              : (tilePx >= 54 ? '$zoom/$x/$y' : '$x,$y');
          final tp = TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                color: dark
                    ? const Color(0xFFE0F2FE).withValues(alpha: 0.9)
                    : const Color(0xFF0C4A6E).withValues(alpha: 0.9),
                fontSize: tilePx >= 80 ? 11.5 : (tilePx >= 46 ? 9.5 : 8.0),
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          if (tp.width <= tilePx - 4 && tp.height <= tilePx - 4) {
            final pillRect = RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: tileRect.center,
                width: tp.width + 6,
                height: tp.height + 3,
              ),
              const Radius.circular(3),
            );
            canvas.drawRRect(
              pillRect,
              Paint()
                ..color = colorScheme.surfaceContainerLowest.withValues(
                  alpha: 0.72,
                ),
            );
            tp.paint(
              canvas,
              Offset(
                tileRect.center.dx - tp.width * 0.5,
                tileRect.center.dy - tp.height * 0.5,
              ),
            );
          }
        }
      }
    }

    if (compactGrid != null) canvas.drawPath(compactGrid, gridPaint);

    // The page draws its hovered tile in a separate layer
    // (`_HoveredTilePainter`).
    if (compact) {
      if (hoveredTile case (final hx, final hy)) {
        _paintHoveredTile(canvas, square, n, hx, hy, colorScheme, compact);
      }
    }

    canvas
      ..restore()
      ..drawRect(
        square,
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.0 : 1.5,
      );
  }

  @override
  bool shouldRepaint(covariant _WebMercatorTilesPainter oldDelegate) =>
      zoom != oldDelegate.zoom ||
      showQuadkeys != oldDelegate.showQuadkeys ||
      showGraticule != oldDelegate.showGraticule ||
      (compact && hoveredTile != oldDelegate.hoveredTile) ||
      compact != oldDelegate.compact ||
      colorScheme != oldDelegate.colorScheme;
}

void _paintHoveredTile(
  Canvas canvas,
  Rect square,
  int n,
  int hx,
  int hy,
  ColorScheme colorScheme,
  bool compact,
) {
  final tilePx = square.width / n;
  final hRect = Rect.fromLTWH(
    square.left + hx * tilePx,
    square.top + hy * tilePx,
    tilePx,
    tilePx,
  );
  canvas
    ..drawRect(
      hRect,
      Paint()..color = colorScheme.primary.withValues(alpha: 0.22),
    )
    ..drawRect(
      hRect.deflate(1),
      Paint()
        ..color = colorScheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.4 : 2.4,
    );
}

/// The hovered tile of the page: a separate layer, so a hover repaints only
/// this tile and not the map.
class _HoveredTilePainter({
  required final int zoom,
  required final (int x, int y)? hoveredTile,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (hoveredTile case (final hx, final hy)) {
      final square = _mapSquareRect(size, pad: 18);
      canvas
        ..save()
        ..clipRect(square);
      _paintHoveredTile(canvas, square, 1 << zoom, hx, hy, colorScheme, false);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _HoveredTilePainter oldDelegate) =>
      zoom != oldDelegate.zoom ||
      hoveredTile != oldDelegate.hoveredTile ||
      colorScheme != oldDelegate.colorScheme;
}
