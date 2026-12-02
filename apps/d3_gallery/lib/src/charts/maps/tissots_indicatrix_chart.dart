// Original code, not ported from D3: Tissot's indicatrix map.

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

final d3g.GeoMultiLineString _graticule = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

enum _TissotProjection(final String label, final String propertyTag) {
  mercator('Mercator', 'Conformal'),
  equalEarth('Equal Earth', 'Equal-area'),
  orthographic('Orthographic', 'Perspective'),
  stereographic('Stereographic', 'Conformal'),
  naturalEarth1('Natural Earth', 'Compromise'),
  equirectangular('Equirectangular', 'Equidistant'),
  azimuthalEqualArea('Azimuthal Equal-Area', 'Equal-area'),
}

d3g.GeoProjection _buildProjection(
  _TissotProjection kind,
  Size size, {
  required double pad,
  required double lambda,
  required double phi,
}) {
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);

  final projection = switch (kind) {
    _TissotProjection.mercator => d3g.geoMercator(),
    _TissotProjection.equalEarth => d3g.geoEqualEarth(),
    _TissotProjection.orthographic => d3g.geoOrthographic(),
    _TissotProjection.stereographic => d3g.geoStereographic()..clipAngle = 122,
    _TissotProjection.naturalEarth1 => d3g.geoNaturalEarth1(),
    _TissotProjection.equirectangular => d3g.geoEquirectangular(),
    _TissotProjection.azimuthalEqualArea => d3g.geoAzimuthalEqualArea(),
  }..rotate = (lambda, phi, 0);

  if (kind == _TissotProjection.mercator) {
    final s = math.min(w, h) / (2 * math.pi);
    projection
      ..scale = s
      ..translate = (pad + w * 0.5, pad + h * 0.5)
      ..clipExtent = ((pad, pad), (pad + w, pad + h));
  } else {
    projection.fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
  }
  return projection;
}

List<d3g.GeoPosition> _indicatrixCenters(_TissotProjection kind) {
  final centers = <d3g.GeoPosition>[];
  const lats = <double>[-60, -30, 0, 30, 60];
  for (final lat in lats) {
    for (var lon = -150.0; lon <= 180.0; lon += 30) {
      centers.add((lon, lat));
    }
  }
  if (kind != _TissotProjection.mercator) {
    centers
      ..add(const (0, 82))
      ..add(const (0, -82));
  }
  return centers;
}

final class const _DistortionSample({
  required final double lon,
  required final double lat,
  required final double areaScale,
  required final double maxAngularDeg,
  required final double semiMajor,
  required final double semiMinor,
});

_DistortionSample? _computeDistortion(
  d3g.GeoProjection projection,
  double lon,
  double lat,
) {
  final clampedLat = lat.clamp(-84.5, 84.5);
  final cosLat = math.cos(clampedLat * math.pi / 180.0);
  if (cosLat.abs() < 1e-3) return null;

  const deltaDeg = 0.08;
  final dLon = deltaDeg / cosLat;
  const dRad = deltaDeg * math.pi / 180.0;

  final pE = projection((lon + dLon, clampedLat));
  final pW = projection((lon - dLon, clampedLat));
  final pN = projection((lon, clampedLat + deltaDeg));
  final pS = projection((lon, clampedLat - deltaDeg));
  if (pE == null || pW == null || pN == null || pS == null) return null;

  final k = projection.scale;
  if (k <= 0) return null;

  final denom = 2.0 * dRad * k;
  final ux = (pE.$1 - pW.$1) / denom;
  final uy = (pE.$2 - pW.$2) / denom;
  final vx = (pN.$1 - pS.$1) / denom;
  final vy = (pN.$2 - pS.$2) / denom;

  if (!ux.isFinite || !uy.isFinite || !vx.isFinite || !vy.isFinite) {
    return null;
  }

  final e = ux * ux + uy * uy;
  final g = vx * vx + vy * vy;
  final det = (ux * vy - uy * vx).abs();
  if (det < 1e-6 || det > 1e4) return null;

  final apb = math.sqrt(math.max<double>(0, e + g + 2 * det));
  final amb = math.sqrt(math.max<double>(0, e + g - 2 * det));
  final a = (apb + amb) * 0.5;
  final b = math.max<double>(1e-6, (apb - amb) * 0.5);
  final ratio = ((a - b) / (a + b)).clamp(0.0, 1.0);
  final omegaDeg = 2.0 * math.asin(ratio) * 180.0 / math.pi;

  return _DistortionSample(
    lon: lon,
    lat: clampedLat,
    areaScale: det,
    maxAngularDeg: omegaDeg,
    semiMajor: a,
    semiMinor: b,
  );
}

