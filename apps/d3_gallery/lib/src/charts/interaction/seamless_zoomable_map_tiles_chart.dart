// Original code, not ported from D3: Seamless zoomable map tiles (@d3/seamless-zoomable-map-tiles).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tileBase = 256;

final class const _CityMarker({
  required final String name,
  required final double lon,
  required final double lat,
  required final int minZoom,
});

const List<_CityMarker> _cities = <_CityMarker>[
  _CityMarker(name: 'New York', lon: -74, lat: 40.7, minZoom: 1),
  _CityMarker(name: 'London', lon: -0.1, lat: 51.5, minZoom: 1),
  _CityMarker(name: 'Tokyo', lon: 139.7, lat: 35.7, minZoom: 1),
  _CityMarker(name: 'São Paulo', lon: -46.6, lat: -23.6, minZoom: 1),
  _CityMarker(name: 'Sydney', lon: 151.2, lat: -33.9, minZoom: 1),
  _CityMarker(name: 'Cairo', lon: 31.2, lat: 30, minZoom: 2),
  _CityMarker(name: 'San Francisco', lon: -122.4, lat: 37.8, minZoom: 2),
  _CityMarker(name: 'Paris', lon: 2.35, lat: 48.85, minZoom: 2),
  _CityMarker(name: 'Mumbai', lon: 72.88, lat: 19.08, minZoom: 2),
  _CityMarker(name: 'Singapore', lon: 103.8, lat: 1.35, minZoom: 2),
  _CityMarker(name: 'Cape Town', lon: 18.4, lat: -33.9, minZoom: 2),
  _CityMarker(name: 'Reykjavik', lon: -21.9, lat: 64.1, minZoom: 3),
  _CityMarker(name: 'Rome', lon: 12.5, lat: 41.9, minZoom: 3),
  _CityMarker(name: 'Berlin', lon: 13.4, lat: 52.5, minZoom: 3),
  _CityMarker(name: 'Seoul', lon: 127, lat: 37.6, minZoom: 3),
  _CityMarker(name: 'Mexico City', lon: -99.1, lat: 19.4, minZoom: 3),
  _CityMarker(name: 'Buenos Aires', lon: -58.4, lat: -34.6, minZoom: 3),
  _CityMarker(name: 'Nairobi', lon: 36.8, lat: -1.3, minZoom: 3),
];

