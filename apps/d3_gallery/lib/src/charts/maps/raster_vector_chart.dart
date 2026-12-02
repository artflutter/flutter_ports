// Original code, not ported from D3: Hybrid raster and vector tiles map.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tileBase = 256;

/// World landmasses for vector coastlines and terrain masks.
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

/// Schematic national & continental borders vector layer.
const d3g.GeoMultiLineString _bordersLayer = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
    // US / Canada
    <d3g.GeoPosition>[(-123, 49), (-95, 49), (-84, 46), (-75, 45), (-67, 47)],
    // US / Mexico
    <d3g.GeoPosition>[(-117, 32.5), (-106, 31.8), (-103, 29), (-97.2, 26)],
    // Brazil / Andean borders
    <d3g.GeoPosition>[(-68, 2), (-73, -8), (-66, -16), (-57, -25), (-53, -33)],
    // Argentina / Chile Andes border
    <d3g.GeoPosition>[(-69, -22), (-70, -33), (-72, -45), (-68, -54)],
    // Western / Central Europe borders
    <d3g.GeoPosition>[(-2, 43), (3, 42.5)],
    <d3g.GeoPosition>[(2.5, 51), (8.2, 49), (7.5, 46), (7.5, 43.8)],
    <d3g.GeoPosition>[(14.2, 54), (14.8, 51), (16.5, 48.2), (13.8, 46.5)],
    <d3g.GeoPosition>[(23.5, 54), (24, 48), (28, 46)],
    // Russia / Kazakhstan / China / India
    <d3g.GeoPosition>[(48, 50), (62, 54), (82, 50), (105, 50), (130, 48)],
    <d3g.GeoPosition>[(74, 36), (80, 31), (89, 27.5), (97, 28)],
    <d3g.GeoPosition>[(68, 24), (71, 30), (74, 35)],
    // North / Sub-Saharan Africa borders
    <d3g.GeoPosition>[(-13, 21), (10, 21), (25, 22), (36, 22)],
    <d3g.GeoPosition>[(15, 32), (15, 13), (24, 12), (34, 10)],
  ],
);

/// Major rivers vector layer.
const d3g.GeoMultiLineString _riversLayer = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
    <d3g.GeoPosition>[(-75, -5), (-68, -4), (-60, -3), (-50, 0)],
    <d3g.GeoPosition>[(32, -2), (32, 9), (33, 16), (31, 24), (31, 31)],
    <d3g.GeoPosition>[(-95, 47), (-91, 41), (-90, 35), (-89, 29)],
    <d3g.GeoPosition>[(8, 48), (16, 48), (21, 45), (29, 45)],
    <d3g.GeoPosition>[(95, 34), (104, 30), (114, 31), (121.5, 31.3)],
    <d3g.GeoPosition>[(78, 30), (83, 25.5), (88.5, 22.5)],
  ],
);

final class const _HybridCity({
  required final String name,
  required final double lon,
  required final double lat,
  required final int minZoom,
});

const List<_HybridCity> _cities = <_HybridCity>[
  _HybridCity(name: 'New York', lon: -74, lat: 40.7, minZoom: 1),
  _HybridCity(name: 'London', lon: -0.1, lat: 51.5, minZoom: 1),
  _HybridCity(name: 'Zurich', lon: 8.5, lat: 47.4, minZoom: 2),
  _HybridCity(name: 'Cairo', lon: 31.2, lat: 30, minZoom: 1),
  _HybridCity(name: 'Kathmandu', lon: 85.3, lat: 27.7, minZoom: 2),
  _HybridCity(name: 'Tokyo', lon: 139.7, lat: 35.7, minZoom: 1),
  _HybridCity(name: 'Lima', lon: -77, lat: -12, minZoom: 2),
  _HybridCity(name: 'Santiago', lon: -70.6, lat: -33.4, minZoom: 2),
  _HybridCity(name: 'Denver', lon: -105, lat: 39.7, minZoom: 2),
  _HybridCity(name: 'Nairobi', lon: 36.8, lat: -1.3, minZoom: 2),
  _HybridCity(name: 'Sydney', lon: 151.2, lat: -33.9, minZoom: 1),
  _HybridCity(name: 'Beijing', lon: 116.4, lat: 39.9, minZoom: 2),
];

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