/// Live miniature thumbnail for Tissot's indicatrix gallery card.
class const TissotsIndicatrixThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TissotsIndicatrixThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TissotPainter(
        projectionKind: _TissotProjection.equalEarth,
        radiusDeg: 5.5,
        lambda: 0,
        phi: 0,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Tissot's indicatrix projection explorer
/// (`@d3/tissots-indicatrix`).
class const TissotsIndicatrixPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TissotsIndicatrixPage].
  this;

  @override
  State<TissotsIndicatrixPage> createState() => _TissotsIndicatrixPageState();
}

class _TissotsIndicatrixPageState() extends State<TissotsIndicatrixPage> {
  _TissotProjection _projectionKind = _TissotProjection.mercator;
  double _radiusDeg = 5;
  double _lambda = 0;
  double _phi = 0;
  d3g.GeoPosition? _hoverGeo;
  _DistortionSample? _hoverSample;
  Size _lastSize = const Size(760, 460);

  void _updateHover(Offset localPosition) {
    final proj = _buildProjection(
      _projectionKind,
      _lastSize,
      pad: 22,
      lambda: _lambda,
      phi: _phi,
    );
    final inv = proj.invert((localPosition.dx, localPosition.dy));
    if (inv == null || !inv.$1.isFinite || !inv.$2.isFinite) {
      if (_hoverGeo != null) {
        setState(() {
          _hoverGeo = null;
          _hoverSample = null;
        });
      }
      return;
    }
    if (inv.$2.abs() > 85.0) return;
    final check = proj(inv);
    if (check == null) {
      if (_hoverGeo != null) {
        setState(() {
          _hoverGeo = null;
          _hoverSample = null;
        });
      }
      return;
    }
    final dist = (Offset(check.$1, check.$2) - localPosition).distance;
    if (dist > 6) {
      if (_hoverGeo != null) {
        setState(() {
          _hoverGeo = null;
          _hoverSample = null;
        });
      }
      return;
    }
    final sample = _computeDistortion(proj, inv.$1, inv.$2);
    setState(() {
      _hoverGeo = inv;
      _hoverSample = sample;
    });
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
          for (final kind in _TissotProjection.values)
            ChoiceChip(
              label: Text(kind.label),
              selected: _projectionKind == kind,
              onSelected: (_) => setState(() {
                _projectionKind = kind;
                _hoverGeo = null;
                _hoverSample = null;
                if (kind == _TissotProjection.orthographic ||
                    kind == _TissotProjection.stereographic ||
                    kind == _TissotProjection.azimuthalEqualArea) {
                  _phi = -20;
                } else {
                  _phi = 0;
                }
              }),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Radius ${_radiusDeg.toStringAsFixed(1)}°',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _radiusDeg,
                  min: 2,
                  max: 8,
                  divisions: 12,
                  onChanged: (v) => setState(() => _radiusDeg = v),
                ),
              ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _lambda = 0;
              _phi = 0;
              _hoverGeo = null;
              _hoverSample = null;
            }),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reset'),
          ),
        ],
      ),
      readout: Builder(
        builder: (context) {
          final style = theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          );
          final sample = _hoverSample;
          if (sample == null) {
            return Text(
              '${_projectionKind.label} (${_projectionKind.propertyTag}) · '
              'Drag to rotate · Hover to measure local area & angular '
              'distortion',
              style: style,
            );
          }
          final ns = sample.lat >= 0 ? 'N' : 'S';
          final ew = sample.lon >= 0 ? 'E' : 'W';
          return Text(
            '${sample.lat.abs().toStringAsFixed(1)}°$ns, '
            '${sample.lon.abs().toStringAsFixed(1)}°$ew · '
            'Area σ = ${sample.areaScale.toStringAsFixed(2)}× · '
            'Angular ω = ${sample.maxAngularDeg.toStringAsFixed(1)}° · '
            'a/b = ${(sample.semiMajor / sample.semiMinor).toStringAsFixed(2)}',
            style: style,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          _lastSize = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.grab,
            onHover: (e) => _updateHover(e.localPosition),
            onExit: (_) => setState(() {
              _hoverGeo = null;
              _hoverSample = null;
            }),
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _lambda = (_lambda + details.delta.dx * 0.45) % 360;
                  _phi = (_phi - details.delta.dy * 0.45).clamp(-80.0, 80.0);
                });
              },
              child: CustomPaint(
                size: _lastSize,
                foregroundPainter: _TissotProbePainter(
                  projectionKind: _projectionKind,
                  radiusDeg: _radiusDeg,
                  lambda: _lambda,
                  phi: _phi,
                  hoverGeo: _hoverGeo,
                  colorScheme: scheme,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: _lastSize,
                    painter: _TissotPainter(
                      projectionKind: _projectionKind,
                      radiusDeg: _radiusDeg,
                      lambda: _lambda,
                      phi: _phi,
                      colorScheme: scheme,
                      compact: false,
                      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoCircle, geoMercator, '
          'geoEqualEarth, geoOrthographic, geoStereographic, '
          'geoNaturalEarth1, geoEquirectangular, geoAzimuthalEqualArea, '
          'geoGraticule10, geoPath). Every crimson ellipse is an identical '
          'spherical cap projected onto the plane; conformal projections keep '
          'circles circular (ω = 0°) while equal-area projections preserve '
          'area (σ = 1.00×).',
    );
  }
}

