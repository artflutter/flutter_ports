// Original code, not ported from D3: Hexbin map (@d3/hexbin-map).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3a;
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

/// Simplified contiguous United States landmass outline (clockwise spherical
/// winding for d3-geo) projected with `geoAlbersUsa()`.
const d3g.GeoPolygon _usContiguousOutline = d3g.GeoPolygon(
  <List<d3g.GeoPosition>>[
    <d3g.GeoPosition>[
      (-124.7, 48.4),
      (-122.8, 49.0),
      (-117.0, 49.0),
      (-110.0, 49.0),
      (-104.0, 49.0),
      (-97.2, 49.0),
      (-95.1, 49.3),
      (-92.0, 48.3),
      (-89.5, 48.0),
      (-88.0, 47.4),
      (-84.7, 46.5),
      (-83.5, 45.8),
      (-82.4, 43.0),
      (-83.1, 42.3),
      (-81.0, 42.3),
      (-79.0, 43.2),
      (-76.3, 44.1),
      (-74.8, 45.0),
      (-71.5, 45.0),
      (-69.2, 47.4),
      (-67.8, 47.0),
      (-67.0, 44.9),
      (-68.8, 44.1),
      (-70.2, 43.6),
      (-70.8, 42.6),
      (-70.0, 41.8),
      (-71.5, 41.3),
      (-73.9, 40.6),
      (-74.0, 40.2),
      (-74.9, 38.9),
      (-75.6, 37.9),
      (-76.0, 36.8),
      (-75.5, 35.2),
      (-77.8, 34.0),
      (-79.9, 32.8),
      (-81.1, 31.9),
      (-81.4, 30.7),
      (-80.2, 27.0),
      (-80.2, 25.4),
      (-81.1, 25.1),
      (-82.5, 27.4),
      (-82.8, 28.8),
      (-84.0, 30.0),
      (-86.5, 30.4),
      (-88.5, 30.2),
      (-89.3, 29.1),
      (-91.5, 29.5),
      (-93.8, 29.7),
      (-95.3, 28.9),
      (-97.2, 27.6),
      (-97.2, 25.9),
      (-99.1, 26.4),
      (-100.3, 28.6),
      (-102.4, 29.8),
      (-104.5, 29.6),
      (-106.5, 31.8),
      (-109.0, 31.3),
      (-111.1, 31.3),
      (-114.8, 32.7),
      (-117.1, 32.5),
      (-118.4, 33.9),
      (-120.6, 34.5),
      (-121.9, 36.6),
      (-122.5, 37.8),
      (-124.2, 40.5),
      (-124.5, 42.8),
      (-124.0, 45.2),
      (-124.3, 47.0),
      (-124.7, 48.4),
    ],
  ],
);

/// Subtle regional border lines across the contiguous US for map orientation.
const d3g.GeoMultiLineString _usRegionLines = d3g.GeoMultiLineString(
  <List<d3g.GeoPosition>>[
    // Pacific / Mountain divide (~117°W–114°W)
    <d3g.GeoPosition>[(-117.0, 49.0), (-117.0, 42.0), (-114.8, 32.7)],
    // Mountain / Plains divide (~104°W)
    <d3g.GeoPosition>[(-104.0, 49.0), (-104.0, 32.0)],
    // Mississippi River corridor (~92°W–89.5°W)
    <d3g.GeoPosition>[
      (-95.0, 49.0),
      (-92.0, 44.5),
      (-90.2, 38.6),
      (-90.1, 35.1),
      (-91.2, 30.4),
    ],
    // Mason-Dixon / Ohio corridor (~40°N–37°N)
    <d3g.GeoPosition>[
      (-104.0, 41.0),
      (-95.3, 40.0),
      (-82.5, 38.5),
      (-75.5, 39.7),
    ],
    // Southern tier (~35°N–33°N)
    <d3g.GeoPosition>[
      (-114.5, 35.0),
      (-103.0, 36.5),
      (-94.5, 36.5),
      (-76.5, 36.5),
    ],
  ],
);

final class const _WalmartStore(
  final double lon,
  final double lat,
  final int year,
);

final class const _MetroCluster(
  final double lon,
  final double lat,
  final double spread,
  final int count,
);