double _reliefElevation(double lon, double lat) {
  final rl = lon * math.pi / 180.0;
  final rp = lat * math.pi / 180.0;

  double gauss(double cLon, double cLat, double sLon, double sLat, double amp) {
    var dx = lon - cLon;
    if (dx > 180) dx -= 360;
    if (dx < -180) dx += 360;
    final dy = lat - cLat;
    final d2 = (dx * dx) / (sLon * sLon) + (dy * dy) / (sLat * sLat);
    if (d2 > 14) return 0;
    return amp * math.exp(-0.5 * d2);
  }

  final harmonic =
      420.0 * math.sin(rl * 3.5 + 0.3) * math.cos(rp * 3.1) +
      240.0 * math.sin(rl * 8.1 - rp * 6.4) +
      130.0 * math.cos(rl * 15.0 + rp * 12.0);

  if (d3g.geoContains(_worldLand, (lon, lat))) {
    final land =
        240.0 +
        gauss(87, 33, 18, 9, 5300) +
        gauss(-70, -18, 5, 22, 4200) +
        gauss(-111, 42, 10, 15, 3100) +
        gauss(10, 46, 9, 5, 2800) +
        gauss(37, 4, 9, 14, 2400) +
        gauss(-42, 72, 16, 10, 2900) +
        gauss(136, -24, 15, 9, 850) +
        harmonic * 0.8;
    return land.clamp(20.0, 6100.0);
  }
  final ocean =
      -3200.0 +
      gauss(-30, 8, 9, 34, 1500) +
      gauss(145, 18, 8, 14, -2200) +
      harmonic * 0.6;
  return ocean.clamp(-6200.0, -50.0);
}

Color _reliefColor(double elev, double shade, {required bool dark}) {
  final Color base;
  if (elev < 0) {
    final t = ((elev + 6000.0) / 6000.0).clamp(0.0, 1.0);
    base = Color.lerp(
      dark ? const Color(0xFF0A192F) : const Color(0xFF33658A),
      dark ? const Color(0xFF1D4D73) : const Color(0xFFB5D8F2),
      t,
    )!;
  } else if (elev < 1100) {
    final t = (elev / 1100.0).clamp(0.0, 1.0);
    base = Color.lerp(
      dark ? const Color(0xFF234D3C) : const Color(0xFF9AC58E),
      dark ? const Color(0xFF536B46) : const Color(0xFFD6DC9B),
      t,
    )!;
  } else if (elev < 2800) {
    final t = ((elev - 1100.0) / 1700.0).clamp(0.0, 1.0);
    base = Color.lerp(
      dark ? const Color(0xFF6E5C42) : const Color(0xFFE0C58E),
      dark ? const Color(0xFF8E6C51) : const Color(0xFFB98B68),
      t,
    )!;
  } else {
    final t = ((elev - 2800.0) / 3000.0).clamp(0.0, 1.0);
    base = Color.lerp(
      dark ? const Color(0xFFA08572) : const Color(0xFFB08A72),
      dark ? const Color(0xFFE2E8F0) : const Color(0xFFF8FAFC),
      t,
    )!;
  }
  final s = shade.clamp(0.68, 1.24);
  return Color.fromARGB(
    255,
    (base.r * 255 * s).round().clamp(0, 255),
    (base.g * 255 * s).round().clamp(0, 255),
    (base.b * 255 * s).round().clamp(0, 255),
  );
}

