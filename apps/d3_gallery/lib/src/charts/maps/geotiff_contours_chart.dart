// Original code, not ported from D3: GeoTIFF global temperature contours (@d3/geotiff-contours-ii).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_contour_port/flutter_d3_contour_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const int _gridW = 72;
const int _gridH = 37;

/// Synthetic global mean annual surface temperature field (°C) modeled on
/// latitude insolation, continental anomalies, and ocean currents.
final Float64List _temperatureGrid = () {
  final values = Float64List(_gridW * _gridH);
  for (var j = 0; j < _gridH; j++) {
    final lat = 90.0 - (j / (_gridH - 1)) * 180.0;
    final latRad = lat * math.pi / 180.0;
    final cosLat = math.cos(latRad);
    for (var i = 0; i < _gridW; i++) {
      final lon = (i / (_gridW - 1)) * 360.0 - 180.0;
      values[j * _gridW + i] = _sampleModelTemp(lon, lat, cosLat);
    }
  }
  return values;
}();

double _sampleModelTemp(double lon, double lat, [double? cosLatCache]) {
  final cosLat = cosLatCache ?? math.cos(lat * math.pi / 180.0);
  // Base zonal insolation gradient with colder South Polar plateau.
  var t = -16.0 + 44.0 * math.pow(cosLat.clamp(0.0, 1.0), 1.35);
  if (lat < -60) {
    t -= ((-lat - 60) / 30) * 18.0;
  }

  double lobe(double cLon, double cLat, double sx, double sy, double amp) {
    var dLon = lon - cLon;
    if (dLon > 180) dLon -= 360;
    if (dLon < -180) dLon += 360;
    final dLat = lat - cLat;
    final r2 = (dLon * dLon) / (sx * sx) + (dLat * dLat) / (sy * sy);
    return amp * math.exp(-r2);
  }

  // Warm subtropical deserts and tropical basins.
  t += lobe(15, 22, 34, 15, 8.5); // Sahara
  t += lobe(48, 24, 18, 12, 7.5); // Arabia
  t += lobe(78, 20, 18, 13, 5.5); // India
  t += lobe(134, -24, 22, 12, 7); // Outback Australia
  t += lobe(-62, -6, 22, 16, 4); // Amazon
  t += lobe(-108, 28, 16, 12, 4.5); // Sonoran / Southwest

  // Warm ocean currents (Gulf Stream / Kuroshio).
  t += lobe(-20, 56, 32, 14, 7.2); // North Atlantic drift
  t += lobe(148, 38, 24, 12, 3.8); // Kuroshio

  // Cold continental interiors and polar ice sheets.
  t += lobe(105, 64, 38, 14, -10.5); // Siberia
  t += lobe(-98, 60, 30, 14, -8.5); // Northern Canada
  t += lobe(-42, 72, 20, 10, -11); // Greenland
  t += lobe(86, 33, 18, 8, -9); // Tibetan Plateau
  t += lobe(-76, -18, 10, 18, -5.5); // Humboldt current / Andes

  // Subtle synoptic harmonic structure.
  t +=
      1.6 *
      math.sin(lon * math.pi / 45.0) *
      math.cos(lat * math.pi / 30.0) *
      cosLat;
  return t.clamp(-42.0, 36.0);
}

double _bilinearTemperature(double lon, double lat) {
  final u = ((lon + 180.0) / 360.0).clamp(0.0, 1.0) * (_gridW - 1);
  final v = ((90.0 - lat) / 180.0).clamp(0.0, 1.0) * (_gridH - 1);
  final x0 = u.floor().clamp(0, _gridW - 2);
  final y0 = v.floor().clamp(0, _gridH - 2);
  final fx = u - x0;
  final fy = v - y0;
  final v00 = _temperatureGrid[y0 * _gridW + x0];
  final v10 = _temperatureGrid[y0 * _gridW + x0 + 1];
  final v01 = _temperatureGrid[(y0 + 1) * _gridW + x0];
  final v11 = _temperatureGrid[(y0 + 1) * _gridW + x0 + 1];
  final top = v00 + (v10 - v00) * fx;
  final bot = v01 + (v11 - v01) * fx;
  return top + (bot - top) * fy;
}

