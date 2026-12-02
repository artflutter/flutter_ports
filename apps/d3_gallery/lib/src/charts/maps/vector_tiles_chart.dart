// Original code, not ported from D3: Layered vector map tiles.

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tileBase = 256;

/// Landmass vector layer.
const d3g.GeoMultiPolygon _landLayer = d3g.GeoMultiPolygon(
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

/// Protected greenbelt / forest parks & highland contours vector polygons.
const d3g.GeoMultiPolygon _parksLayer = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    // Amazon Basin
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-72, 2),
        (-54, 1),
        (-50, -8),
        (-62, -13),
        (-73, -8),
        (-72, 2),
      ],
    ],
    // Congo Rainforest
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(14, 4), (28, 3), (29, -6), (16, -6), (14, 4)],
    ],
    // Boreal Canada Parks
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-125, 60),
        (-92, 58),
        (-86, 51),
        (-116, 50),
        (-125, 60),
      ],
    ],
    // Yellowstone / Rocky Mountain Parks
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-114, 47),
        (-106, 46),
        (-105, 38),
        (-113, 39),
        (-114, 47),
      ],
    ],
    // Alpine & Central European Greenbelt
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(5, 48), (17, 49), (16, 45), (6, 45), (5, 48)],
    ],
    // Scandinavian Taiga
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(10, 64), (26, 67), (28, 60), (12, 59), (10, 64)],
    ],
    // Siberian Taiga
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(68, 66), (126, 65), (124, 55), (72, 56), (68, 66)],
    ],
    // Himalayan Reserve
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[(76, 36), (98, 35), (96, 28), (78, 29), (76, 36)],
    ],
  ],
);

/// Major river network vector layer.
const d3g.GeoMultiLineString _riversLayer = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
    // Amazon
    <d3g.GeoPosition>[(-75, -5), (-68, -4), (-60, -3), (-50, 0)],
    // Nile
    <d3g.GeoPosition>[(32, -2), (32, 9), (33, 16), (31, 24), (31, 31)],
    // Mississippi
    <d3g.GeoPosition>[(-95, 47), (-91, 41), (-90, 35), (-89, 29)],
    // Danube
    <d3g.GeoPosition>[(8, 48), (16, 48), (21, 45), (29, 45)],
    // Rhine
    <d3g.GeoPosition>[(9, 46.5), (8, 49.5), (6.5, 51.5), (4.2, 52)],
    // Yangtze
    <d3g.GeoPosition>[(95, 34), (104, 30), (114, 31), (121.5, 31.3)],
    // Congo
    <d3g.GeoPosition>[(26, -7), (25, 1), (18, 0), (12.5, -6)],
    // Murray
    <d3g.GeoPosition>[(148, -36), (144, -35), (139, -35.5)],
  ],
);

