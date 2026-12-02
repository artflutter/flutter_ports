// Original code, not ported from D3: Global atmospheric wind vector field.

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3sc;
import 'package:material_ui/material_ui.dart';

/// Simplified Natural Earth world landmass polygons.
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

final d3g.GeoMultiLineString _graticule = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

enum _WindPattern(final String label) {
  tradeWinds('Trade Winds & Jet Stream'),
  cycloneBasin('Cyclone Basin'),
  monsoonFlow('Monsoon Flow'),
}

enum _WindProjection(final String label) {
  naturalEarth1('Natural Earth'),
  equirectangular('Equirectangular'),
}

enum _WindColorScale(final String label) {
  turbo('Turbo'),
  viridis('Viridis'),
  plasma('Plasma'),
}

final Color Function(double) _turbo = d3sc.interpolateTurbo
    .toUiColorInterpolator();
final Color Function(double) _viridis = d3sc.interpolateViridis
    .toUiColorInterpolator();
final Color Function(double) _plasma = d3sc.interpolatePlasma
    .toUiColorInterpolator();

Color Function(double) _interpolatorFor(_WindColorScale scale) =>
    switch (scale) {
      _WindColorScale.turbo => _turbo,
      _WindColorScale.viridis => _viridis,
      _WindColorScale.plasma => _plasma,
    };

/// Evaluates synthetic atmospheric wind `(uEast, vNorth)` in `m/s` at
/// `(lon, lat)` degrees for the chosen circulation pattern.
(double u, double v) _sampleWind(double lon, double lat, _WindPattern pattern) {
  final rl = lon * math.pi / 180.0;
  final rp = lat * math.pi / 180.0;

  (double, double) addVortex(
    double cLon,
    double cLat,
    double radiusDeg,
    double strength, {
    required bool ccw,
    double inflow = 0.22,
  }) {
    var dx = lon - cLon;
    if (dx > 180) dx -= 360;
    if (dx < -180) dx += 360;
    final dy = lat - cLat;
    final r2 = dx * dx + dy * dy;
    final r = math.sqrt(r2 + 9.0);
    final decay = math.exp(-r2 / (2.0 * radiusDeg * radiusDeg));
    final sign = ccw ? 1.0 : -1.0;
    final tangU = -dy / r * sign;
    final tangV = dx / r * sign;
    final radU = -dx / r * inflow;
    final radV = -dy / r * inflow;
    final mag = strength * decay * (r / (r + 5.0));
    return ((tangU + radU) * mag, (tangV + radV) * mag);
  }

  switch (pattern) {
    case _WindPattern.tradeWinds:
      // Planetary Hadley/Ferrel/Polar cells + Rossby jet meanders
      final absLat = lat.abs();
      final tradeBelt = -14.0 * math.exp(-math.pow((absLat - 15) / 14, 2));
      final jetBelt = 32.0 * math.exp(-math.pow((absLat - 46) / 13, 2));
      final polarBelt = -9.0 * math.exp(-math.pow((absLat - 76) / 11, 2));
      final rossbyU = 4.5 * math.cos(rl * 3.0 + (lat >= 0 ? 0.5 : -0.6));
      final rossbyV =
          7.5 *
              math.sin(rl * 3.0 + 0.4) *
              math.exp(-math.pow((absLat - 44) / 18, 2)) -
          3.8 * math.sin(rp * 2.0);
      return (tradeBelt + jetBelt + polarBelt + rossbyU, rossbyV);

    case _WindPattern.cycloneBasin:
      var u = 8.0 * math.cos(rp * 2.2);
      var v = 2.0 * math.sin(rl * 2.0);
      // North Atlantic extratropical cyclone (CCW)
      final v1 = addVortex(-42, 34, 24, 34, ccw: true);
      // Western Pacific typhoon gyre (CCW)
      final v2 = addVortex(134, 24, 22, 36, ccw: true);
      // South Indian / Southern Ocean cyclone (CW)
      final v3 = addVortex(68, -32, 26, 30, ccw: false);
      // Azores / Subtropical anticyclone ridge (CW)
      final v4 = addVortex(-126, 28, 24, 20, ccw: false, inflow: -0.14);
      u += v1.$1 + v2.$1 + v3.$1 + v4.$1;
      v += v1.$2 + v2.$2 + v3.$2 + v4.$2;
      return (u, v);

    case _WindPattern.monsoonFlow:
      // Background Pacific / Atlantic trades + Southern westerlies
      var u =
          -10.0 * math.exp(-math.pow((lat.abs() - 16) / 15, 2)) +
          22.0 * math.exp(-math.pow((lat + 48) / 14, 2));
      var v = -2.5 * math.sin(rp * 2.0);

      // Somali cross-equatorial low-level jet curving SW -> NE into India
      var dxSom = lon - 62.0;
      if (dxSom > 180) dxSom -= 360;
      final dySom = lat - 12.0;
      final somDecay = math.exp(
        -(dxSom * dxSom) / (2.0 * 32.0 * 32.0) -
            (dySom * dySom) / (2.0 * 20.0 * 20.0),
      );
      u += 34.0 * somDecay;
      v += 22.0 * somDecay * math.cos((lon - 52.0) * math.pi / 90.0);

      // Tibetan / South Asian monsoon thermal low (CCW)
      final vLow = addVortex(78, 26, 22, 24, ccw: true, inflow: 0.28);
      // Mascarene High in South Indian Ocean (CCW in SH)
      final vHigh = addVortex(62, -26, 26, 22, ccw: true, inflow: -0.18);
      u += vLow.$1 + vHigh.$1;
      v += vLow.$2 + vHigh.$2;
      return (u, v);
  }
}