/// The projected paths of one Tissot frame.
///
/// The indicatrix fills are split into two paths by the parity of their
/// longitude index: only the neighbours of one row can overlap, so no fill
/// path overlaps itself and the translucent fills keep their alpha. All the
/// opaque indicatrix outlines are one path.
final class _TissotGeometry({
  required final Path sphere,
  required final Path? graticule,
  required final Path land,
  required final Path evenFills,
  required final Path oddFills,
  required final Path outlines,
});

_TissotGeometry _buildGeometry(
  _TissotProjection kind,
  Size size, {
  required double radiusDeg,
  required double lambda,
  required double phi,
  required bool compact,
}) {
  final proj = _buildProjection(
    kind,
    size,
    pad: compact ? 6.0 : 22.0,
    lambda: lambda,
    phi: phi,
  );
  final path = d3g.geoPath(proj);
  final circleGen = d3g.geoCircle(
    radius: radiusDeg,
    precision: compact ? 15 : 8,
  );
  final evenFills = Path();
  final oddFills = Path();
  final outlines = Path();
  final centers = _indicatrixCenters(kind);
  for (var i = 0; i < centers.length; i++) {
    circleGen.center = centers[i];
    final uiPath = path.toUiPath(circleGen());
    (i.isEven ? evenFills : oddFills).addPath(uiPath, Offset.zero);
    outlines.addPath(uiPath, Offset.zero);
  }
  return _TissotGeometry(
    sphere: path.toUiPath(_sphere),
    // The thumbnail drops the faint sub-pixel graticule.
    graticule: compact ? null : path.toUiPath(_graticule),
    land: path.toUiPath(_worldLand),
    evenFills: evenFills,
    oddFills: oddFills,
    outlines: outlines,
  );
}

