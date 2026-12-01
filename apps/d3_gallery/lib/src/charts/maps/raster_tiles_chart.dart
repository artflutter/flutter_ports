// Original code, not ported from D3: Procedural raster terrain tiles map.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3sc;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tileBase = 256;

/// Simplified Natural Earth landmass polygons for coastline crisping and
/// continental terrain synthesis.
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

enum _RasterBasemap(final String label) {
  shadedRelief('Shaded Relief'),
  bathymetric('Bathymetric'),
  hypsometric('Hypsometric'),
}

final Color Function(double) _turbo = d3sc.interpolateTurbo
    .toUiColorInterpolator();

(double, double) _lonLatToUnit(double lon, double lat) {
  final x = (lon + 180.0) / 360.0;
  final clampedLat = lat.clamp(-85.0511, 85.0511) * math.pi / 180.0;
  final y =
      (1.0 -
          math.log(math.tan(clampedLat) + 1.0 / math.cos(clampedLat)) /
              math.pi) *
      0.5;
  return (x, y);
}

(double, double) _unitToLonLat(double ux, double uy) {
  final wrappedX = ((ux % 1.0) + 1.0) % 1.0;
  final lon = wrappedX * 360.0 - 180.0;
  final n = math.pi - 2.0 * math.pi * uy.clamp(0.0, 1.0);
  final lat = math.atan((math.exp(n) - math.exp(-n)) * 0.5) * 180.0 / math.pi;
  return (lon, lat);
}

/// Fast procedural topographic & bathymetric elevation field in meters
/// (`-6200 m` abyssal trenches to `+6100 m` high ranges).
double _elevationMeters(double lon, double lat) {
  final rLon = lon * math.pi / 180.0;
  final rLat = lat * math.pi / 180.0;

  double gauss(double cLon, double cLat, double sLon, double sLat, double amp) {
    var dx = lon - cLon;
    if (dx > 180) dx -= 360;
    if (dx < -180) dx += 360;
    final dy = lat - cLat;
    final d2 = (dx * dx) / (sLon * sLon) + (dy * dy) / (sLat * sLat);
    if (d2 > 14) return 0;
    return amp * math.exp(-0.5 * d2);
  }

  // Multi-octave ridge & basin harmonics
  final noise =
      520.0 * math.sin(rLon * 3.1 + 0.4) * math.cos(rLat * 2.7 - 0.2) +
      310.0 * math.sin(rLon * 7.3 - rLat * 5.1) +
      180.0 * math.cos(rLon * 13.7 + rLat * 11.3) +
      95.0 * math.sin(rLon * 24.0 - rLat * 19.0);

  // Continental massifs & mountain ranges
  final landField =
      gauss(88, 33, 18, 9, 5400) + // Himalayas & Tibetan Plateau
      gauss(-70, -18, 5, 22, 4100) + // Andes
      gauss(-112, 43, 10, 16, 3100) + // Rockies
      gauss(10, 46, 9, 5, 2600) + // Alps
      gauss(37, 5, 9, 14, 2400) + // East African Rift Highlands
      gauss(-42, 72, 16, 10, 2900) + // Greenland Ice Sheet
      gauss(60, 58, 12, 14, 1500) + // Urals & Siberia
      gauss(136, -24, 15, 9, 900) + // Australian Outback
      gauss(16, 14, 22, 15, 1100) + // Sahara / Africa plateau
      gauss(-96, 46, 22, 12, 950) + // North America interior
      gauss(-56, -12, 14, 14, 850) + // Brazilian Shield
      gauss(108, 36, 18, 12, 1300); // East Asia plateau

  // Bathymetric ocean basins & trenches
  final oceanField =
      -3400.0 +
      gauss(-30, 8, 9, 34, 1650) + // Mid-Atlantic Ridge
      gauss(145, 18, 8, 14, -2400) + // Mariana Trench
      gauss(-140, 20, 34, 24, -1350) + // North Pacific abyssal plain
      gauss(-110, -28, 30, 20, -1100) + // South Pacific basin
      gauss(75, -24, 24, 18, -1100); // Indian Ocean basin

  final isLand = d3g.geoContains(_worldLand, (lon, lat));
  if (isLand) {
    final elev = 220.0 + landField + noise * 0.85;
    return elev.clamp(15.0, 6200.0);
  }
  return (oceanField + noise * 0.65).clamp(-6400.0, -40.0);
}