/// Realistic Walmart US store opening dataset (~720 stores, 1962–2006) modeled
/// after `@d3/hexbin-map`: radiating historically outward from Bentonville, AR.
final List<_WalmartStore> _stores = _generateWalmartStores();

List<_WalmartStore> _generateWalmartStores() {
  const clusters = <_MetroCluster>[
    // Heartland / Arkansas origin (1962–1976)
    _MetroCluster(-94.2, 36.3, 1.4, 34), // NW Arkansas / SW Missouri
    _MetroCluster(-92.3, 34.7, 1.6, 26), // Little Rock / Central AR
    _MetroCluster(-95.9, 36.1, 1.6, 24), // Tulsa / OK
    _MetroCluster(-97.5, 35.4, 1.5, 22), // Oklahoma City
    _MetroCluster(-94.6, 39.1, 1.6, 26), // Kansas City
    _MetroCluster(-90.2, 38.6, 1.6, 24), // St. Louis
    _MetroCluster(-90, 35.1, 1.6, 24), // Memphis / Mid-South
    // Texas & Gulf South (1974–1988)
    _MetroCluster(-96.8, 32.8, 1.8, 36), // Dallas-Fort Worth
    _MetroCluster(-95.4, 29.8, 1.6, 32), // Houston
    _MetroCluster(-98.5, 29.5, 1.5, 24), // San Antonio / Austin
    _MetroCluster(-90.1, 30, 1.5, 22), // New Orleans / LA
    _MetroCluster(-86.8, 33.5, 1.7, 26), // Birmingham / AL
    _MetroCluster(-84.4, 33.8, 1.7, 30), // Atlanta / GA
    _MetroCluster(-86.8, 36.2, 1.6, 24), // Nashville / TN
    // Southeast & Florida (1980–1995)
    _MetroCluster(-80.8, 35.2, 1.8, 30), // Charlotte / Carolinas
    _MetroCluster(-77.5, 37.5, 1.6, 24), // Richmond / VA
    _MetroCluster(-81.6, 28.5, 1.3, 28), // Central Florida
    _MetroCluster(-80.3, 26.2, 0.8, 18), // South Florida
    // Midwest & Great Lakes (1982–1996)
    _MetroCluster(-87.7, 41.8, 1.6, 28), // Chicago / IL
    _MetroCluster(-86.1, 39.8, 1.6, 24), // Indianapolis / IN
    _MetroCluster(-83, 40, 1.7, 28), // Columbus / OH
    _MetroCluster(-83.2, 42.4, 1.4, 20), // Detroit / MI
    _MetroCluster(-93.3, 44.9, 1.8, 22), // Minneapolis / MN
    _MetroCluster(-96, 41.3, 2, 18), // Omaha / Plains
    // Northeast & Mid-Atlantic (1990–2005)
    _MetroCluster(-75.2, 40, 1.4, 26), // Philadelphia / PA
    _MetroCluster(-74, 41.2, 1.3, 22), // NY / NJ
    _MetroCluster(-71.2, 42.3, 1.4, 18), // New England
    // Mountain West & West Coast (1988–2006)
    _MetroCluster(-105, 39.7, 1.8, 20), // Denver / CO
    _MetroCluster(-111.9, 40.7, 1.6, 14), // Salt Lake City / UT
    _MetroCluster(-112.1, 33.5, 1.4, 20), // Phoenix / AZ
    _MetroCluster(-118.2, 34, 1.3, 24), // Southern California
    _MetroCluster(-121.6, 37.9, 1.3, 20), // Northern California
    _MetroCluster(-122.4, 46.8, 1.4, 18), // Pacific Northwest
  ];

  final rng = randomLcg(19620702);
  final normal = randomNormal.source(rng)();
  final list = <_WalmartStore>[];

  // Origin: Bentonville, Arkansas (-94.2088, 36.3729) in 1962.
  const originLon = -94.2;
  const originLat = 36.37;

  for (final c in clusters) {
    for (var i = 0; i < c.count; i++) {
      final lon = (c.lon + normal() * c.spread * 0.65).clamp(-124.2, -68.0);
      final lat = (c.lat + normal() * c.spread * 0.48).clamp(25.5, 48.6);
      final dist = math.sqrt(
        (lon - originLon) * (lon - originLon) * 0.72 +
            (lat - originLat) * (lat - originLat),
      );
      // Historical wave: ~0.95 years per degree from Bentonville + jitter.
      final rawYear = 1963.5 + dist * 0.92 + normal() * 4.8;
      final year = rawYear.round().clamp(1962, 2006);
      list.add(_WalmartStore(lon, lat, year));
    }
  }
  return List<_WalmartStore>.unmodifiable(list);
}