class _TissotPainter({
  required final _TissotProjection projectionKind,
  required final double radiusDeg,
  required final double lambda,
  required final double phi,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static Size? _compactSize;
  static _TissotGeometry? _compactGeometry;

  _TissotGeometry _geometry(Size size) {
    if (!compact) {
      return _buildGeometry(
        projectionKind,
        size,
        radiusDeg: radiusDeg,
        lambda: lambda,
        phi: phi,
        compact: false,
      );
    }
    // The thumbnail has fixed inputs: its paths depend on the size only.
    final cached = _compactGeometry;
    if (cached != null && _compactSize == size) return cached;
    _compactSize = size;
    return _compactGeometry = _buildGeometry(
      projectionKind,
      size,
      radiusDeg: radiusDeg,
      lambda: lambda,
      phi: phi,
      compact: true,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = _geometry(size);
    final dark = colorScheme.brightness == Brightness.dark;

    final oceanColor = dark ? const Color(0xFF0F2036) : const Color(0xFFE0F2FE);
    final landFill = dark ? const Color(0xFF284255) : const Color(0xFFD6E4D0);
    final landStroke = dark ? const Color(0xFF4E768F) : const Color(0xFF7B9B7E);
    final gratColor = dark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFF475569).withValues(alpha: 0.22);
    final circleFill = dark
        ? const Color(0xFFFB7185).withValues(alpha: 0.34)
        : const Color(0xFFDC2626).withValues(alpha: 0.28);
    final circleStroke = dark
        ? const Color(0xFFFDA4AF)
        : const Color(0xFFB91C1C);

    final spherePath = geometry.sphere;
    // The projection already clips each geometry to the sphere; the thumbnail
    // skips the path clip, which only trims sub-pixel stroke overhangs.
    if (!compact) {
      canvas
        ..save()
        ..clipPath(spherePath);
    }
    canvas.drawPath(spherePath, Paint()..color = oceanColor);
    if (geometry.graticule case final graticule?) {
      canvas.drawPath(
        graticule,
        Paint()
          ..color = gratColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }

    // The thumbnail strokes are hairlines (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    Color ink(Color color, double width) => compact
        ? color.withValues(
            alpha: (color.a * width * devicePixelRatio).clamp(0.0, 1.0),
          )
        : color;

    final fillPaint = Paint()..color = circleFill;
    canvas
      ..drawPath(geometry.land, Paint()..color = landFill)
      ..drawPath(
        geometry.land,
        Paint()
          ..color = ink(landStroke, 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 0.85,
      )
      ..drawPath(geometry.evenFills, fillPaint)
      ..drawPath(geometry.oddFills, fillPaint)
      ..drawPath(
        geometry.outlines,
        Paint()
          ..color = ink(circleStroke, 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.05,
      );

    if (!compact) canvas.restore();
    canvas.drawPath(
      spherePath,
      Paint()
        ..color = ink(colorScheme.onSurface.withValues(alpha: 0.42), 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant _TissotPainter oldDelegate) =>
      projectionKind != oldDelegate.projectionKind ||
      radiusDeg != oldDelegate.radiusDeg ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      compact != oldDelegate.compact ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// The hover probe of the page: a separate layer, so a hover repaints only
/// the probe and not the map.
class _TissotProbePainter({
  required final _TissotProjection projectionKind,
  required final double radiusDeg,
  required final double lambda,
  required final double phi,
  required final d3g.GeoPosition? hoverGeo,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoverGeo;
    if (hovered == null) return;
    final proj = _buildProjection(
      projectionKind,
      size,
      pad: 22,
      lambda: lambda,
      phi: phi,
    );
    final circleGen = d3g.geoCircle(radius: radiusDeg, precision: 8)
      ..center = hovered;
    final probePath = d3g.geoPath(proj).toUiPath(circleGen());
    canvas
      ..drawPath(
        probePath,
        Paint()..color = colorScheme.primary.withValues(alpha: 0.32),
      )
      ..drawPath(
        probePath,
        Paint()
          ..color = colorScheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    final pt = proj(hovered);
    if (pt != null) {
      canvas.drawCircle(
        Offset(pt.$1, pt.$2),
        3.5,
        Paint()..color = colorScheme.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TissotProbePainter oldDelegate) =>
      projectionKind != oldDelegate.projectionKind ||
      radiusDeg != oldDelegate.radiusDeg ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      hoverGeo != oldDelegate.hoverGeo ||
      colorScheme != oldDelegate.colorScheme;
}
