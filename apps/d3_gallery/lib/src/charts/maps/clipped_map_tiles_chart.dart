// Original code, not ported from D3: Clipped topographic map tiles.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// Simplified world landmass polygons used as the cartographic clip silhouette.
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
const d3g.GeoSphere _sphere = d3g.GeoSphere();

enum _ClipProjection(final String label) {
  mercator('Mercator'),
  naturalEarth1('Natural Earth'),
  equalEarth('Equal Earth'),
}

d3g.GeoProjection _buildProjection(
  _ClipProjection kind,
  Size size, {
  required double pad,
  required double zoomFactor,
  required double centerLon,
  required double centerLat,
}) {
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);

  final proj = switch (kind) {
    _ClipProjection.mercator => d3g.geoMercator(),
    _ClipProjection.naturalEarth1 => d3g.geoNaturalEarth1(),
    _ClipProjection.equalEarth => d3g.geoEqualEarth(),
  };

  if (kind == _ClipProjection.mercator) {
    final baseScale = math.min(w, h) / (2 * math.pi);
    proj
      ..rotate = (-centerLon, 0, 0)
      ..center = (0, centerLat)
      ..scale = baseScale * zoomFactor
      ..translate = (pad + w * 0.5, pad + h * 0.5)
      ..clipExtent = ((pad, pad), (pad + w, pad + h));
  } else {
    proj
      ..rotate = (-centerLon, 0, 0)
      ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
    if (zoomFactor > 1.0) {
      final baseScale = proj.scale;
      proj
        ..center = (0, centerLat)
        ..scale = baseScale * zoomFactor
        ..translate = (pad + w * 0.5, pad + h * 0.5)
        ..clipExtent = ((pad, pad), (pad + w, pad + h));
    }
  }
  return proj;
}

double _topoField(double lon, double lat) {
  final rl = lon * math.pi / 180.0;
  final rp = lat * math.pi / 180.0;

  double ridge(double cLon, double cLat, double sLon, double sLat, double amp) {
    var dx = lon - cLon;
    if (dx > 180) dx -= 360;
    if (dx < -180) dx += 360;
    final dy = lat - cLat;
    final d2 = (dx * dx) / (sLon * sLon) + (dy * dy) / (sLat * sLat);
    if (d2 > 14) return 0;
    return amp * math.exp(-0.5 * d2);
  }

  final harmonic =
      0.18 * math.sin(rl * 4.5 + rp * 3.2) +
      0.12 * math.cos(rl * 9.3 - rp * 7.1) +
      0.07 * math.sin(rl * 18.0 + rp * 15.0);

  final mountains =
      ridge(86, 33, 18, 9, 0.92) +
      ridge(-70, -18, 6, 22, 0.85) +
      ridge(-112, 43, 10, 15, 0.72) +
      ridge(10, 46, 9, 5, 0.68) +
      ridge(37, 4, 9, 14, 0.58) +
      ridge(-42, 72, 16, 10, 0.65) +
      ridge(136, -24, 15, 9, 0.34);

  return (0.24 + mountains + harmonic).clamp(0.0, 1.0);
}

Color _topoColor(double h, double shade, {required bool dark}) {
  final Color base;
  if (h < 0.35) {
    base = Color.lerp(
      dark ? const Color(0xFF1B4D3E) : const Color(0xFF7CB67D),
      dark ? const Color(0xFF3E6A47) : const Color(0xFFC2D98F),
      h / 0.35,
    )!;
  } else if (h < 0.68) {
    base = Color.lerp(
      dark ? const Color(0xFF6B5D3F) : const Color(0xFFE0CB90),
      dark ? const Color(0xFF8C6345) : const Color(0xFFC0865B),
      (h - 0.35) / 0.33,
    )!;
  } else {
    base = Color.lerp(
      dark ? const Color(0xFF9C7B65) : const Color(0xFFA97F64),
      dark ? const Color(0xFFE2E8F0) : const Color(0xFFF8FAFC),
      (h - 0.68) / 0.32,
    )!;
  }
  final s = shade.clamp(0.72, 1.22);
  return Color.fromARGB(
    255,
    (base.r * 255 * s).round().clamp(0, 255),
    (base.g * 255 * s).round().clamp(0, 255),
    (base.b * 255 * s).round().clamp(0, 255),
  );
}