/// Major transcontinental highways & transit arteries.
const d3g.GeoMultiLineString
_roadsLayer = d3g.GeoMultiLineString(<List<d3g.GeoPosition>>[
  // US Coast-to-Coast I-80 / I-90
  <d3g.GeoPosition>[
    (-122.4, 37.8),
    (-112, 40.8),
    (-96, 41.3),
    (-87.6, 41.9),
    (-74, 40.7),
  ],
  // US East Coast I-95
  <d3g.GeoPosition>[(-71.1, 42.4), (-74, 40.7), (-77, 38.9), (-80.2, 25.8)],
  // US West Coast I-5
  <d3g.GeoPosition>[
    (-122.3, 47.6),
    (-122.7, 45.5),
    (-122.4, 37.8),
    (-118.2, 34.1),
  ],
  // Pan-American Corridor
  <d3g.GeoPosition>[
    (-104, 29),
    (-99.1, 19.4),
    (-84, 10),
    (-77, -12),
    (-70.6, -33.4),
    (-58.4, -34.6),
  ],
  // Trans-European West-East E40
  <d3g.GeoPosition>[
    (-3.7, 40.4),
    (2.35, 48.85),
    (8.7, 50.1),
    (13.4, 52.5),
    (21, 52.2),
    (30.5, 50.4),
    (37.6, 55.8),
  ],
  // European North-South Spine
  <d3g.GeoPosition>[(-0.1, 51.5), (2.35, 48.85), (8.5, 47.4), (12.5, 41.9)],
  // Trans-Siberian & Silk Road
  <d3g.GeoPosition>[
    (37.6, 55.8),
    (60.6, 56.8),
    (82.9, 55),
    (104.3, 52.3),
    (131.9, 43.1),
  ],
  // East Asia Coastal Shinkansen / Express
  <d3g.GeoPosition>[(116.4, 39.9), (121.5, 31.2), (114.2, 22.3)],
  <d3g.GeoPosition>[(130.4, 33.6), (135.5, 34.7), (139.7, 35.7), (141.3, 43.1)],
  // Cairo to Cape Corridor
  <d3g.GeoPosition>[
    (31.2, 30),
    (32.5, 15.6),
    (36.8, -1.3),
    (28, -26.2),
    (18.4, -33.9),
  ],
  // Australian Pacific & Stuart Highways
  <d3g.GeoPosition>[
    (130.8, -12.4),
    (138.6, -34.9),
    (144.9, -37.8),
    (151.2, -33.9),
    (153, -27.5),
  ],
]);

final class const _VectorCity({
  required final String name,
  required final double lon,
  required final double lat,
  required final int minZoom,
});

const List<_VectorCity> _cities = <_VectorCity>[
  _VectorCity(name: 'New York', lon: -74, lat: 40.7, minZoom: 1),
  _VectorCity(name: 'London', lon: -0.1, lat: 51.5, minZoom: 1),
  _VectorCity(name: 'Tokyo', lon: 139.7, lat: 35.7, minZoom: 1),
  _VectorCity(name: 'São Paulo', lon: -46.6, lat: -23.6, minZoom: 1),
  _VectorCity(name: 'Sydney', lon: 151.2, lat: -33.9, minZoom: 1),
  _VectorCity(name: 'Paris', lon: 2.35, lat: 48.85, minZoom: 2),
  _VectorCity(name: 'Berlin', lon: 13.4, lat: 52.5, minZoom: 2),
  _VectorCity(name: 'San Francisco', lon: -122.4, lat: 37.8, minZoom: 2),
  _VectorCity(name: 'Chicago', lon: -87.6, lat: 41.9, minZoom: 2),
  _VectorCity(name: 'Cairo', lon: 31.2, lat: 30, minZoom: 2),
  _VectorCity(name: 'Shanghai', lon: 121.5, lat: 31.2, minZoom: 2),
  _VectorCity(name: 'Mumbai', lon: 72.9, lat: 19.1, minZoom: 2),
  _VectorCity(name: 'Rome', lon: 12.5, lat: 41.9, minZoom: 3),
  _VectorCity(name: 'Madrid', lon: -3.7, lat: 40.4, minZoom: 3),
  _VectorCity(name: 'Moscow', lon: 37.6, lat: 55.8, minZoom: 3),
  _VectorCity(name: 'Seoul', lon: 127, lat: 37.6, minZoom: 3),
  _VectorCity(name: 'Nairobi', lon: 36.8, lat: -1.3, minZoom: 3),
  _VectorCity(name: 'Buenos Aires', lon: -58.4, lat: -34.6, minZoom: 3),
];

enum _VectorLayer(final String label) {
  water('Water'),
  land('Land'),
  roads('Roads'),
  cities('Cities'),
  tileGrid('Tile Grid'),
}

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