Color _shadeColor(
  double elev,
  double hillshade,
  _RasterBasemap style, {
  required bool dark,
}) {
  final Color base;
  switch (style) {
    case _RasterBasemap.shadedRelief:
      if (elev < 0) {
        final t = ((elev + 6000.0) / 6000.0).clamp(0.0, 1.0);
        base = Color.lerp(
          dark ? const Color(0xFF07162A) : const Color(0xFF1D4E89),
          dark ? const Color(0xFF1E4E79) : const Color(0xFF93C5FD),
          t,
        )!;
      } else if (elev < 900) {
        final t = (elev / 900.0).clamp(0.0, 1.0);
        base = Color.lerp(
          dark ? const Color(0xFF1F4E3D) : const Color(0xFF86B87A),
          dark ? const Color(0xFF4B6B43) : const Color(0xFFC8D68D),
          t,
        )!;
      } else if (elev < 2600) {
        final t = ((elev - 900.0) / 1700.0).clamp(0.0, 1.0);
        base = Color.lerp(
          dark ? const Color(0xFF6B5B3E) : const Color(0xFFD9C38C),
          dark ? const Color(0xFF8C694A) : const Color(0xFFB58259),
          t,
        )!;
      } else {
        final t = ((elev - 2600.0) / 3200.0).clamp(0.0, 1.0);
        base = Color.lerp(
          dark ? const Color(0xFF9E8570) : const Color(0xFFA87D63),
          dark ? const Color(0xFFE2E8F0) : const Color(0xFFF8FAFC),
          t,
        )!;
      }
    case _RasterBasemap.bathymetric:
      if (elev < 0) {
        final t = ((elev + 6200.0) / 6200.0).clamp(0.0, 1.0);
        if (t < 0.55) {
          base = Color.lerp(
            const Color(0xFF041024),
            const Color(0xFF0E4D7A),
            t / 0.55,
          )!;
        } else {
          base = Color.lerp(
            const Color(0xFF0E4D7A),
            const Color(0xFF67E8F9),
            (t - 0.55) / 0.45,
          )!;
        }
      } else {
        final t = (elev / 4800.0).clamp(0.0, 1.0);
        base = Color.lerp(
          dark ? const Color(0xFF283546) : const Color(0xFFCBD5E1),
          dark ? const Color(0xFF64748B) : const Color(0xFFF1F5F9),
          t,
        )!;
      }
    case _RasterBasemap.hypsometric:
      final norm = ((elev + 5600.0) / 11400.0).clamp(0.0, 1.0);
      base = _turbo(norm);
  }

  // Apply NW directional hillshading
  final shade = hillshade.clamp(0.66, 1.24);
  return Color.fromARGB(
    255,
    (base.r * 255 * shade).round().clamp(0, 255),
    (base.g * 255 * shade).round().clamp(0, 255),
    (base.b * 255 * shade).round().clamp(0, 255),
  );
}

/// Live miniature thumbnail for the Raster tiles gallery card.
class const RasterTilesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RasterTilesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(painter: _RasterThumbPainter(colorScheme: scheme));
  }
}

class _RasterThumbPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final key = (size, dark);
    var frame = _thumbnailFrames[key];
    if (frame == null) {
      if (_thumbnailFrames.length > 8) _thumbnailFrames.clear();
      final k = math.max<double>(1.15, size.width / _tileBase);
      final t = ZoomTransform(
        k,
        size.width * 0.5 - _tileBase * 0.5 * k,
        size.height * 0.5 - _tileBase * 0.46 * k,
      );
      frame = _thumbnailFrames[key] = _buildRasterFrame(
        size,
        transform: t,
        basemap: _RasterBasemap.shadedRelief,
        dark: dark,
        compact: true,
      );
    }
    _paintRasterFrame(
      canvas,
      size,
      frame,
      showTileGrid: true,
      dark: dark,
      compact: true,
    );
  }

  @override
  bool shouldRepaint(covariant _RasterThumbPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive procedural raster terrain & bathymetry tile map
/// (`@d3/raster-tiles`).
class const RasterTilesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RasterTilesPage].
  this;

  @override
  State<RasterTilesPage> createState() => _RasterTilesPageState();
}