/// Converts a marching-squares [ContourMultiPolygon] from grid space into a
/// spherical [d3g.GeoMultiPolygon] with clockwise exterior winding for d3-geo.
d3g.GeoMultiPolygon _contourToGeo(ContourMultiPolygon c) {
  final polys = <List<List<d3g.GeoPosition>>>[];
  for (final polygon in c.coordinates) {
    final rings = <List<d3g.GeoPosition>>[];
    for (final ring in polygon) {
      if (ring.length < 3) continue;
      // Reverse winding: mapping y-down to lat-down flips orientation, so
      // reversing produces clockwise exterior rings (and CCW holes) for d3-geo.
      final geoRing = <d3g.GeoPosition>[];
      for (var k = ring.length - 1; k >= 0; k--) {
        final (gx, gy) = ring[k];
        final lon = ((gx / _gridW) * 359.8 - 179.9).clamp(-179.9, 179.9);
        final lat = (89.5 - (gy / _gridH) * 179.0).clamp(-89.5, 89.5);
        geoRing.add((lon, lat));
      }
      rings.add(geoRing);
    }
    if (rings.isNotEmpty) polys.add(rings);
  }
  return d3g.GeoMultiPolygon(polys);
}

class const _GeoContourBand({
  required final double value,
  required final d3g.GeoMultiPolygon geometry,
});

List<_GeoContourBand> _buildGeoContours(int levels) {
  final computed = contours(size: (_gridW, _gridH), thresholdsCount: levels)(
    _temperatureGrid,
  );
  return [
    for (final c in computed)
      _GeoContourBand(value: c.value, geometry: _contourToGeo(c)),
  ];
}

final List<_GeoContourBand> _thumbContours = _buildGeoContours(10);

const d3g.GeoMultiPolygon _coastlines = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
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

const d3g.GeoSphere _sphere = d3g.GeoSphere();
final d3g.GeoMultiLineString _graticule = (d3g.geoGraticule()
  ..stepMinor = (30, 30))();

enum _GeoTiffProjection(final String label) {
  naturalEarth('Natural Earth'),
  equalEarth('Equal Earth'),
  orthographic('Orthographic'),
}

enum _GeoTiffPalette(final String label) {
  rdBu('RdBu'),
  turbo('Turbo'),
}

d3g.GeoProjection _makeGeoTiffProjection(
  _GeoTiffProjection mode,
  double lambda,
  double phi,
  Size size,
  bool compact,
) {
  final pad = compact ? 6.0 : 20.0;
  final bottomReserve = compact ? 6.0 : 42.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad - bottomReserve);
  final proj =
      switch (mode) {
          _GeoTiffProjection.naturalEarth => d3g.geoNaturalEarth1(),
          _GeoTiffProjection.equalEarth => d3g.geoEqualEarth(),
          _GeoTiffProjection.orthographic => d3g.geoOrthographic(),
        }
        ..rotate = (
          lambda,
          mode == _GeoTiffProjection.orthographic ? phi : 0,
          0,
        )
        ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
  // A coarser resampling is invisible at thumbnail size.
  if (compact) proj.precision = 2;
  return proj;
}

/// The projected paths of one view of the map.
final class _GeoTiffPaths({
  required final Path sphere,
  required final List<Path> bands,
  required final Path? graticule,
  required final Path coastlines,
});

_GeoTiffPaths _buildGeoTiffPaths(
  List<_GeoContourBand> bands,
  d3g.GeoProjection proj, {
  required bool compact,
}) {
  final path = d3g.geoPath(proj);
  return _GeoTiffPaths(
    sphere: path.toUiPath(_sphere),
    bands: <Path>[for (final band in bands) path.toUiPath(band.geometry)],
    // The graticule is a thin separator: a thumbnail leaves it out.
    graticule: compact ? null : path.toUiPath(_graticule),
    coastlines: path.toUiPath(_coastlines),
  );
}

/// The thumbnail paths by size: the thumbnail view is fixed, so its six
/// copies project the contours once.
final Map<Size, _GeoTiffPaths> _thumbnailPaths = <Size, _GeoTiffPaths>{};

_GeoTiffPaths _thumbnailGeoTiffPaths(Size size) {
  final cached = _thumbnailPaths[size];
  if (cached != null) return cached;
  if (_thumbnailPaths.length > 8) _thumbnailPaths.clear();
  return _thumbnailPaths[size] = _buildGeoTiffPaths(
    _thumbContours,
    _makeGeoTiffProjection(_GeoTiffProjection.naturalEarth, 0, 0, size, true),
    compact: true,
  );
}

Color Function(double) _tempColorInterpolator(_GeoTiffPalette palette) {
  final rdBu = interpolateRdBu.toUiColorInterpolator();
  final turbo = interpolateTurbo.toUiColorInterpolator();
  return switch (palette) {
    // Invert RdBu so low temperatures are cool blue and high are warm red.
    _GeoTiffPalette.rdBu => (t) => rdBu((1.0 - t).clamp(0.0, 1.0)),
    _GeoTiffPalette.turbo => (t) => turbo(t.clamp(0.0, 1.0)),
  };
}