/// Live miniature thumbnail for the Vector tiles gallery card.
class const VectorTilesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VectorTilesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VectorThumbPainter(
        colorScheme: scheme,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _VectorThumbPainter({
  required final ColorScheme colorScheme,

  /// The device pixel ratio of the view: the thin strokes are hairlines
  /// whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = math.max<double>(2.4, size.width / _tileBase * 1.9);
    final (ux, uy) = _lonLatToUnit(10, 44);
    final worldPx = _tileBase * k;
    final t = ZoomTransform(
      k,
      size.width * 0.5 - ux * worldPx,
      size.height * 0.5 - uy * worldPx,
    );
    _paintVectorTiles(
      canvas,
      size,
      transform: t,
      layers: _VectorLayer.values.toSet(),
      colorScheme: colorScheme,
      compact: true,
      devicePixelRatio: devicePixelRatio,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorThumbPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive layered vector map tiles (`@d3/vector-tiles`).
class const VectorTilesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VectorTilesPage].
  this;

  @override
  State<VectorTilesPage> createState() => _VectorTilesPageState();
}

class _VectorTilesPageState()
    extends State<VectorTilesPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1.0, 48.0)
    ..duration = 480;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  final Set<_VectorLayer> _layers = _VectorLayer.values.toSet();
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
          for (final layer in _VectorLayer.values)
            FilterChip(
              label: Text(layer.label),
              selected: _layers.contains(layer),
              onSelected: (on) => setState(() {
                if (on) {
                  _layers.add(layer);
                } else {
                  _layers.remove(layer);
                }
              }),
            ),
          FilledButton.tonal(
            onPressed: () => _flyTo(8, 46, 8.5),
            child: const Text('Europe'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(-95, 39, 6.5),
            child: const Text('N. America'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(126, 35, 8.5),
            child: const Text('East Asia'),
          ),
          OutlinedButton(
            onPressed: () => _flyTo(0, 22, 2.2),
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
          final z = (math.log(t.k) / math.ln2).floor().clamp(0, 6);
          final worldPx = _tileBase * t.k;
          final (lon, lat) = _unitToLonLat(
            (_lastSize.width * 0.5 - t.x) / worldPx,
            (_lastSize.height * 0.5 - t.y) / worldPx,
          );
          final ns = lat >= 0 ? 'N' : 'S';
          final ew = lon >= 0 ? 'E' : 'W';
          return Text(
            'z=$z (k=${t.k.toStringAsFixed(1)}×) · '
            '${_layers.length}/${_VectorLayer.values.length} layers active · '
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
            final initial = _transformFor(8, 46, 6.5, size);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _zoom.transform(initial);
            });
          }

          return D3ZoomView(
            controller: _zoom,
            child: CustomPaint(
              size: size,
              painter: _VectorTilesPainter(
                controller: _zoom,
                layers: Set<_VectorLayer>.of(_layers),
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoMercator, geoPath) and '
          'flutter_d3_zoom_port (D3ZoomController, D3ZoomView). Renders '
          'tile-clipped vector cartographic layers — ocean, rivers, '
          'landmasses, greenbelts, dual-cased highway arteries, and '
          'zoom-tiered city labels — dynamically on Canvas.',
    );
  }
}

class _VectorTilesPainter({
  required final D3ZoomController controller,
  required final Set<_VectorLayer> layers,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    _paintVectorTiles(
      canvas,
      size,
      transform: controller.value,
      layers: layers,
      colorScheme: colorScheme,
      compact: false,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorTilesPainter oldDelegate) =>
      layers.length != oldDelegate.layers.length ||
      !layers.containsAll(oldDelegate.layers) ||
      colorScheme != oldDelegate.colorScheme;
}

final class const _VectorWrapBundle({
  required final Path land,
  required final Path parks,
  required final Path rivers,
  required final Path roads,
  required final d3g.GeoProjection proj,
});

void _paintVectorTiles(
  Canvas canvas,
  Size size, {
  required ZoomTransform transform,
  required Set<_VectorLayer> layers,
  required ColorScheme colorScheme,
  required bool compact,
  double devicePixelRatio = 1,
}) {
  final dark = colorScheme.brightness == Brightness.dark;
  final bgColor = layers.contains(_VectorLayer.water)
      ? (dark ? const Color(0xFF0E223A) : const Color(0xFFCAE4FA))
      : colorScheme.surfaceContainerLowest;
  canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

  final z = (math.log(transform.k) / math.ln2).floor().clamp(0, 6);
  final n = 1 << z;
  final worldPx = _tileBase * transform.k;
  final tilePx = worldPx / n;

  final ixMin = ((-transform.x) / tilePx).floor();
  final ixMax = ((size.width - transform.x) / tilePx).floor();
  final iyMin = ((-transform.y) / tilePx).floor().clamp(0, n - 1);
  final iyMax = ((size.height - transform.y) / tilePx).floor().clamp(0, n - 1);

  final landFill = dark ? const Color(0xFF1F2B38) : const Color(0xFFF3F1EA);
  final landStroke = dark ? const Color(0xFF3E556B) : const Color(0xFF94A3B8);
  final parkFill = dark ? const Color(0xFF1E3F33) : const Color(0xFFD2E8C8);
  final riverColor = dark ? const Color(0xFF38BDF8) : const Color(0xFF3B82F6);
  final roadCasing = dark ? const Color(0xFF78350F) : const Color(0xFFB45309);
  final roadCore = dark ? const Color(0xFFFBBF24) : const Color(0xFFFDE68A);
  final gridColor = dark
      ? const Color(0xFF38BDF8).withValues(alpha: 0.32)
      : const Color(0xFF0284C7).withValues(alpha: 0.34);

  // The tiles of one world copy draw the same layer paths: draw them once
  // for each copy, clipped to the union of its tiles.
  final wrapRects = <int, Rect>{};
  for (var iy = iyMin; iy <= iyMax; iy++) {
    for (var ix = ixMin; ix <= ixMax; ix++) {
      final tx = ((ix % n) + n) % n;
      final tileRect = Rect.fromLTWH(
        transform.x + ix * tilePx,
        transform.y + iy * tilePx,
        tilePx,
        tilePx,
      );
      wrapRects.update(
        (ix - tx) ~/ n,
        (rect) => rect.expandToInclude(tileRect),
        ifAbsent: () => tileRect,
      );
    }
  }

  // The projection cuts the geometry to the view (with a margin wider than
  // any stroke), so the paths hold only what shows.
  final view = (Offset.zero & size).inflate(8);
  final wrapBundles = <int, _VectorWrapBundle>{};
  for (final MapEntry(key: wrapIndex, value: wrapRect) in wrapRects.entries) {
    final worldOriginX = transform.x + wrapIndex * worldPx;
    final proj = d3g.geoMercator()
      ..scale = worldPx / (2 * math.pi)
      ..translate = (worldOriginX + worldPx * 0.5, transform.y + worldPx * 0.5)
      ..clipExtent = ((view.left, view.top), (view.right, view.bottom));
    final pathGen = d3g.geoPath(proj);
    final bundle = wrapBundles[wrapIndex] = _VectorWrapBundle(
      land: pathGen.toUiPath(_landLayer),
      parks: pathGen.toUiPath(_parksLayer),
      rivers: pathGen.toUiPath(_riversLayer),
      roads: pathGen.toUiPath(_roadsLayer),
      proj: proj,
    );

    canvas
      ..save()
      ..clipRect(wrapRect);

    // The thumbnail land, river and grid strokes are hairlines (width 0, one
    // device pixel), the cheapest stroke on the web renderer; the alpha scaled
    // by width * devicePixelRatio keeps the ink of the old logical width.
    if (layers.contains(_VectorLayer.land)) {
      canvas
        ..drawPath(bundle.land, Paint()..color = landFill)
        ..drawPath(bundle.parks, Paint()..color = parkFill)
        ..drawPath(
          bundle.land,
          Paint()
            ..color = compact
                ? landStroke.withValues(
                    alpha: (0.7 * devicePixelRatio).clamp(0.0, 1.0),
                  )
                : landStroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 0 : 1.1,
        );
    }

    if (layers.contains(_VectorLayer.water)) {
      canvas.drawPath(
        bundle.rivers,
        Paint()
          ..color = riverColor.withValues(
            alpha: compact ? (0.85 * devicePixelRatio).clamp(0.0, 1.0) : 0.85,
          )
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = compact ? 0 : 1.7,
      );
    }

    if (layers.contains(_VectorLayer.roads)) {
      canvas
        ..drawPath(
          bundle.roads,
          Paint()
            ..color = roadCasing
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = compact ? 2.1 : 3.4,
        )
        ..drawPath(
          bundle.roads,
          Paint()
            ..color = roadCore
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = compact ? 1.1 : 1.9,
        );
    }

    // The thumbnail has no labels: its city dots are two paths for each
    // world copy.
    if (compact && layers.contains(_VectorLayer.cities)) {
      final halos = Path();
      final dots = Path();
      for (final city in _cities) {
        if (city.minZoom > 2) continue;
        final pt = bundle.proj((city.lon, city.lat));
        if (pt == null) continue;
        final pos = Offset(pt.$1, pt.$2);
        if (!view.contains(pos)) continue;
        halos.addOval(Rect.fromCircle(center: pos, radius: 2.5));
        dots.addOval(Rect.fromCircle(center: pos, radius: 1.6));
      }
      canvas
        ..drawPath(halos, Paint()..color = colorScheme.surfaceContainerLowest)
        ..drawPath(dots, Paint()..color = colorScheme.error);
    }

    canvas.restore();
  }

  // The grid lines of all tiles, one path: each line stays inside its tile.
  final grid = Path();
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

      if (!compact && layers.contains(_VectorLayer.cities)) {
        final bundle = wrapBundles[wrapIndex]!;
        canvas
          ..save()
          ..clipRect(tileRect);
        final dotFill = Paint()..color = colorScheme.error;
        final dotHalo = Paint()..color = colorScheme.surfaceContainerLowest;
        for (final city in _cities) {
          if (z < city.minZoom) continue;
          final pt = bundle.proj((city.lon, city.lat));
          if (pt == null) continue;
          final pos = Offset(pt.$1, pt.$2);
          if (!tileRect.inflate(64).contains(pos)) continue;
          canvas
            ..drawCircle(pos, 4.2, dotHalo)
            ..drawCircle(pos, 2.7, dotFill);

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
          final bgRect = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              pos.dx + 5,
              pos.dy - tp.height * 0.5 - 1.5,
              tp.width + 6,
              tp.height + 3,
            ),
            const Radius.circular(3),
          );
          canvas.drawRRect(
            bgRect,
            Paint()
              ..color = colorScheme.surfaceContainerLowest.withValues(
                alpha: 0.82,
              ),
          );
          tp.paint(canvas, Offset(pos.dx + 8, pos.dy - tp.height * 0.5));
        }
        canvas.restore();
      }

      if (layers.contains(_VectorLayer.tileGrid)) {
        grid.addRect(tileRect.deflate(0.5));
      }
    }
  }

  if (layers.contains(_VectorLayer.tileGrid)) {
    canvas.drawPath(
      grid,
      Paint()
        ..color = compact
            ? gridColor.withValues(
                alpha: (gridColor.a * 0.65 * devicePixelRatio).clamp(0.0, 1.0),
              )
            : gridColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.0,
    );
    if (!compact && tilePx >= 76) {
      for (var iy = iyMin; iy <= iyMax; iy++) {
        for (var ix = ixMin; ix <= ixMax; ix++) {
          final tx = ((ix % n) + n) % n;
          final tileRect = Rect.fromLTWH(
            transform.x + ix * tilePx,
            transform.y + iy * tilePx,
            tilePx,
            tilePx,
          );
          final tp = TextPainter(
            text: TextSpan(
              text: '$z/$tx/$iy',
              style: TextStyle(
                color: dark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
                fontSize: 9.5,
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
                tp.width + 7,
                tp.height + 3,
              ),
              const Radius.circular(3),
            ),
            Paint()
              ..color = colorScheme.surfaceContainerLowest.withValues(
                alpha: 0.78,
              ),
          );
          tp.paint(canvas, Offset(tileRect.left + 9.5, tileRect.top + 7.5));
        }
      }
    }
  }
}