/// Live miniature thumbnail for the Clipped map tiles gallery card.
class const ClippedMapTilesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ClippedMapTilesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ClippedTilesPainter(
        clipToLand: true,
        projectionKind: _ClipProjection.naturalEarth1,
        zoomFactor: 1,
        centerLon: 0,
        centerLat: 10,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive topographic map tiles clipped cleanly to continental land
/// silhouettes (`@d3/clipped-map-tiles`).
class const ClippedMapTilesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ClippedMapTilesPage].
  this;

  @override
  State<ClippedMapTilesPage> createState() => _ClippedMapTilesPageState();
}

class _ClippedMapTilesPageState() extends State<ClippedMapTilesPage> {
  bool _clipToLand = true;
  _ClipProjection _projectionKind = _ClipProjection.naturalEarth1;
  double _zoomFactor = 1.15;
  double _centerLon = 0;
  double _centerLat = 12;

  /// The hovered position: a pointer move repaints the marker and the
  /// readout only, never the tiles.
  final ValueNotifier<d3g.GeoPosition?> _hoverGeo =
      ValueNotifier<d3g.GeoPosition?>(null);
  Size _lastSize = const Size(760, 480);

  @override
  void dispose() {
    _hoverGeo.dispose();
    super.dispose();
  }

  void _handleHover(Offset localPosition) {
    final proj = _buildProjection(
      _projectionKind,
      _lastSize,
      pad: 18,
      zoomFactor: _zoomFactor,
      centerLon: _centerLon,
      centerLat: _centerLat,
    );
    final inv = proj.invert((localPosition.dx, localPosition.dy));
    if (inv == null || !inv.$1.isFinite || !inv.$2.isFinite) {
      _hoverGeo.value = null;
      return;
    }
    if (inv.$2.abs() > 85.0) return;
    final fwd = proj(inv);
    if (fwd == null || (Offset(fwd.$1, fwd.$2) - localPosition).distance > 6) {
      _hoverGeo.value = null;
      return;
    }
    _hoverGeo.value = inv;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('Clipped to land'),
            selected: _clipToLand,
            onSelected: (_) => setState(() => _clipToLand = true),
          ),
          ChoiceChip(
            label: const Text('Full tiles'),
            selected: !_clipToLand,
            onSelected: (_) => setState(() => _clipToLand = false),
          ),
          for (final kind in _ClipProjection.values)
            ChoiceChip(
              label: Text(kind.label),
              selected: _projectionKind == kind,
              onSelected: (_) => setState(() {
                _projectionKind = kind;
                _hoverGeo.value = null;
              }),
            ),
          IconButton.outlined(
            tooltip: 'Zoom in',
            onPressed: () => setState(
              () => _zoomFactor = (_zoomFactor * 1.45).clamp(1.0, 5.0),
            ),
            icon: const Icon(Icons.zoom_in, size: 18),
          ),
          IconButton.outlined(
            tooltip: 'Zoom out',
            onPressed: () => setState(
              () => _zoomFactor = (_zoomFactor / 1.45).clamp(1.0, 5.0),
            ),
            icon: const Icon(Icons.zoom_out, size: 18),
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _zoomFactor = 1.15;
              _centerLon = 0;
              _centerLat = 12;
            }),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reset'),
          ),
        ],
      ),
      readout: ValueListenableBuilder<d3g.GeoPosition?>(
        valueListenable: _hoverGeo,
        builder: (context, h, _) {
          final style = theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          );
          final modeLabel = _clipToLand ? 'Clipped to land' : 'Full tiles';
          if (h == null) {
            return Text(
              '$modeLabel · ${_projectionKind.label} '
              '(${_zoomFactor.toStringAsFixed(2)}×) · '
              'Drag to pan · Hover for coordinates',
              style: style,
            );
          }
          final onLand = d3g.geoContains(_worldLand, h);
          final ns = h.$2 >= 0 ? 'N' : 'S';
          final ew = h.$1 >= 0 ? 'E' : 'W';
          return Text(
            '${h.$2.abs().toStringAsFixed(1)}°$ns, '
            '${h.$1.abs().toStringAsFixed(1)}°$ew · '
            '${onLand ? 'Inside land clip mask' : 'Ocean graticule'} · '
            '$modeLabel',
            style: style,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          _lastSize = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.grab,
            onHover: (e) => _handleHover(e.localPosition),
            onExit: (_) => _hoverGeo.value = null,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  final sens = 0.36 / _zoomFactor;
                  _centerLon =
                      ((_centerLon - details.delta.dx * sens + 180) % 360) -
                      180;
                  _centerLat = (_centerLat + details.delta.dy * sens).clamp(
                    -55.0,
                    65.0,
                  );
                });
              },
              child: CustomPaint(
                size: _lastSize,
                painter: _ClippedTilesPainter(
                  clipToLand: _clipToLand,
                  projectionKind: _projectionKind,
                  zoomFactor: _zoomFactor,
                  centerLon: _centerLon,
                  centerLat: _centerLat,
                  colorScheme: scheme,
                  compact: false,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
                foregroundPainter: _ClippedTilesHoverPainter(
                  hoverGeo: _hoverGeo,
                  projectionKind: _projectionKind,
                  zoomFactor: _zoomFactor,
                  centerLon: _centerLon,
                  centerLat: _centerLat,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoMercator, geoNaturalEarth1, '
          'geoEqualEarth, geoGraticule10, geoPath, geoContains). Applies '
          'canvas.clipPath(landPath) so textured topographic tiles render '
          'strictly inside continental boundaries above a crisp ocean '
          'graticule.',
    );
  }
}