final class _MapHexBin({required final double cx, required final double cy}) {
  final List<_WalmartStore> stores = <_WalmartStore>[];

  int get count => stores.length;
}

List<_MapHexBin> _binStores({
  required d3g.GeoAlbersUsaProjection projection,
  required int maxYear,
  required double radius,
}) {
  final dx = radius * math.sqrt(3);
  final dy = radius * 1.5;
  final bins = <int, _MapHexBin>{};

  for (final s in _stores) {
    if (s.year > maxYear) continue;
    final projected = projection((s.lon, s.lat));
    if (projected == null) continue;
    final px = projected.$1;
    final py = projected.$2;

    final pj = (py / dy).round();
    final odd = (pj & 1) != 0;
    final pi = (px / dx - (odd ? 0.5 : 0.0)).round();

    var bestI = pi;
    var bestJ = pj;
    var cx1 = (pi + (odd ? 0.5 : 0.0)) * dx;
    var cy1 = pj * dy;

    final pj2 = pj + (py < cy1 ? -1 : 1);
    final odd2 = (pj2 & 1) != 0;
    final pi2 = odd ? (px < cx1 ? pi : pi + 1) : (px < cx1 ? pi - 1 : pi);
    final cx2 = (pi2 + (odd2 ? 0.5 : 0.0)) * dx;
    final cy2 = pj2 * dy;

    final d1 = (px - cx1) * (px - cx1) + (py - cy1) * (py - cy1);
    final d2 = (px - cx2) * (px - cx2) + (py - cy2) * (py - cy2);
    if (d2 < d1) {
      bestI = pi2;
      bestJ = pj2;
      cx1 = cx2;
      cy1 = cy2;
    }

    final key = (bestI + 2048) * 8192 + (bestJ + 2048);
    (bins[key] ??= _MapHexBin(cx: cx1, cy: cy1)).stores.add(s);
  }
  return bins.values.toList(growable: false);
}