/// Live miniature thumbnail for the Raster & vector hybrid map card.
class const RasterVectorThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [RasterVectorThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HybridThumbPainter(
        colorScheme: scheme,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _HybridThumbPainter({
  required final ColorScheme colorScheme,

  /// The device pixel ratio of the view: the thin vector strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = math.max<double>(1.9, size.width / _tileBase * 1.45);
    final (ux, uy) = _lonLatToUnit(18, 36);
    final worldPx = _tileBase * k;
    final t = ZoomTransform(
      k,
      size.width * 0.5 - ux * worldPx,
      size.height * 0.5 - uy * worldPx,
    );
    _paintHybridMap(
      canvas,
      size,
      transform: t,
      rasterOpacity: 0.88,
      showVectorOverlay: true,
      showTileGrid: false,
      colorScheme: colorScheme,
      compact: true,
      devicePixelRatio: devicePixelRatio,
      frame: _thumbnailFrames.putIfAbsent(
        (size, colorScheme.brightness == Brightness.dark),
        () {
          if (_thumbnailFrames.length > 8) _thumbnailFrames.clear();
          return _HybridFrame();
        },
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _HybridThumbPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive hybrid raster shaded-relief and crisp vector overlay map
/// (`@d3/raster-vector`).
class const RasterVectorPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [RasterVectorPage].
  this;

  @override
  State<RasterVectorPage> createState() => _RasterVectorPageState();
}

class _RasterVectorPageState()
    extends State<RasterVectorPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1.0, 24.0)
    ..duration = 480;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  double _rasterOpacity = 0.85;
  bool _showVectorOverlay = true;
  bool _showTileGrid = false;
  bool _initialized = false;
  Size _lastSize = const Size(760, 460);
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Raster ${(_rasterOpacity * 100).round()}%',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
              SizedBox(
                width: 132,
                child: Slider(
                  value: _rasterOpacity,
                  onChanged: (v) => setState(() => _rasterOpacity = v),
                ),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Vector overlay'),
            selected: _showVectorOverlay,
            onSelected: (v) => setState(() => _showVectorOverlay = v),
          ),
          FilterChip(
            label: const Text('Tile grid'),
            selected: _showTileGrid,
            onSelected: (v) => setState(() => _showTileGrid = v),
          ),
          FilledButton.tonal(
            onPressed: () => _flyTo(12, 46, 7.5),
            child: const Text('Alps'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(86, 30, 5.5),
            child: const Text('Himalayas'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(-70, -18, 4.5),
            child: const Text('Andes'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(15, 22, 2.2),
            child: const Text('World'),
          ),
          IconButton.outlined(
            tooltip: 'Zoom in',
            onPressed: () => _zoom.scaleBy(2, animate: true),
            icon: const Icon(Icons.add, size: 18),
          ),
          IconButton.outlined(
            tooltip: 'Zoom out',
            onPressed: () => _zoom.scaleBy(0.5, animate: true),
            icon: const Icon(Icons.remove, size: 18),
          ),
        ],
      ),
      readout: ValueListenableBuilder<ZoomTransform>(
        valueListenable: _zoom,
        builder: (context, t, _) {
          final z = (math.log(t.k) / math.ln2).floor().clamp(0, 5);
          final worldPx = _tileBase * t.k;
          final (lon, lat) = _unitToLonLat(
            (_lastSize.width * 0.5 - t.x) / worldPx,
            (_lastSize.height * 0.5 - t.y) / worldPx,
          );
          final ns = lat >= 0 ? 'N' : 'S';
          final ew = lon >= 0 ? 'E' : 'W';
          final vecLabel = _showVectorOverlay ? 'ON' : 'OFF';
          return Text(
            'z=$z (k=${t.k.toStringAsFixed(1)}×) · '
            'raster ${(_rasterOpacity * 100).round()}% · '
            'vectors $vecLabel · '
            'center ${lat.abs().toStringAsFixed(1)}°$ns, '
            '${lon.abs().toStringAsFixed(1)}°$ew',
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
            final initial = _transformFor(22, 34, 3.2, size);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _zoom.transform(initial);
            });
          }

          return D3ZoomView(
            controller: _zoom,
            child: CustomPaint(
              size: size,
              painter: _HybridPainter(
                controller: _zoom,
                rasterOpacity: _rasterOpacity,
                showVectorOverlay: _showVectorOverlay,
                showTileGrid: _showTileGrid,
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView) and '
          'flutter_d3_geo_port (geoMercator, geoPath, geoContains). Composites '
          'a procedural shaded-relief raster basemap with adjustable opacity '
          'under crisp vector coastlines, national borders, rivers, and city '
          'annotations.',
    );
  }
}

class _HybridPainter({
  required final D3ZoomController controller,
  required final double rasterOpacity,
  required final bool showVectorOverlay,
  required final bool showTileGrid,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    _paintHybridMap(
      canvas,
      size,
      transform: controller.value,
      rasterOpacity: rasterOpacity,
      showVectorOverlay: showVectorOverlay,
      showTileGrid: showTileGrid,
      colorScheme: colorScheme,
      compact: false,
    );
  }

  @override
  bool shouldRepaint(covariant _HybridPainter oldDelegate) =>
      rasterOpacity != oldDelegate.rasterOpacity ||
      showVectorOverlay != oldDelegate.showVectorOverlay ||
      showTileGrid != oldDelegate.showTileGrid ||
      colorScheme != oldDelegate.colorScheme;
}

/// The elevation and the hillshade of each cell of one tile.
final class _TileCells({
  required final Float64List elevation,
  required final Float64List shade,
});

/// Tile cells by zoom, tile and cell count: a pan, a zoom or an opacity
/// frame samples the relief only for the tiles that it has not seen.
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
  final shade = Float64List(cellsPerTile * cellsPerTile);
  for (var cy = 0; cy < cellsPerTile; cy++) {
    final uy = (ty + (cy + 0.5) / cellsPerTile) / n;
    for (var cx = 0; cx < cellsPerTile; cx++) {
      final ux = (tx + (cx + 0.5) / cellsPerTile) / n;
      final (lon, lat) = _unitToLonLat(ux, uy);
      final (lonE, latE) = _unitToLonLat(ux + du, uy);
      final (lonS, latS) = _unitToLonLat(ux, (uy + du).clamp(0.0, 1.0));
      final e0 = _reliefElevation(lon, lat);
      final eE = _reliefElevation(lonE, latE);
      final eS = _reliefElevation(lonS, latS);
      final i = cy * cellsPerTile + cx;
      elevation[i] = e0;
      shade[i] = 1.0 - (eE - e0) / 5600.0 - (eS - e0) / 5600.0;
    }
  }
  return _tileCellCache[key] = _TileCells(elevation: elevation, shade: shade);
}

/// The geometry of one view that a repaint at the same view reuses: the
/// relief cells as one triangle mesh and the vector paths of each world
/// copy.
final class _HybridFrame() {
  /// The relief mesh, built at the first paint.
  ui.Vertices? cells;

  /// Whether [cells] is built.
  bool cellsBuilt = false;

  /// The vector paths by world copy.
  final Map<int, _HybridWrapBundle> wrapBundles = <int, _HybridWrapBundle>{};
}

/// The thumbnail frames by size and brightness: the thumbnail view is fixed.
final Map<(Size, bool), _HybridFrame> _thumbnailFrames =
    <(Size, bool), _HybridFrame>{};

final class const _HybridWrapBundle({
  required final Path land,
  required final Path borders,
  required final Path rivers,
  required final d3g.GeoProjection proj,
});

void _paintHybridMap(
  Canvas canvas,
  Size size, {
  required ZoomTransform transform,
  required double rasterOpacity,
  required bool showVectorOverlay,
  required bool showTileGrid,
  required ColorScheme colorScheme,
  required bool compact,
  double devicePixelRatio = 1,
  _HybridFrame? frame,
}) {
  final view = frame ?? _HybridFrame();
  final dark = colorScheme.brightness == Brightness.dark;
  final baseBg = dark ? const Color(0xFF0B1626) : const Color(0xFFEAF3FC);
  canvas.drawRect(Offset.zero & size, Paint()..color = baseBg);

  final z = (math.log(transform.k) / math.ln2).floor().clamp(0, 5);
  final n = 1 << z;
  final worldPx = _tileBase * transform.k;
  final tilePx = worldPx / n;

  final ixMin = ((-transform.x) / tilePx).floor();
  final ixMax = ((size.width - transform.x) / tilePx).floor();
  final iyMin = ((-transform.y) / tilePx).floor().clamp(0, n - 1);
  final iyMax = ((size.height - transform.y) / tilePx).floor().clamp(0, n - 1);

  final visibleTiles = math.max(1, (ixMax - ixMin + 1) * (iyMax - iyMin + 1));
  final targetCells = compact ? 700 : 2200;
  final cellsPerTile = math
      .sqrt(targetCells / visibleTiles)
      .floor()
      .clamp(compact ? 6 : 8, compact ? 14 : 18);

  final wrapBundles = view.wrapBundles;

  // Layer 1: Shaded-relief raster tiles. The thumbnail draws one rect per
  // cell; the page draws one triangle mesh for all cells.
  if (rasterOpacity > 0.01 && compact) {
    final cellPaint = Paint();
    for (var iy = iyMin; iy <= iyMax; iy++) {
      for (var ix = ixMin; ix <= ixMax; ix++) {
        final tx = ((ix % n) + n) % n;
        final tileRect = Rect.fromLTWH(
          transform.x + ix * tilePx,
          transform.y + iy * tilePx,
          tilePx,
          tilePx,
        );
        canvas
          ..save()
          ..clipRect(tileRect);

        final cells = _tileCells(z, tx, iy, cellsPerTile);
        final stepPx = tilePx / cellsPerTile;
        for (var cy = 0; cy < cellsPerTile; cy++) {
          final cellTop = tileRect.top + cy * stepPx;
          if (cellTop > size.height || cellTop + stepPx < 0) continue;
          for (var cx = 0; cx < cellsPerTile; cx++) {
            final cellLeft = tileRect.left + cx * stepPx;
            if (cellLeft > size.width || cellLeft + stepPx < 0) continue;
            final i = cy * cellsPerTile + cx;
            cellPaint.color = _reliefColor(
              cells.elevation[i],
              cells.shade[i],
              dark: dark,
            ).withValues(alpha: rasterOpacity);
            canvas.drawRect(
              Rect.fromLTWH(cellLeft, cellTop, stepPx + 0.7, stepPx + 0.7),
              cellPaint,
            );
          }
        }
        canvas.restore();
      }
    }
  } else if (rasterOpacity > 0.01) {
    if (!view.cellsBuilt) {
      view
        ..cellsBuilt = true
        ..cells = _buildReliefCells(
          size,
          transform: transform,
          z: z,
          cellsPerTile: cellsPerTile,
          ixMin: ixMin,
          ixMax: ixMax,
          iyMin: iyMin,
          iyMax: iyMax,
          rasterOpacity: rasterOpacity,
          dark: dark,
        );
    }
    if (view.cells case final cells?) {
      canvas.drawVertices(cells, BlendMode.dst, Paint());
    }
  }

  // Layer 2: Crisp vector overlay (coastlines, borders, rivers, cities)
  if (showVectorOverlay) {
    final coastColor = dark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);
    final borderColor = dark
        ? const Color(0xFFFDE047).withValues(alpha: 0.78)
        : const Color(0xFFB45309).withValues(alpha: 0.82);
    final riverColor = dark ? const Color(0xFF38BDF8) : const Color(0xFF1D4ED8);
    final landTint = dark
        ? const Color(0xFF1E293B).withValues(alpha: 0.35 * (1 - rasterOpacity))
        : const Color(0xFFCBD5E1).withValues(alpha: 0.45 * (1 - rasterOpacity));

    final wrapIndices = <int>{};
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      wrapIndices.add((ix - tx) ~/ n);
    }

    for (final wrapIndex in wrapIndices) {
      final bundle = wrapBundles.putIfAbsent(wrapIndex, () {
        final worldOriginX = transform.x + wrapIndex * worldPx;
        final proj = d3g.geoMercator()
          ..scale = worldPx / (2 * math.pi)
          ..translate = (
            worldOriginX + worldPx * 0.5,
            transform.y + worldPx * 0.5,
          );
        final pathGen = d3g.geoPath(proj);
        return _HybridWrapBundle(
          land: pathGen.toUiPath(_worldLand),
          borders: pathGen.toUiPath(_bordersLayer),
          rivers: pathGen.toUiPath(_riversLayer),
          proj: proj,
        );
      });

      if (rasterOpacity < 0.99) {
        canvas.drawPath(bundle.land, Paint()..color = landTint);
      }

      // The thumbnail strokes are hairlines (width 0, one device pixel), the
      // cheapest stroke on the web renderer; the alpha scaled by
      // width * devicePixelRatio keeps the ink of the old logical width.
      canvas
        ..drawPath(
          bundle.rivers,
          Paint()
            ..color = riverColor.withValues(
              alpha: compact ? (0.85 * devicePixelRatio).clamp(0.0, 1.0) : 0.85,
            )
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = compact ? 0 : 1.5,
        )
        ..drawPath(
          bundle.borders,
          Paint()
            ..color = compact
                ? borderColor.withValues(
                    alpha: (borderColor.a * 0.85 * devicePixelRatio).clamp(
                      0.0,
                      1.0,
                    ),
                  )
                : borderColor
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = compact ? 0 : 1.35,
        )
        ..drawPath(
          bundle.land,
          Paint()
            ..color = coastColor.withValues(
              alpha: compact
                  ? (0.85 * 0.8 * devicePixelRatio).clamp(0.0, 1.0)
                  : 0.85,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 0 : 1.25,
        );

      final dotFill = Paint()..color = colorScheme.error;
      final dotHalo = Paint()..color = colorScheme.surfaceContainerLowest;
      for (final city in _cities) {
        if (!compact && z < city.minZoom) continue;
        if (compact && city.minZoom > 2) continue;
        final pt = bundle.proj((city.lon, city.lat));
        if (pt == null) continue;
        final pos = Offset(pt.$1, pt.$2);
        if (pos.dx < -40 ||
            pos.dx > size.width + 40 ||
            pos.dy < -20 ||
            pos.dy > size.height + 20) {
          continue;
        }
        canvas
          ..drawCircle(pos, compact ? 2.4 : 4.2, dotHalo)
          ..drawCircle(pos, compact ? 1.5 : 2.6, dotFill);

        if (!compact) {
          final tp = TextPainter(
            text: TextSpan(
              text: city.name,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                pos.dx + 5,
                pos.dy - tp.height * 0.5 - 1.5,
                tp.width + 6,
                tp.height + 3,
              ),
              const Radius.circular(3),
            ),
            Paint()
              ..color = colorScheme.surfaceContainerLowest.withValues(
                alpha: 0.82,
              ),
          );
          tp.paint(canvas, Offset(pos.dx + 8, pos.dy - tp.height * 0.5));
        }
      }
    }
  }

  // Optional tile coordinate overlay
  if (showTileGrid) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: dark ? 0.35 : 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (var iy = iyMin; iy <= iyMax; iy++) {
      for (var ix = ixMin; ix <= ixMax; ix++) {
        final tx = ((ix % n) + n) % n;
        final tileRect = Rect.fromLTWH(
          transform.x + ix * tilePx,
          transform.y + iy * tilePx,
          tilePx,
          tilePx,
        );
        canvas.drawRect(tileRect.deflate(0.5), gridPaint);
        if (!compact && tilePx >= 84) {
          final tp = TextPainter(
            text: TextSpan(
              text: '$z/$tx/$iy',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                tileRect.left + 6,
                tileRect.top + 6,
                tp.width + 8,
                tp.height + 4,
              ),
              const Radius.circular(4),
            ),
            Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.65),
          );
          tp.paint(canvas, Offset(tileRect.left + 10, tileRect.top + 8));
        }
      }
    }
  }
}