class _RasterTilesPageState()
    extends State<RasterTilesPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1.0, 24.0)
    ..duration = 460;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  _RasterBasemap _basemap = _RasterBasemap.shadedRelief;
  bool _showTileGrid = true;
  bool _initialized = false;
  Size _lastSize = const Size(760, 460);

  /// The pointer position: a pointer move updates the readout only, never
  /// the page.
  final ValueNotifier<Offset?> _hoverPos = ValueNotifier<Offset?>(null);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
    } else {
      _zoom.interrupt();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    _hoverPos.dispose();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    super.dispose();
  }

  ZoomTransform _transformFor(double lon, double lat, double k, Size viewport) {
    final (ux, uy) = _lonLatToUnit(lon, lat);
    final worldPx = _tileBase * k;
    return ZoomTransform(
      k,
      viewport.width * 0.5 - ux * worldPx,
      viewport.height * 0.5 - uy * worldPx,
    );
  }

  void _flyTo(double lon, double lat, double k) {
    _zoom.transform(_transformFor(lon, lat, k, _lastSize), animate: true);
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
          for (final style in _RasterBasemap.values)
            ChoiceChip(
              label: Text(style.label),
              selected: _basemap == style,
              onSelected: (_) => setState(() => _basemap = style),
            ),
          FilterChip(
            label: const Text('Tile grid'),
            selected: _showTileGrid,
            onSelected: (v) => setState(() => _showTileGrid = v),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(2, animate: true),
            icon: const Icon(Icons.zoom_in, size: 16),
            label: const Text('Zoom in'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(0.5, animate: true),
            icon: const Icon(Icons.zoom_out, size: 16),
            label: const Text('Zoom out'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _flyTo(15, 22, 2.2),
            icon: const Icon(Icons.public, size: 16),
            label: const Text('Reset'),
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_zoom, _hoverPos]),
        builder: (context, _) {
          final t = _zoom.value;
          final hoverPos = _hoverPos.value;
          final z = (math.log(t.k) / math.ln2).floor().clamp(0, 5);
          final n = 1 << z;
          final worldPx = _tileBase * t.k;
          final probe = hoverPos ?? _lastSize.center(Offset.zero);
          final ux = (probe.dx - t.x) / worldPx;
          final uy = (probe.dy - t.y) / worldPx;
          final (lon, lat) = _unitToLonLat(ux, uy);
          final elev = _elevationMeters(lon, lat);
          final tx = (((ux * n).floor()) % n + n) % n;
          final ty = (uy * n).floor().clamp(0, n - 1);
          final ns = lat >= 0 ? 'N' : 'S';
          final ew = lon >= 0 ? 'E' : 'W';
          final sign = elev >= 0 ? '+' : '';
          final kind = elev >= 0 ? 'land' : 'ocean';
          final prefix = hoverPos != null ? 'Cursor' : 'Center';
          return Text(
            '$prefix ${lat.abs().toStringAsFixed(1)}°$ns, '
            '${lon.abs().toStringAsFixed(1)}°$ew · '
            'elev $sign${elev.round()} m ($kind) · '
            'tile $z/$tx/$ty (k=${t.k.toStringAsFixed(1)}×)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _lastSize = size;
          if (!_initialized && size.width > 0 && size.height > 0) {
            _initialized = true;
            final initial = _transformFor(15, 22, 2.2, size);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _zoom.transform(initial);
            });
          }

          return MouseRegion(
            onHover: (e) => _hoverPos.value = e.localPosition,
            onExit: (_) => _hoverPos.value = null,
            child: D3ZoomView(
              controller: _zoom,
              child: CustomPaint(
                size: size,
                painter: _RasterTilesPainter(
                  controller: _zoom,
                  basemap: _basemap,
                  showTileGrid: _showTileGrid,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView), '
          'flutter_d3_geo_port (geoMercator, geoPath, geoContains), and '
          'flutter_d3_scale_chromatic_port (interpolateTurbo). Each visible '
          'Web Mercator tile synthesizes directional NW hillshaded relief and '
          'bathymetry procedurally in pure Dart.',
    );
  }
}

class _RasterTilesPainter({
  required final D3ZoomController controller,
  required final _RasterBasemap basemap,
  required final bool showTileGrid,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    _paintRasterFrame(
      canvas,
      size,
      _buildRasterFrame(
        size,
        transform: controller.value,
        basemap: basemap,
        dark: dark,
        compact: false,
      ),
      showTileGrid: showTileGrid,
      dark: dark,
      compact: false,
    );
  }

  @override
  bool shouldRepaint(covariant _RasterTilesPainter oldDelegate) =>
      basemap != oldDelegate.basemap ||
      showTileGrid != oldDelegate.showTileGrid ||
      colorScheme != oldDelegate.colorScheme;
}

/// The elevation and the hillshade of each cell of one tile.
final class _TileCells({
  required final Float64List elevation,
  required final Float64List hillshade,
});

/// Tile cells by zoom, tile and cell count: a pan or a zoom frame samples
/// the elevation field only for the tiles that it has not seen.
final Map<(int, int, int, int), _TileCells> _tileCellCache =
    <(int, int, int, int), _TileCells>{};

_TileCells _tileCells(int z, int tx, int ty, int cellsPerTile) {
  final key = (z, tx, ty, cellsPerTile);
  final cached = _tileCellCache[key];
  if (cached != null) return cached;
  if (_tileCellCache.length > 512) _tileCellCache.clear();
  final n = 1 << z;
  final du = 1.0 / (n * cellsPerTile);
  final elevation = Float64List(cellsPerTile * cellsPerTile);
  final hillshade = Float64List(cellsPerTile * cellsPerTile);
  for (var cy = 0; cy < cellsPerTile; cy++) {
    final uy = (ty + (cy + 0.5) / cellsPerTile) / n;
    for (var cx = 0; cx < cellsPerTile; cx++) {
      final ux = (tx + (cx + 0.5) / cellsPerTile) / n;
      final (lon, lat) = _unitToLonLat(ux, uy);
      final (lonE, latE) = _unitToLonLat(ux + du, uy);
      final (lonS, latS) = _unitToLonLat(ux, (uy + du).clamp(0.0, 1.0));

      final elev = _elevationMeters(lon, lat);
      final elevE = _elevationMeters(lonE, latE);
      final elevS = _elevationMeters(lonS, latS);
      final dzdx = (elevE - elev) / 2800.0;
      final dzdy = (elevS - elev) / 2800.0;
      final i = cy * cellsPerTile + cx;
      elevation[i] = elev;
      hillshade[i] = 1.0 - dzdx * 0.45 - dzdy * 0.45;
    }
  }
  return _tileCellCache[key] = _TileCells(
    elevation: elevation,
    hillshade: hillshade,
  );
}

/// The geometry of one view: the cells of all visible tiles as one
/// triangle mesh, the tile outlines as one path and the coastline of each
/// world copy.
final class _RasterFrame({
  required final ui.Vertices? cells,
  required final Path grid,
  required final List<Path> coasts,
  required final Rect tileRegion,
  required final List<(Rect, String)> labels,
});

/// The thumbnail frames by size and brightness: the thumbnail view is fixed.
final Map<(Size, bool), _RasterFrame> _thumbnailFrames =
    <(Size, bool), _RasterFrame>{};

_RasterFrame _buildRasterFrame(
  Size size, {
  required ZoomTransform transform,
  required _RasterBasemap basemap,
  required bool dark,
  required bool compact,
}) {
  final z = (math.log(transform.k) / math.ln2).floor().clamp(0, 5);
  final n = 1 << z;
  final worldPx = _tileBase * transform.k;
  final tilePx = worldPx / n;

  final ixMin = ((-transform.x) / tilePx).floor();
  final ixMax = ((size.width - transform.x) / tilePx).floor();
  final iyMin = ((-transform.y) / tilePx).floor().clamp(0, n - 1);
  final iyMax = ((size.height - transform.y) / tilePx).floor().clamp(0, n - 1);

  final visibleTileCount = math.max(
    1,
    (ixMax - ixMin + 1) * (iyMax - iyMin + 1),
  );
  // Keep total raster cells responsive across all zoom levels.
  final targetCells = compact ? 750 : 2400;
  final cellsPerTile = math
      .sqrt(targetCells / visibleTileCount)
      .floor()
      .clamp(compact ? 6 : 8, compact ? 14 : 20);
  final stepPx = tilePx / cellsPerTile;

  final positions = <double>[];
  final colors = <int>[];
  final grid = Path();
  final coasts = <Path>[];
  final wraps = <int>{};
  final labels = <(Rect, String)>[];

  for (var iy = iyMin; iy <= iyMax; iy++) {
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      final wrapIndex = (ix - tx) ~/ n;
      final tileRect = Rect.fromLTWH(
        transform.x + ix * tilePx,
        transform.y + iy * tilePx,
        tilePx,
        tilePx,
      );

      if (wraps.add(wrapIndex)) {
        final worldOriginX = transform.x + wrapIndex * worldPx;
        final proj = d3g.geoMercator()
          ..scale = worldPx / (2 * math.pi)
          ..translate = (
            worldOriginX + worldPx * 0.5,
            transform.y + worldPx * 0.5,
          );
        coasts.add(d3g.geoPath(proj).toUiPath(_worldLand));
      }

      final cells = _tileCells(z, tx, iy, cellsPerTile);
      for (var cy = 0; cy < cellsPerTile; cy++) {
        // Edges from whole cell indexes: neighbor cells and tiles share
        // them exactly, so the mesh has no seam.
        final top = transform.y + (iy * cellsPerTile + cy) * stepPx;
        final bottom = transform.y + (iy * cellsPerTile + cy + 1) * stepPx;
        if (top > size.height || bottom < 0) continue;

        for (var cx = 0; cx < cellsPerTile; cx++) {
          final left = transform.x + (ix * cellsPerTile + cx) * stepPx;
          final right = transform.x + (ix * cellsPerTile + cx + 1) * stepPx;
          if (left > size.width || right < 0) continue;

          final i = cy * cellsPerTile + cx;
          final argb = _shadeColor(
            cells.elevation[i],
            cells.hillshade[i],
            basemap,
            dark: dark,
          ).toARGB32();
          positions.addAll(<double>[
            left,
            top,
            right,
            top,
            right,
            bottom,
            left,
            top,
            right,
            bottom,
            left,
            bottom,
          ]);
          for (var k = 0; k < 6; ++k) {
            colors.add(argb);
          }
        }
      }

      grid.addRect(tileRect.deflate(0.5));
      if (!compact && tilePx >= 84) labels.add((tileRect, '$z/$tx/$iy'));
    }
  }

  return _RasterFrame(
    cells: colors.isEmpty
        ? null
        : ui.Vertices.raw(
            ui.VertexMode.triangles,
            Float32List.fromList(positions),
            colors: Int32List.fromList(colors),
          ),
    grid: grid,
    coasts: coasts,
    tileRegion: Rect.fromLTRB(
      transform.x + ixMin * tilePx,
      transform.y + iyMin * tilePx,
      transform.x + (ixMax + 1) * tilePx,
      transform.y + (iyMax + 1) * tilePx,
    ),
    labels: labels,
  );
}

void _paintRasterFrame(
  Canvas canvas,
  Size size,
  _RasterFrame frame, {
  required bool showTileGrid,
  required bool dark,
  required bool compact,
}) {
  final bgColor = dark ? const Color(0xFF061121) : const Color(0xFF1A4373);
  canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);
  if (frame.cells case final cells?) {
    canvas.drawVertices(cells, BlendMode.dst, Paint());
  }

  // Subtle vector coastline crease keeps raster shores crisp. It is a thin
  // separator: a thumbnail leaves it out.
  if (!compact) {
    final coastPaint = Paint()
      ..color = dark
          ? Colors.white.withValues(alpha: 0.28)
          : const Color(0xFF0F172A).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95;
    canvas
      ..save()
      ..clipRect(frame.tileRegion);
    for (final coast in frame.coasts) {
      canvas.drawPath(coast, coastPaint);
    }
    canvas.restore();
  }

  if (showTileGrid) {
    canvas.drawPath(
      frame.grid,
      Paint()
        ..color = Colors.white.withValues(alpha: dark ? 0.34 : 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.6 : 0.9,
    );
    for (final (tileRect, text) in frame.labels) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final badge = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          tileRect.left + 6,
          tileRect.top + 6,
          tp.width + 8,
          tp.height + 4,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        badge,
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.65),
      );
      tp.paint(canvas, Offset(tileRect.left + 10, tileRect.top + 8));
    }
  }
}