Path _hexagonPath(double cx, double cy, double r) {
  final path = Path();
  for (var k = 0; k < 6; k++) {
    final angle = k * math.pi / 3 - math.pi / 2;
    final x = cx + r * math.cos(angle);
    final y = cy + r * math.sin(angle);
    if (k == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path..close();
}

d3g.GeoAlbersUsaProjection _buildUsProjection(Size size, double pad) {
  final w = math.max<double>(40, size.width - pad * 2);
  final h = math.max<double>(40, size.height - pad * 2);
  return d3g.geoAlbersUsa()
    ..fitExtent(((pad, pad), (pad + w, pad + h)), _usContiguousOutline);
}

/// Static miniature thumbnail for the Hexbin map gallery card.
class const HexbinMapThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [HexbinMapThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HexbinMapThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _HexbinMapThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final projection = _buildUsProjection(size, 6);
    final geoPath = d3g.geoPath(projection);
    final outlinePath = geoPath.toUiPath(_usContiguousOutline);

    final dark = colorScheme.brightness == Brightness.dark;
    canvas
      ..drawPath(
        outlinePath,
        Paint()
          ..color = dark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      )
      ..drawPath(
        outlinePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = colorScheme.outlineVariant,
      );

    final cellR = math.max<double>(3.6, size.width / 38);
    final bins = _binStores(
      projection: projection,
      maxYear: 2006,
      radius: cellR,
    );
    final maxCount = d3a.maxBy(bins, (b) => b.count) ?? 1;
    final rScale = scaleSqrt(domain: [0, maxCount], range: [1.4, cellR]);
    final colorScale = scaleSequential(
      interpolateSpectral.toUiColorInterpolator(),
      domain: [1962, 2006],
    )..clamp = true;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final bin in bins) {
      final medYear = d3a.medianBy(bin.stores, (s) => s.year) ?? 1985;
      fillPaint.color = colorScale(medYear);
      canvas.drawPath(
        _hexagonPath(bin.cx, bin.cy, rScale(bin.count)),
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HexbinMapThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive US Hexbin map of Walmart openings (`@d3/hexbin-map`).
class const HexbinMapPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [HexbinMapPage].
  this;

  @override
  State<HexbinMapPage> createState() => _HexbinMapPageState();
}

class _HexbinMapPageState() extends State<HexbinMapPage> {
  double _hexRadius = 11;
  int _maxYear = 2006;
  final ValueNotifier<_MapHexBin?> _hoveredBin = ValueNotifier<_MapHexBin?>(
    null,
  );

  @override
  void dispose() {
    _hoveredBin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visibleCount = _stores.where((s) => s.year <= _maxYear).length;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hex radius: ${_hexRadius.round()} px',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              SizedBox(
                width: 130,
                child: Slider(
                  value: _hexRadius,
                  min: 6,
                  max: 18,
                  divisions: 12,
                  onChanged: (v) {
                    _hoveredBin.value = null;
                    setState(() => _hexRadius = v);
                  },
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Opened ≤ $_maxYear ($visibleCount stores)',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              SizedBox(
                width: 170,
                child: Slider(
                  value: _maxYear.toDouble(),
                  min: 1970,
                  max: 2006,
                  divisions: 36,
                  onChanged: (v) {
                    _hoveredBin.value = null;
                    setState(() => _maxYear = v.round());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<_MapHexBin?>(
        valueListenable: _hoveredBin,
        builder: (context, bin, _) {
          if (bin == null) {
            return Text(
              'Hex area = store count (scaleSqrt) · Color = median opening '
              'year (1962–2006, Spectral). Hover any hexagon to inspect.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final medYear = (d3a.medianBy(bin.stores, (s) => s.year) ?? 1985)
              .round();
          final minYear = d3a.minBy(bin.stores, (s) => s.year) ?? medYear;
          final maxYr = d3a.maxBy(bin.stores, (s) => s.year) ?? medYear;
          final meanLat = d3a.meanBy(bin.stores, (s) => s.lat) ?? 0;
          final meanLon = d3a.meanBy(bin.stores, (s) => s.lon) ?? 0;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${bin.count} ${bin.count == 1 ? 'store' : 'stores'}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Median year: $medYear (range $minYear–$maxYr) · '
                '${meanLat.toStringAsFixed(1)}°N, '
                '${meanLon.abs().toStringAsFixed(1)}°W',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final projection = _buildUsProjection(size, 24);
          final bins = _binStores(
            projection: projection,
            maxYear: _maxYear,
            radius: _hexRadius,
          );

          void hitTest(Offset local) {
            _MapHexBin? hit;
            var bestD2 = (_hexRadius * 1.25) * (_hexRadius * 1.25);
            for (final bin in bins) {
              final dx = bin.cx - local.dx;
              final dy = bin.cy - local.dy;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestD2) {
                bestD2 = d2;
                hit = bin;
              }
            }
            _hoveredBin.value = hit;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredBin.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _HexbinMapPainter(
                  projection: projection,
                  bins: bins,
                  hexRadius: _hexRadius,
                  hoveredBin: _hoveredBin,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, '
          'GeoPathUi.toUiPath), flutter_d3_scale_port (scaleSqrt, '
          'scaleSequential), flutter_d3_scale_chromatic_port '
          '(interpolateSpectral), and flutter_d3_array_port.',
    );
  }
}

class _HexbinMapPainter({
  required final d3g.GeoAlbersUsaProjection projection,
  required final List<_MapHexBin> bins,
  required final double hexRadius,
  required final ValueNotifier<_MapHexBin?> hoveredBin,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredBin);

  @override
  void paint(Canvas canvas, Size size) {
    final geoPath = d3g.geoPath(projection);
    final outlinePath = geoPath.toUiPath(_usContiguousOutline);
    final regionPath = geoPath.toUiPath(_usRegionLines);

    final dark = colorScheme.brightness == Brightness.dark;
    final landFill = dark ? const Color(0xFF182234) : const Color(0xFFF1F5F9);
    final borderStroke = dark
        ? Colors.white.withValues(alpha: 0.24)
        : const Color(0xFF64748B).withValues(alpha: 0.45);
    final regionStroke = dark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFF94A3B8).withValues(alpha: 0.35);

    canvas
      ..drawPath(outlinePath, Paint()..color = landFill)
      ..drawPath(
        regionPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = regionStroke,
      )
      ..drawPath(
        outlinePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = borderStroke,
      );

    final maxCount = d3a.maxBy(bins, (b) => b.count) ?? 1;
    final rScale = scaleSqrt(
      domain: [0, maxCount],
      range: [2.4, hexRadius * 0.98],
    );
    final spectral = interpolateSpectral.toUiColorInterpolator();
    final colorScale = scaleSequential(spectral, domain: [1962, 2006])
      ..clamp = true;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final hexStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = dark
          ? Colors.black.withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.8);

    for (final bin in bins) {
      final medYear = d3a.medianBy(bin.stores, (s) => s.year) ?? 1985;
      final r = rScale(bin.count);
      final path = _hexagonPath(bin.cx, bin.cy, r);
      fillPaint.color = colorScale(medYear);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, hexStroke);
    }

    // Highlight Bentonville, AR origin marker subtly.
    final origin = projection(const (-94.2, 36.37));
    if (origin != null) {
      canvas.drawCircle(
        Offset(origin.$1, origin.$2),
        3.2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colorScheme.onSurface.withValues(alpha: 0.85),
      );
    }

    final hovered = hoveredBin.value;
    if (hovered != null) {
      final r = rScale(hovered.count);
      canvas
        ..drawPath(
          _hexagonPath(hovered.cx, hovered.cy, hexRadius),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = colorScheme.onSurface.withValues(alpha: 0.45),
        )
        ..drawPath(
          _hexagonPath(hovered.cx, hovered.cy, r),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = colorScheme.onSurface,
        );
    }

    _paintLegend(canvas, size, maxCount, rScale, spectral);
  }

  void _paintLegend(
    Canvas canvas,
    Size size,
    int maxCount,
    ScalePow<double> rScale,
    Color Function(double) spectral,
  ) {
    const boxW = 216.0;
    const boxH = 70.0;
    final lx = math.max<double>(14, size.width - boxW - 18);
    final ly = math.max<double>(14, size.height - boxH - 14);

    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(lx, ly, boxW, boxH),
      const Radius.circular(8),
    );
    canvas
      ..drawRRect(
        bg,
        Paint()
          ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.92),
      )
      ..drawRRect(
        bg,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colorScheme.outlineVariant,
      );

    TextPainter(
        text: TextSpan(
          text: 'Median opening year (1962 → 2006)',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 9.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(lx + 10, ly + 6));

    const rampW = boxW - 20;
    const rampH = 9.0;
    const steps = 32;
    const stepW = rampW / steps;
    for (var i = 0; i < steps; i++) {
      final t = i / (steps - 1);
      canvas.drawRect(
        Rect.fromLTWH(lx + 10 + i * stepW, ly + 22, stepW + 0.5, rampH),
        Paint()..color = spectral(t),
      );
    }

    final tickStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 9,
      fontFamily: 'monospace',
    );
    for (final entry in const [(0.0, '1962'), (0.5, '1984'), (1.0, '2006')]) {
      final tp = TextPainter(
        text: TextSpan(text: entry.$2, style: tickStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final tx = lx + 10 + entry.$1 * (rampW - tp.width);
      tp.paint(canvas, Offset(tx, ly + 33));
    }

    // Compact size cue on bottom row of legend.
    TextPainter(
        text: TextSpan(text: 'Size: 1 … $maxCount stores', style: tickStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(lx + 10, ly + 50));

    final smR = math.min<double>(4.5, rScale(1));
    final lgR = math.min<double>(7.5, rScale(maxCount));
    final samplePaint = Paint()..color = colorScheme.onSurfaceVariant;
    canvas
      ..drawPath(_hexagonPath(lx + boxW - 36, ly + 56, smR), samplePaint)
      ..drawPath(_hexagonPath(lx + boxW - 18, ly + 56, lgR), samplePaint);
  }

  @override
  bool shouldRepaint(covariant _HexbinMapPainter oldDelegate) =>
      bins != oldDelegate.bins ||
      hexRadius != oldDelegate.hexRadius ||
      colorScheme != oldDelegate.colorScheme;
}