/// The topographic cells of [viewport] as one triangle mesh: two triangles
/// and one color for each cell.
ui.Vertices? _buildTileCells(
  d3g.GeoProjection proj,
  Rect viewport, {
  required double cellPx,
  required bool dark,
}) {
  final positions = <double>[];
  final colors = <int>[];
  final size = cellPx + 0.6;
  for (var y = viewport.top; y < viewport.bottom; y += cellPx) {
    for (var x = viewport.left; x < viewport.right; x += cellPx) {
      final cx = x + cellPx * 0.5;
      final cy = y + cellPx * 0.5;
      final inv = proj.invert((cx, cy));
      if (inv == null || !inv.$1.isFinite || !inv.$2.isFinite) continue;
      if (inv.$2.abs() > 85.0) continue;

      final h0 = _topoField(inv.$1, inv.$2);
      final hE = _topoField(inv.$1 + 1.4, inv.$2);
      final hS = _topoField(inv.$1, (inv.$2 - 1.4).clamp(-85.0, 85.0));
      final shade = 1.0 - (hE - h0) * 1.6 - (hS - h0) * 1.6;

      // Subtle topographic contour banding
      final contour = ((h0 * 10.0) % 1.0) < 0.08 ? 0.90 : 1.0;
      final argb = _topoColor(h0, shade * contour, dark: dark).toARGB32();
      final x1 = x + size;
      final y1 = y + size;
      positions.addAll(<double>[x, y, x1, y, x1, y1, x, y, x1, y1, x, y1]);
      for (var k = 0; k < 6; ++k) {
        colors.add(argb);
      }
    }
  }
  if (colors.isEmpty) return null;
  return ui.Vertices.raw(
    ui.VertexMode.triangles,
    Float32List.fromList(positions),
    colors: Int32List.fromList(colors),
  );
}

/// The thumbnail geometry: a fixed view, projected once for each size.
final class _ThumbnailTiles({
  required final Path sphere,
  required final Path land,
  required final ui.Vertices? cells,
});

final Map<(Size, bool), _ThumbnailTiles> _thumbnailTiles =
    <(Size, bool), _ThumbnailTiles>{};