String _compassDirection(double headingDeg) {
  const dirs = <String>['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  final idx = (((headingDeg % 360) + 360) % 360 / 45.0).round() % 8;
  return dirs[idx];
}

d3g.GeoProjection _buildProjection(
  _WindProjection kind,
  Size size, {
  required double pad,
  required double bottomReserve,
}) {
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2 - bottomReserve);
  return switch (kind) {
    _WindProjection.naturalEarth1 => d3g.geoNaturalEarth1(),
    _WindProjection.equirectangular => d3g.geoEquirectangular(),
  }..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
}

/// Live miniature thumbnail for the Global vector field gallery card.
class const VectorFieldThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VectorFieldThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VectorFieldPainter(
        pattern: _WindPattern.tradeWinds,
        projectionKind: _WindProjection.naturalEarth1,
        colorScale: _WindColorScale.turbo,
        stepDeg: 20,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive global atmospheric wind vector field (`@d3/vector-field`).
class const VectorFieldPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VectorFieldPage].
  this;

  @override
  State<VectorFieldPage> createState() => _VectorFieldPageState();
}

class _VectorFieldPageState() extends State<VectorFieldPage> {
  _WindPattern _pattern = _WindPattern.tradeWinds;
  _WindProjection _projectionKind = _WindProjection.naturalEarth1;
  _WindColorScale _colorScale = _WindColorScale.turbo;
  double _densityLevel = 3; // 1 (sparse 20°) .. 5 (dense 10°)
  d3g.GeoPosition? _hoverGeo;
  Size _lastSize = const Size(760, 480);

  double get _stepDeg => 22.5 - _densityLevel * 2.5;