/// World continent polygons in `(lon, lat)` degrees for crisp procedural
/// Web Mercator XYZ map tiles.
const d3g.GeoMultiPolygon _tileLand = d3g.GeoMultiPolygon(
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

/// Computes Web Mercator normalized world coordinates `[0..1, 0..1]` for
/// `(lon, lat)` in degrees.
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

/// Converts normalized Web Mercator coordinates `(ux, uy)` back into
/// `(lon, lat)` degrees.
(double, double) _unitToLonLat(double ux, double uy) {
  final wrappedX = ((ux % 1.0) + 1.0) % 1.0;
  final lon = wrappedX * 360.0 - 180.0;
  final n = math.pi - 2.0 * math.pi * uy.clamp(0.0, 1.0);
  final lat = math.atan((math.exp(n) - math.exp(-n)) * 0.5) * 180.0 / math.pi;
  return (lon, lat);
}

/// Live miniature thumbnail for the Seamless zoomable map tiles gallery card.
class const SeamlessZoomableMapTilesThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [SeamlessZoomableMapTilesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TileThumbPainter(
        colorScheme: scheme,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _TileThumbPainter({
  required final ColorScheme colorScheme,
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = math.max<double>(1.2, size.width / _tileBase);
    final t = ZoomTransform(
      k,
      size.width * 0.5 - _tileBase * 0.5 * k,
      size.height * 0.5 - _tileBase * 0.46 * k,
    );
    _paintTiles(
      canvas,
      size,
      transform: t,
      showTileGrid: true,
      colorScheme: colorScheme,
      compact: true,
      devicePixelRatio: devicePixelRatio,
    );
  }

  @override
  bool shouldRepaint(covariant _TileThumbPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Seamless zoomable map tiles (`@d3/seamless-zoomable-map-tiles`).
class const SeamlessZoomableMapTilesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SeamlessZoomableMapTilesPage].
  this;

  @override
  State<SeamlessZoomableMapTilesPage> createState() =>
      _SeamlessZoomableMapTilesPageState();
}

class _SeamlessZoomableMapTilesPageState()
    extends State<SeamlessZoomableMapTilesPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1.0, 64.0)
    ..duration = 520;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  bool _showTileGrid = true;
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

  void _flyTo(double lon, double lat, double k, {bool animate = true}) {
    _zoom.transform(_transformFor(lon, lat, k, _lastSize), animate: animate);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => _flyTo(0, 20, 2.2),
            icon: const Icon(Icons.public, size: 16),
            label: const Text('World'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(10, 48, 9),
            child: const Text('Europe'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(-88, 32, 6.5),
            child: const Text('Americas'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(126, 33, 8),
            child: const Text('East Asia'),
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
          FilterChip(
            label: const Text('Tile grid (z/x/y)'),
            selected: _showTileGrid,
            onSelected: (v) => setState(() => _showTileGrid = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<ZoomTransform>(
        valueListenable: _zoom,
        builder: (context, t, _) {
          final z = (math.log(t.k) / math.ln2).floor().clamp(0, 6);
          final n = 1 << z;
          final worldPx = _tileBase * t.k;
          final tilePx = worldPx / n;
          final ixMin = ((-t.x) / tilePx).floor();
          final ixMax = ((_lastSize.width - t.x) / tilePx).floor();
          final iyMin = ((-t.y) / tilePx).floor().clamp(0, n - 1);
          final iyMax = ((_lastSize.height - t.y) / tilePx).floor().clamp(
            0,
            n - 1,
          );
          final visibleTiles =
              math.max(0, ixMax - ixMin + 1) * math.max(0, iyMax - iyMin + 1);
          final centerUx = (_lastSize.width * 0.5 - t.x) / worldPx;
          final centerUy = (_lastSize.height * 0.5 - t.y) / worldPx;
          final (lon, lat) = _unitToLonLat(centerUx, centerUy);
          final ns = lat >= 0 ? 'N' : 'S';
          final ew = lon >= 0 ? 'E' : 'W';
          return Text(
            'Zoom z=$z (k=${t.k.toStringAsFixed(2)}×) · '
            '$visibleTiles tiles · '
            'center ${lat.abs().toStringAsFixed(1)}°$ns, '
            '${lon.abs().toStringAsFixed(1)}°$ew',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
            final initial = _transformFor(0, 20, 2.2, size);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _zoom.transform(initial);
              }
            });
          }

          return D3ZoomView(
            controller: _zoom,
            child: CustomPaint(
              size: size,
              painter: _SeamlessTilesPainter(
                controller: _zoom,
                showTileGrid: _showTileGrid,
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView, '
          'interpolateZoom) and flutter_d3_geo_port (geoMercator, geoPath, '
          'geoGraticule10). Dynamically computes Web Mercator XYZ tile '
          'coordinates with continuous fractional scaling between zoom levels.',
    );
  }
}

class _SeamlessTilesPainter({
  required final D3ZoomController controller,
  required final bool showTileGrid,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    _paintTiles(
      canvas,
      size,
      transform: controller.value,
      showTileGrid: showTileGrid,
      colorScheme: colorScheme,
      compact: false,
    );
  }

  @override
  bool shouldRepaint(covariant _SeamlessTilesPainter oldDelegate) =>
      showTileGrid != oldDelegate.showTileGrid ||
      colorScheme != oldDelegate.colorScheme;
}

void _paintTiles(
  Canvas canvas,
  Size size, {
  required ZoomTransform transform,
  required bool showTileGrid,
  required ColorScheme colorScheme,
  required bool compact,
  double devicePixelRatio = 1,
}) {
  final dark = colorScheme.brightness == Brightness.dark;
  final bgColor = dark ? const Color(0xFF0B1626) : const Color(0xFFD6E9FA);
  canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

  final z = (math.log(transform.k) / math.ln2).floor().clamp(0, 6);
  final n = 1 << z;
  final worldPx = _tileBase * transform.k;
  final tilePx = worldPx / n;

  final ixMin = ((-transform.x) / tilePx).floor();
  final ixMax = ((size.width - transform.x) / tilePx).floor();
  final iyMin = ((-transform.y) / tilePx).floor().clamp(0, n - 1);
  final iyMax = ((size.height - transform.y) / tilePx).floor().clamp(0, n - 1);

  final oceanLight = dark ? const Color(0xFF122640) : const Color(0xFFCCE4F7);
  final oceanDeep = dark ? const Color(0xFF0E1D33) : const Color(0xFFBBD9F2);
  final landFill = dark ? const Color(0xFF2B5B47) : const Color(0xFFDCE8CE);
  final landStroke = dark ? const Color(0xFF56A884) : const Color(0xFF6B8E6E);
  final graticuleColor = dark
      ? Colors.white.withValues(alpha: 0.08)
      : const Color(0xFF334155).withValues(alpha: 0.14);
  final tileBorderColor = dark
      ? const Color(0xFF38BDF8).withValues(alpha: 0.35)
      : const Color(0xFF0284C7).withValues(alpha: 0.35);

  if (iyMin > iyMax || ixMin > ixMax) return;

  // The tiles of one world wrap form one rectangle, and every tile of a wrap
  // draws the same world paths clipped to itself. Each layer is drawn once:
  // the checkerboard as one Path per tint, then for each wrap the graticule,
  // the land and the cities clipped to the rectangle of its tiles, then all
  // tile borders as one stroke Path. Each pixel belongs to one tile, so the
  // look is that of the per-tile drawing.
  final rowsTop = transform.y + iyMin * tilePx;
  final rowsHeight = (iyMax - iyMin + 1) * tilePx;

  // Subtle checkerboard bathymetry tint distinguishes individual XYZ tiles.
  final lightTiles = Path();
  final deepTiles = Path();
  final borders = Path();
  for (var iy = iyMin; iy <= iyMax; iy++) {
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      final tileRect = Rect.fromLTWH(
        transform.x + ix * tilePx,
        transform.y + iy * tilePx,
        tilePx,
        tilePx,
      );
      ((tx + iy).isEven ? lightTiles : deepTiles).addRect(tileRect);
      if (showTileGrid) borders.addRect(tileRect.deflate(0.5));
    }
  }
  canvas
    ..drawPath(lightTiles, Paint()..color = oceanLight)
    ..drawPath(deepTiles, Paint()..color = oceanDeep);

  final graticulePaint = Paint()
    ..color = graticuleColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.7;
  final landFillPaint = Paint()..color = landFill;
  // In the thumbnail, the 0.7 px land and tile border strokes are hairlines
  // (width 0, one device pixel), the cheapest stroke on the web renderer; the
  // alpha scaled by width * devicePixelRatio keeps the ink of the old width.
  double thumbAlpha(Color c) => (c.a * 0.7 * devicePixelRatio).clamp(0.0, 1.0);
  final landStrokePaint = Paint()
    ..color = compact
        ? landStroke.withValues(alpha: thumbAlpha(landStroke))
        : landStroke
    ..style = PaintingStyle.stroke
    ..strokeWidth = compact ? 0 : 1.0;
  final dotPaint = Paint()..color = colorScheme.primary;
  final haloPaint = Paint()..color = colorScheme.surfaceContainerLowest;

  final wrapFirst = (ixMin / n).floor();
  final wrapLast = (ixMax / n).floor();
  for (var wrapIndex = wrapFirst; wrapIndex <= wrapLast; wrapIndex++) {
    final colFirst = math.max(ixMin, wrapIndex * n);
    final colLast = math.min(ixMax, wrapIndex * n + n - 1);
    final wrapRect = Rect.fromLTWH(
      transform.x + colFirst * tilePx,
      rowsTop,
      (colLast - colFirst + 1) * tilePx,
      rowsHeight,
    );

    final worldOriginX = transform.x + wrapIndex * worldPx;
    final proj = d3g.geoMercator()
      ..scale = worldPx / (2 * math.pi)
      ..translate = (worldOriginX + worldPx * 0.5, transform.y + worldPx * 0.5);
    final pathGen = d3g.geoPath(proj);
    final landPath = pathGen.toUiPath(_tileLand);

    canvas
      ..save()
      ..clipRect(wrapRect);
    // The thumbnail leaves out the faint sub-pixel graticule.
    if (!compact) canvas.drawPath(pathGen.toUiPath(_graticule), graticulePaint);
    canvas
      ..drawPath(landPath, landFillPaint)
      ..drawPath(landPath, landStrokePaint);

    if (!compact) {
      for (final city in _cities) {
        if (z < city.minZoom) continue;
        final pt = proj((city.lon, city.lat));
        if (pt == null) continue;
        final pos = Offset(pt.$1, pt.$2);
        if (!wrapRect.inflate(60).contains(pos)) continue;
        canvas
          ..drawCircle(pos, 4.2, haloPaint)
          ..drawCircle(pos, 2.7, dotPaint);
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
        tp.paint(canvas, Offset(pos.dx + 6, pos.dy - tp.height * 0.5));
      }
    }
    canvas.restore();
  }

  if (!showTileGrid) return;
  canvas.drawPath(
    borders,
    Paint()
      ..color = compact
          ? tileBorderColor.withValues(alpha: thumbAlpha(tileBorderColor))
          : tileBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.0,
  );
  if (compact || tilePx < 72) return;

  final labelStyle = TextStyle(
    color: dark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
    fontSize: 10,
    fontWeight: FontWeight.w600,
    fontFamily: 'monospace',
  );
  final badgePaint = Paint()
    ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.78);
  for (var iy = iyMin; iy <= iyMax; iy++) {
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      final left = transform.x + ix * tilePx;
      final top = transform.y + iy * tilePx;
      final label = TextPainter(
        text: TextSpan(text: '$z/$tx/$iy', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 6, top + 6, label.width + 8, label.height + 4),
        const Radius.circular(4),
      );
      canvas.drawRRect(badgeRect, badgePaint);
      label.paint(canvas, Offset(left + 10, top + 8));
    }
  }
}