class _ClippedTilesPainter({
  required final bool clipToLand,
  required final _ClipProjection projectionKind,
  required final double zoomFactor,
  required final double centerLon,
  required final double centerLat,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail outlines are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final pad = compact ? 6.0 : 18.0;
    final viewport = Rect.fromLTWH(
      pad,
      pad,
      math.max<double>(20, size.width - pad * 2),
      math.max<double>(20, size.height - pad * 2),
    );
    final cellPx = compact ? 6.5 : 8.5;

    final oceanBg = dark ? const Color(0xFF0C1A2B) : const Color(0xFFF0F7FD);
    final coastColor = dark ? const Color(0xFF94A3B8) : const Color(0xFF334155);

    final Path spherePath;
    final Path landPath;
    final ui.Vertices? cells;
    Path? graticulePath;
    if (compact) {
      final key = (size, dark);
      var tiles = _thumbnailTiles[key];
      if (tiles == null) {
        if (_thumbnailTiles.length > 8) _thumbnailTiles.clear();
        final proj = _buildProjection(
          projectionKind,
          size,
          pad: pad,
          zoomFactor: zoomFactor,
          centerLon: centerLon,
          centerLat: centerLat,
        );
        final path = d3g.geoPath(proj);
        tiles = _thumbnailTiles[key] = _ThumbnailTiles(
          sphere: path.toUiPath(_sphere),
          land: path.toUiPath(_worldLand),
          cells: _buildTileCells(proj, viewport, cellPx: cellPx, dark: dark),
        );
      }
      spherePath = tiles.sphere;
      landPath = tiles.land;
      cells = tiles.cells;
    } else {
      final proj = _buildProjection(
        projectionKind,
        size,
        pad: pad,
        zoomFactor: zoomFactor,
        centerLon: centerLon,
        centerLat: centerLat,
      );
      final path = d3g.geoPath(proj);
      spherePath = path.toUiPath(_sphere);
      landPath = path.toUiPath(_worldLand);
      graticulePath = path.toUiPath(_graticule);
      cells = _buildTileCells(proj, viewport, cellPx: cellPx, dark: dark);
    }

    canvas
      ..save()
      ..clipRect(viewport)
      ..clipPath(spherePath)
      ..drawPath(spherePath, Paint()..color = oceanBg);
    // The graticule and the tile seams are thin separators: a thumbnail
    // leaves them out.
    if (graticulePath != null) {
      canvas.drawPath(
        graticulePath,
        Paint()
          ..color = dark
              ? Colors.white.withValues(alpha: 0.13)
              : const Color(0xFF64748B).withValues(alpha: 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
    }
    // Paint textured topographic map tiles, optionally clipped to landPath.
    canvas.save();
    if (clipToLand) {
      canvas.clipPath(landPath);
    }

    if (cells != null) {
      canvas.drawVertices(cells, BlendMode.dst, Paint());
    }

    if (!compact) {
      // Tile seam lines inside the clipped (or full) tile region
      const tileStepPx = 96.0;
      final tileGridPaint = Paint()
        ..color = dark
            ? Colors.white.withValues(alpha: 0.24)
            : const Color(0xFF0F172A).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9;
      for (var tx = viewport.left; tx <= viewport.right; tx += tileStepPx) {
        canvas.drawLine(
          Offset(tx, viewport.top),
          Offset(tx, viewport.bottom),
          tileGridPaint,
        );
      }
      for (var ty = viewport.top; ty <= viewport.bottom; ty += tileStepPx) {
        canvas.drawLine(
          Offset(viewport.left, ty),
          Offset(viewport.right, ty),
          tileGridPaint,
        );
      }
    }

    // The thumbnail outlines are hairlines (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    canvas
      ..restore()
      // Crisp vector coastline outline over the clipped tiles
      ..drawPath(
        landPath,
        Paint()
          ..color = compact
              ? coastColor.withValues(
                  alpha: (0.75 * devicePixelRatio).clamp(0.0, 1.0),
                )
              : coastColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.15,
      )
      ..restore()
      ..drawPath(
        spherePath,
        Paint()
          ..color = colorScheme.onSurface.withValues(
            alpha: compact
                ? (0.4 * 0.9 * devicePixelRatio).clamp(0.0, 1.0)
                : 0.4,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.3,
      );
  }

  @override
  bool shouldRepaint(covariant _ClippedTilesPainter oldDelegate) =>
      clipToLand != oldDelegate.clipToLand ||
      projectionKind != oldDelegate.projectionKind ||
      zoomFactor != oldDelegate.zoomFactor ||
      centerLon != oldDelegate.centerLon ||
      centerLat != oldDelegate.centerLat ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// The hover marker over the tiles, clipped to the viewport and the sphere.
class _ClippedTilesHoverPainter({
  required final ValueNotifier<d3g.GeoPosition?> hoverGeo,
  required final _ClipProjection projectionKind,
  required final double zoomFactor,
  required final double centerLon,
  required final double centerLat,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoverGeo);

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoverGeo.value;
    if (hovered == null) return;
    const pad = 18.0;
    final proj = _buildProjection(
      projectionKind,
      size,
      pad: pad,
      zoomFactor: zoomFactor,
      centerLon: centerLon,
      centerLat: centerLat,
    );
    final pt = proj(hovered);
    if (pt == null) return;
    final pos = Offset(pt.$1, pt.$2);
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          pad,
          pad,
          math.max<double>(20, size.width - pad * 2),
          math.max<double>(20, size.height - pad * 2),
        ),
      )
      ..clipPath(d3g.geoPath(proj).toUiPath(_sphere))
      ..drawCircle(
        pos,
        5,
        Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      )
      ..drawCircle(pos, 2.2, Paint()..color = colorScheme.primary)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _ClippedTilesHoverPainter oldDelegate) =>
      hoverGeo != oldDelegate.hoverGeo ||
      projectionKind != oldDelegate.projectionKind ||
      zoomFactor != oldDelegate.zoomFactor ||
      centerLon != oldDelegate.centerLon ||
      centerLat != oldDelegate.centerLat ||
      colorScheme != oldDelegate.colorScheme;
}