  void _updateHover(Offset localPosition) {
    final proj = _buildProjection(
      _projectionKind,
      _lastSize,
      pad: 18,
      bottomReserve: 34,
    );
    final inv = proj.invert((localPosition.dx, localPosition.dy));
    if (inv == null || !inv.$1.isFinite || !inv.$2.isFinite) {
      if (_hoverGeo != null) setState(() => _hoverGeo = null);
      return;
    }
    if (inv.$2.abs() > 84.0) return;
    final fwd = proj(inv);
    if (fwd == null || (Offset(fwd.$1, fwd.$2) - localPosition).distance > 6) {
      if (_hoverGeo != null) setState(() => _hoverGeo = null);
      return;
    }
    setState(() => _hoverGeo = inv);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final pattern in _WindPattern.values)
            ChoiceChip(
              label: Text(pattern.label),
              selected: _pattern == pattern,
              onSelected: (_) => setState(() => _pattern = pattern),
            ),
          for (final proj in _WindProjection.values)
            ChoiceChip(
              label: Text(proj.label),
              selected: _projectionKind == proj,
              onSelected: (_) => setState(() {
                _projectionKind = proj;
                _hoverGeo = null;
              }),
            ),
          for (final scale in _WindColorScale.values)
            ChoiceChip(
              label: Text(scale.label),
              selected: _colorScale == scale,
              onSelected: (_) => setState(() => _colorScale = scale),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Grid ${_stepDeg.toStringAsFixed(0)}°',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
              SizedBox(
                width: 128,
                child: Slider(
                  value: _densityLevel,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setState(() => _densityLevel = v),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          final style = theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          );
          final h = _hoverGeo;
          if (h == null) {
            return Text(
              '${_pattern.label} · ${_projectionKind.label} · '
              '${_colorScale.label} · Hover anywhere to sample speed & heading',
              style: style,
            );
          }
          final (u, v) = _sampleWind(h.$1, h.$2, _pattern);
          final speed = math.sqrt(u * u + v * v);
          final knots = speed * 1.94384;
          final heading = (math.atan2(u, v) * 180.0 / math.pi + 360.0) % 360.0;
          final dir = _compassDirection(heading);
          final ns = h.$2 >= 0 ? 'N' : 'S';
          final ew = h.$1 >= 0 ? 'E' : 'W';
          return Text(
            '${h.$2.abs().toStringAsFixed(1)}°$ns, '
            '${h.$1.abs().toStringAsFixed(1)}°$ew · '
            'speed ${speed.toStringAsFixed(1)} m/s '
            '(${knots.toStringAsFixed(0)} kt) · '
            'heading ${heading.toStringAsFixed(0)}° ($dir)',
            style: style,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          _lastSize = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) => _updateHover(e.localPosition),
            onExit: (_) => setState(() => _hoverGeo = null),
            child: CustomPaint(
              size: _lastSize,
              foregroundPainter: _VectorFieldProbePainter(
                pattern: _pattern,
                projectionKind: _projectionKind,
                colorScale: _colorScale,
                hoverGeo: _hoverGeo,
              ),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: _lastSize,
                  painter: _VectorFieldPainter(
                    pattern: _pattern,
                    projectionKind: _projectionKind,
                    colorScale: _colorScale,
                    stepDeg: _stepDeg,
                    colorScheme: scheme,
                    compact: false,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoNaturalEarth1, '
          'geoEquirectangular, geoGraticule10, geoPath) and '
          'flutter_d3_scale_chromatic_port (interpolateTurbo, '
          'interpolateViridis, interpolatePlasma). Wind arrows scale in length '
          'and color by wind magnitude (0–40 m/s).',
    );
  }
}

const double _maxSpeed = 38;

/// The color bins of the wind arrows: the arrows of one bin share one color
/// and one width, so each bin is one stroke path. The bins are finer than the
/// eye can tell apart at each size.
int _arrowBins({required bool compact}) => compact ? 12 : 64;

/// The projected paths of one vector field frame.
final class _WindGeometry({
  required final Path sphere,
  required final Path? graticule,
  required final Path land,
  required final List<Path?> arrowBins,
});

_WindGeometry _buildWindGeometry(
  _WindPattern pattern,
  _WindProjection projectionKind,
  double stepDeg,
  Size size, {
  required bool compact,
}) {
  final proj = _buildProjection(
    projectionKind,
    size,
    pad: compact ? 6.0 : 18.0,
    bottomReserve: compact ? 0.0 : 34.0,
  );
  final path = d3g.geoPath(proj);
  final baseArrowLen = compact
      ? math.max<double>(5, size.width * 0.036)
      : math.max<double>(8, stepDeg * 0.82);
  final bins = _arrowBins(compact: compact);
  final arrowBins = List<Path?>.filled(bins, null);

  for (var lat = -75.0; lat <= 75.0; lat += stepDeg) {
    final cosLat = math.cos(lat * math.pi / 180.0).clamp(0.25, 1.0);
    final lonStep = math.min<double>(45, stepDeg / cosLat);
    for (var lon = -175.0; lon <= 175.0; lon += lonStep) {
      final origin = proj((lon, lat));
      if (origin == null) continue;
      final (u, v) = _sampleWind(lon, lat, pattern);
      final speed = math.sqrt(u * u + v * v);
      if (speed < 0.4) continue;

      final norm = (speed / _maxSpeed).clamp(0.0, 1.0);

      // Project a small step along the wind vector to match local map
      // meridian/parallel orientation accurately.
      const epsDeg = 1.6;
      final tipGeo = (
        lon + (u / speed) * epsDeg / cosLat,
        (lat + (v / speed) * epsDeg).clamp(-85.0, 85.0),
      );
      final tipProj = proj(tipGeo);
      if (tipProj == null) continue;

      final dx = tipProj.$1 - origin.$1;
      final dy = tipProj.$2 - origin.$2;
      final dLen = math.sqrt(dx * dx + dy * dy);
      if (dLen < 1e-4) continue;

      final ux = dx / dLen;
      final uy = dy / dLen;
      final arrowLen = baseArrowLen * (0.42 + 0.78 * norm);
      final p0x = origin.$1 - ux * arrowLen * 0.4;
      final p0y = origin.$2 - uy * arrowLen * 0.4;
      final p1x = origin.$1 + ux * arrowLen * 0.6;
      final p1y = origin.$2 + uy * arrowLen * 0.6;

      final headLen = math.max<double>(compact ? 2.6 : 4.2, arrowLen * 0.34);
      const headCos = 0.82;
      const headSin = 0.57;
      final bin = (norm * (bins - 1)).round();
      (arrowBins[bin] ??= Path())
        ..moveTo(p0x, p0y)
        ..lineTo(p1x, p1y)
        ..moveTo(
          p1x - headLen * (ux * headCos - uy * headSin),
          p1y - headLen * (uy * headCos + ux * headSin),
        )
        ..lineTo(p1x, p1y)
        ..lineTo(
          p1x - headLen * (ux * headCos + uy * headSin),
          p1y - headLen * (uy * headCos - ux * headSin),
        );
    }
  }

  return _WindGeometry(
    sphere: path.toUiPath(_sphere),
    // The thumbnail drops the faint sub-pixel graticule.
    graticule: compact ? null : path.toUiPath(_graticule),
    land: path.toUiPath(_worldLand),
    arrowBins: arrowBins,
  );
}

class _VectorFieldPainter({
  required final _WindPattern pattern,
  required final _WindProjection projectionKind,
  required final _WindColorScale colorScale,
  required final double stepDeg,
  required final ColorScheme colorScheme,
  required final bool compact,
  required final double devicePixelRatio,
}) extends CustomPainter {
  static Size? _compactSize;
  static _WindGeometry? _compactGeometry;

  _WindGeometry _geometry(Size size) {
    _WindGeometry build() => _buildWindGeometry(
      pattern,
      projectionKind,
      stepDeg,
      size,
      compact: compact,
    );
    if (!compact) return build();
    // The thumbnail has fixed inputs: its paths depend on the size only.
    final cached = _compactGeometry;
    if (cached != null && _compactSize == size) return cached;
    _compactSize = size;
    return _compactGeometry = build();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final geometry = _geometry(size);
    final interp = _interpolatorFor(colorScale);

    final oceanBg = dark ? const Color(0xFF0A1424) : const Color(0xFF101D30);
    final landFill = dark ? const Color(0xFF1C293B) : const Color(0xFF213248);
    final landStroke = Colors.white.withValues(alpha: 0.28);
    final gratColor = Colors.white.withValues(alpha: 0.08);

    final spherePath = geometry.sphere;
    canvas
      ..save()
      ..clipPath(spherePath)
      ..drawPath(spherePath, Paint()..color = oceanBg);
    if (geometry.graticule case final graticule?) {
      canvas.drawPath(
        graticule,
        Paint()
          ..color = gratColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
    }

    canvas.drawPath(geometry.land, Paint()..color = landFill);
    // The thumbnail drops the faint sub-pixel coastline.
    if (!compact) {
      canvas.drawPath(
        geometry.land,
        Paint()
          ..color = landStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      );
    }

    // The thumbnail arrows and sphere outline are hairlines, the cheapest
    // stroke on the web renderer; the alpha keeps the ink of the old 1 and
    // 0.9 logical px strokes.
    final shaftPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final bins = geometry.arrowBins;
    for (var bin = 0; bin < bins.length; bin++) {
      final arrows = bins[bin];
      if (arrows == null) continue;
      final norm = bin / (bins.length - 1);
      final color = interp(norm);
      shaftPaint
        ..color = compact
            ? color.withValues(
                alpha: (color.a * devicePixelRatio).clamp(0.0, 1.0),
              )
            : color
        ..strokeWidth = compact ? 0 : (1.2 + 0.9 * norm);
      canvas.drawPath(arrows, shaftPaint);
    }

    canvas
      ..restore()
      ..drawPath(
        spherePath,
        Paint()
          ..color = colorScheme.onSurface.withValues(
            alpha: compact
                ? (0.35 * 0.9 * devicePixelRatio).clamp(0.0, 1.0)
                : 0.35,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.3,
      );

    // Compact speed color-ramp legend along the bottom
    if (!compact && size.width >= 180) {
      final barWidth = math.min<double>(260, size.width - 120);
      final barLeft = (size.width - barWidth) * 0.5;
      final barTop = size.height - 24;
      final barRect = Rect.fromLTWH(barLeft, barTop, barWidth, 8);
      const stops = 24;
      final colors = <Color>[
        for (var i = 0; i <= stops; i++) interp(i / stops),
      ];
      canvas.drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(4)),
        Paint()..shader = LinearGradient(colors: colors).createShader(barRect),
      );
      _paintLegendLabel(
        canvas,
        '0 m/s',
        Offset(barLeft - 38, barTop - 2),
        colorScheme.onSurfaceVariant,
      );
      _paintLegendLabel(
        canvas,
        '40 m/s',
        Offset(barLeft + barWidth + 8, barTop - 2),
        colorScheme.onSurfaceVariant,
      );
    }
  }

  void _paintLegendLabel(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
  ) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _VectorFieldPainter oldDelegate) =>
      pattern != oldDelegate.pattern ||
      projectionKind != oldDelegate.projectionKind ||
      colorScale != oldDelegate.colorScale ||
      stepDeg != oldDelegate.stepDeg ||
      compact != oldDelegate.compact ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// The hover probe of the page: a separate layer, so a hover repaints only
/// the probe and not the field.
class _VectorFieldProbePainter({
  required final _WindPattern pattern,
  required final _WindProjection projectionKind,
  required final _WindColorScale colorScale,
  required final d3g.GeoPosition? hoverGeo,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoverGeo;
    if (hovered == null) return;
    final proj = _buildProjection(
      projectionKind,
      size,
      pad: 18,
      bottomReserve: 34,
    );
    final pt = proj(hovered);
    if (pt == null) return;
    final pos = Offset(pt.$1, pt.$2);
    final (u, v) = _sampleWind(hovered.$1, hovered.$2, pattern);
    final speed = math.sqrt(u * u + v * v);
    final color = _interpolatorFor(colorScale)(
      (speed / _maxSpeed).clamp(0.0, 1.0),
    );
    canvas
      ..drawCircle(
        pos,
        9,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(pos, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _VectorFieldProbePainter oldDelegate) =>
      pattern != oldDelegate.pattern ||
      projectionKind != oldDelegate.projectionKind ||
      colorScale != oldDelegate.colorScale ||
      hoverGeo != oldDelegate.hoverGeo;
}