/// Static miniature thumbnail for the GeoTIFF contours gallery card.
class const GeoTiffContoursThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [GeoTiffContoursThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _GeoTiffContoursPainter(
        bands: _thumbContours,
        mode: _GeoTiffProjection.naturalEarth,
        palette: _GeoTiffPalette.rdBu,
        lambda: 0,
        phi: 0,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive global surface temperature GeoTIFF contours
/// (`@d3/geotiff-contours-ii`).
class const GeoTiffContoursPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GeoTiffContoursPage].
  this;

  @override
  State<GeoTiffContoursPage> createState() => _GeoTiffContoursPageState();
}

class _GeoTiffContoursPageState() extends State<GeoTiffContoursPage> {
  _GeoTiffProjection _mode = _GeoTiffProjection.naturalEarth;
  _GeoTiffPalette _palette = _GeoTiffPalette.rdBu;
  int _levelCount = 14;
  double _lambda = 0;
  double _phi = -15;
  late List<_GeoContourBand> _bands = _buildGeoContours(_levelCount);
  final ValueNotifier<_TempProbe?> _probe = ValueNotifier<_TempProbe?>(null);

  @override
  void dispose() {
    _probe.dispose();
    super.dispose();
  }

  String _formatLat(double lat) =>
      '${lat.abs().toStringAsFixed(1)}°${lat >= 0 ? 'N' : 'S'}';