ui.Vertices? _buildReliefCells(
  Size size, {
  required ZoomTransform transform,
  required int z,
  required int cellsPerTile,
  required int ixMin,
  required int ixMax,
  required int iyMin,
  required int iyMax,
  required double rasterOpacity,
  required bool dark,
}) {
  final n = 1 << z;
  final stepPx = _tileBase * transform.k / n / cellsPerTile;
  final positions = <double>[];
  final colors = <int>[];
  for (var iy = iyMin; iy <= iyMax; iy++) {
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      final cells = _tileCells(z, tx, iy, cellsPerTile);
      for (var cy = 0; cy < cellsPerTile; cy++) {
        // Edges from whole cell indexes: neighbor cells and tiles share
        // them exactly, so the mesh has no seam and no double alpha.
        final top = transform.y + (iy * cellsPerTile + cy) * stepPx;
        final bottom = transform.y + (iy * cellsPerTile + cy + 1) * stepPx;
        if (top > size.height || bottom < 0) continue;
        for (var cx = 0; cx < cellsPerTile; cx++) {
          final left = transform.x + (ix * cellsPerTile + cx) * stepPx;
          final right = transform.x + (ix * cellsPerTile + cx + 1) * stepPx;
          if (left > size.width || right < 0) continue;
          final i = cy * cellsPerTile + cx;
          final argb = _reliefColor(
            cells.elevation[i],
            cells.shade[i],
            dark: dark,
          ).withValues(alpha: rasterOpacity).toARGB32();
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
    }
  }
  if (colors.isEmpty) return null;
  return ui.Vertices.raw(
    ui.VertexMode.triangles,
    Float32List.fromList(positions),
    colors: Int32List.fromList(colors),
  );
}