  String _formatLon(double lon) =>
      '${lon.abs().toStringAsFixed(1)}°${lon >= 0 ? 'E' : 'W'}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final m in _GeoTiffProjection.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() {
                _mode = m;
                _probe.value = null;
              }),
            ),
          for (final p in _GeoTiffPalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Levels',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 124,
                child: Slider(
                  value: _levelCount.toDouble(),
                  min: 6,
                  max: 22,
                  divisions: 16,
                  onChanged: (v) {
                    final n = v.round();
                    setState(() {
                      _levelCount = n;
                      _bands = _buildGeoContours(n);
                    });
                  },
                ),
              ),
              Text(
                '${_bands.length}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<_TempProbe?>(
        valueListenable: _probe,
        builder: (context, p, _) {
          if (p == null) {
            final dragTarget = _mode == _GeoTiffProjection.orthographic
                ? 'globe'
                : 'meridian';
            return Text(
              'Hover the globe to sample surface temperature · '
              'Drag to rotate $dragTarget',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final tempF = p.tempC * 9 / 5 + 32;
          return Text(
            '${_formatLat(p.lat)}, ${_formatLon(p.lon)} · '
            '${p.tempC.toStringAsFixed(1)} °C '
            '(${tempF.toStringAsFixed(1)} °F)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final proj = _makeGeoTiffProjection(
            _mode,
            _lambda,
            _phi,
            size,
            false,
          );
          final spherePath = d3g.geoPath(proj).toUiPath(_sphere);

          void inspect(Offset pos) {
            if (!spherePath.contains(pos)) {
              _probe.value = null;
              return;
            }
            final geo = proj.invert((pos.dx, pos.dy));
            if (geo == null || !geo.$1.isFinite || !geo.$2.isFinite) {
              _probe.value = null;
              return;
            }
            final lon = geo.$1;
            final lat = geo.$2;
            if (lat < -90 || lat > 90) {
              _probe.value = null;
              return;
            }
            final temp = _bilinearTemperature(lon, lat);
            _probe.value = _TempProbe(
              screen: pos,
              lon: lon,
              lat: lat,
              tempC: temp,
            );
          }

          return MouseRegion(
            onHover: (e) => inspect(e.localPosition),
            onExit: (_) => _probe.value = null,
            child: GestureDetector(
              onTapDown: (d) => inspect(d.localPosition),
              onPanUpdate: (d) {
                setState(() {
                  _lambda = (_lambda + d.delta.dx * 0.45) % 360;
                  if (_mode == _GeoTiffProjection.orthographic) {
                    _phi = (_phi - d.delta.dy * 0.45).clamp(-80.0, 80.0);
                  }
                });
                _probe.value = null;
              },
              child: CustomPaint(
                size: size,
                painter: _GeoTiffContoursPainter(
                  bands: _bands,
                  mode: _mode,
                  palette: _palette,
                  lambda: _lambda,
                  phi: _phi,
                  colorScheme: scheme,
                  compact: false,
                  devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                ),
                foregroundPainter: _GeoTiffProbePainter(probe: _probe),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_contour_port (contours marching squares), '
          'flutter_d3_geo_port (geoNaturalEarth1, geoEqualEarth, '
          'geoOrthographic, geoPath, invert), and '
          'flutter_d3_scale_chromatic_port (interpolateRdBu, '
          'interpolateTurbo).',
    );
  }
}

class const _TempProbe({
  required final Offset screen,
  required final double lon,
  required final double lat,
  required final double tempC,
});

class _GeoTiffContoursPainter({
  required final List<_GeoContourBand> bands,
  required final _GeoTiffProjection mode,
  required final _GeoTiffPalette palette,
  required final double lambda,
  required final double phi,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: a thin stroke is a hairline whose
  /// alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paths = compact
        ? _thumbnailGeoTiffPaths(size)
        : _buildGeoTiffPaths(
            bands,
            _makeGeoTiffProjection(mode, lambda, phi, size, compact),
            compact: false,
          );
    final spherePath = paths.sphere;
    final interp = _tempColorInterpolator(palette);

    final minV = bands.isEmpty ? -35.0 : bands.first.value;
    final maxV = bands.isEmpty ? 35.0 : bands.last.value;
    final span = math.max<double>(1e-6, maxV - minV);

    canvas
      ..save()
      ..clipPath(spherePath)
      ..drawPath(spherePath, Paint()..color = interp(0));

    final fillPaint = Paint()..style = PaintingStyle.fill;
    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old logical width (the page strokes up to 0.6 px, the
    // thumbnail strokes up to 1 px).
    double ink(double alpha, double width) =>
        (alpha * width * devicePixelRatio).clamp(0.0, 1.0);
    final contourStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0
      ..color = Colors.black.withValues(alpha: ink(0.16, 0.55));

    for (var i = 0; i < bands.length; ++i) {
      final t = ((bands[i].value - minV) / span).clamp(0.0, 1.0);
      final bandPath = paths.bands[i];
      fillPaint.color = interp(t);
      canvas.drawPath(bandPath, fillPaint);
      // The thin contour lines are separators: a thumbnail leaves them out.
      if (!compact) canvas.drawPath(bandPath, contourStroke);
    }

    // Subtle graticule.
    if (paths.graticule case final graticule?) {
      canvas.drawPath(
        graticule,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0
          ..color = Colors.white.withValues(alpha: ink(0.2, 0.5)),
      );
    }
    canvas
      // Coastline overlay.
      ..drawPath(
        paths.coastlines,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.05
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.black.withValues(
            alpha: compact ? ink(0.72, 0.65) : 0.72,
          ),
      )
      ..restore()
      // Outer sphere boundary.
      ..drawPath(
        spherePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.3
          ..color = colorScheme.onSurface.withValues(
            alpha: compact ? ink(0.5, 0.9) : 0.5,
          ),
      );

    if (!compact) {
      _paintLegend(canvas, size, interp, minV, maxV);
    }
  }

  void _paintLegend(
    Canvas canvas,
    Size size,
    Color Function(double) interp,
    double minV,
    double maxV,
  ) {
    final barW = math.min<double>(260, size.width - 48);
    if (barW < 80) return;
    const barH = 10.0;
    final left = (size.width - barW) / 2;
    final top = size.height - 28;

    const steps = 32;
    final segW = barW / steps;
    final paint = Paint()..style = PaintingStyle.fill;
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barW, barH),
          const Radius.circular(4),
        ),
      );
    for (var i = 0; i < steps; i++) {
      paint.color = interp(i / (steps - 1));
      canvas.drawRect(
        Rect.fromLTWH(left + i * segW, top, segW + 0.6, barH),
        paint,
      );
    }
    canvas
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barW, barH),
          const Radius.circular(4),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = colorScheme.outlineVariant,
      );

    final labelStyle = TextStyle(
      fontSize: 10.5,
      fontFamily: 'monospace',
      color: colorScheme.onSurfaceVariant,
    );
    final midV = (minV + maxV) / 2;
    for (final (label, frac) in [
      ('${minV.round()}°C', 0.0),
      ('${midV.round()}°C', 0.5),
      ('${maxV.round()}°C', 1.0),
    ]) {
      final tp = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      final x = (left + barW * frac - tp.width * frac).clamp(
        4.0,
        size.width - tp.width - 4,
      );
      tp.paint(canvas, Offset(x, top + barH + 3));
    }
  }

  @override
  bool shouldRepaint(covariant _GeoTiffContoursPainter oldDelegate) =>
      bands != oldDelegate.bands ||
      mode != oldDelegate.mode ||
      palette != oldDelegate.palette ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// The probe marker over the map: a pointer move repaints it alone.
class _GeoTiffProbePainter({required final ValueNotifier<_TempProbe?> probe})
    extends CustomPainter {
  this : super(repaint: probe);

  @override
  void paint(Canvas canvas, Size size) {
    final p = probe.value;
    if (p == null) return;
    canvas
      ..drawCircle(
        p.screen,
        6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(
        p.screen,
        3.2,
        Paint()..color = Colors.black.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(covariant _GeoTiffProbePainter oldDelegate) =>
      probe != oldDelegate.probe;
}
