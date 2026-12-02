// Original code, not ported from D3: Orthographic to Equirectangular (@d3/orthographic-to-equirectangular).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:material_ui/material_ui.dart';

/// Simplified world landmass polygons (clockwise spherical winding for d3-geo).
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

/// The 10° graticule of `geoGraticule10()` with its points every 5° in place
/// of 2.5°: at the page scale the chords stay within 0.2 px of the arcs, and
/// the stroked path has about 40% fewer vertices to rasterize on each frame.
final d3g.GeoMultiLineString _graticule10 = (d3g.geoGraticule()
  ..precision = 5)();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

/// Builds a blended projection from Orthographic (`blend = 0`) to
/// Equirectangular (`blend = 1`) following `@d3/orthographic-to-equirectangular`.
d3g.GeoProjection _blendedProjection({
  required double blend,
  required double lambda,
  required double phi,
  required Size size,
  required bool compact,
}) {
  final t = blend.clamp(0.0, 1.0);
  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);

  final orthoScale = math.min(w, h) * 0.48;
  final equirectScale = math.min(w / (2 * math.pi), h / math.pi);
  final scale = orthoScale + (equirectScale - orthoScale) * t;

  final d3g.GeoProjection proj;
  if (t <= 1e-4) {
    proj = d3g.geoOrthographic();
  } else if (t >= 1 - 1e-4) {
    proj = d3g.geoEquirectangular();
  } else {
    final raw = d3g.geoRawProjection((l, p) {
      final (ox, oy) = d3g.geoOrthographicRaw(l, p);
      final (ex, ey) = d3g.geoEquirectangularRaw(l, p);
      return (ox + (ex - ox) * t, oy + (ey - oy) * t);
    });
    proj = d3g.geoProjection(raw)..clipAngle = 90 + 89.5 * easeQuadIn(t);
  }

  return proj
    ..scale = scale
    ..translate = (size.width * 0.5, size.height * 0.5)
    ..rotate = (lambda, phi * (1 - t), 0)
    ..precision = compact ? 0.8 : 0.4;
}

/// Live miniature thumbnail for the Orthographic to Equirectangular card.
class const OrthographicToEquirectangularThumbnail({super.key})
    extends StatelessWidget {
  /// Creates an [OrthographicToEquirectangularThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _OrthoToEquirectPainter(
        blend: 0.42,
        lambda: -20,
        phi: -16,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive morph between Orthographic globe and Equirectangular world map
/// (`@d3/orthographic-to-equirectangular`).
class const OrthographicToEquirectangularPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [OrthographicToEquirectangularPage].
  this;

  @override
  State<OrthographicToEquirectangularPage> createState() =>
      _OrthographicToEquirectangularPageState();
}

class _OrthographicToEquirectangularPageState()
    extends State<OrthographicToEquirectangularPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  )..addListener(_onTick);

  final ValueNotifier<double> _blend = ValueNotifier<double>(0);
  bool _playing = true;
  double _lambda = -18;
  double _phi = -18;

  @override
  void initState() {
    super.initState();
    _controller.repeat(reverse: true);
  }

  void _onTick() {
    // Pause briefly at both endpoints (0 = globe, 1 = flat map).
    final v = _controller.value;
    final remapped = ((v - 0.14) / 0.72).clamp(0.0, 1.0);
    _blend.value = easeCubicInOut(remapped);
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      _controller.repeat(reverse: true);
      setState(() => _playing = true);
    }
  }

  void _setManualBlend(double value) {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    }
    _blend.value = value;
    _controller.value = 0.14 + value * 0.72;
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _blend.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _blend,
            builder: (context, blend, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Blend',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: Slider(value: blend, onChanged: _setManualBlend),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    '${(blend * 100).round()}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Rotate λ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 130,
                child: Slider(
                  value: _lambda,
                  min: -180,
                  max: 180,
                  onChanged: (v) => setState(() => _lambda = v),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<double>(
        valueListenable: _blend,
        builder: (context, blend, _) {
          final modeLabel = blend < 0.05
              ? 'Orthographic Globe'
              : blend > 0.95
              ? 'Equirectangular Plate Carrée'
              : 'Morphing (${(blend * 100).round()}% Equirectangular)';
          return Text(
            '$modeLabel · λ = ${_lambda.toStringAsFixed(0)}°, '
            'φ = ${_phi.toStringAsFixed(0)}° · Drag to rotate',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: GestureDetector(
        onPanUpdate: (d) {
          setState(() {
            _lambda = ((_lambda + d.delta.dx * 0.45 + 180) % 360) - 180;
            _phi = (_phi - d.delta.dy * 0.4).clamp(-75.0, 75.0);
          });
        },
        child: ValueListenableBuilder<double>(
          valueListenable: _blend,
          builder: (context, blend, _) => CustomPaint(
            painter: _OrthoToEquirectPainter(
              blend: blend,
              lambda: _lambda,
              phi: _phi,
              colorScheme: scheme,
              compact: false,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoOrthographic, '
          'geoEquirectangular, geoProjection, geoRawProjection, '
          'geoGraticule, geoPath) and flutter_d3_ease_port (easeCubicInOut, '
          'easeQuadIn).',
    );
  }
}

/// Records the straight lines of a path as segments for one
/// `drawRawPoints(PointMode.lines)` call, and into [path] for a fill when it
/// is given: a stroked path with joins costs far more to render on the web
/// than the same lines as segments with flat ends. The thin strokes of the
/// page are under 2.5 px wide, so the joints do not show.
final class _SegmentRecorder([final Path? path]) implements d3p.CanvasPath {
  final List<double> _xy = <double>[];
  double _x0 = 0;
  double _y0 = 0;
  double _x = 0;
  double _y = 0;
  bool _started = false;

  /// The recorded segments, four coordinates for each.
  Float32List get segments => Float32List.fromList(_xy);

  @override
  void moveTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    path?.moveTo(x, y);
    _x0 = _x = x;
    _y0 = _y = y;
    _started = true;
  }

  @override
  void lineTo(double x, double y) {
    if (!x.isFinite || !y.isFinite) return;
    if (!_started) {
      moveTo(x, y);
      return;
    }
    path?.lineTo(x, y);
    _xy
      ..add(_x)
      ..add(_y)
      ..add(x)
      ..add(y);
    _x = x;
    _y = y;
  }

  @override
  void closePath() {
    if (!_started) return;
    path?.close();
    if (_x != _x0 || _y != _y0) {
      _xy
        ..add(_x)
        ..add(_y)
        ..add(_x0)
        ..add(_y0);
    }
    _x = _x0;
    _y = _y0;
  }

  // The geometry of the page streams lines and rings only.

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) =>
      throw UnsupportedError('quadraticCurveTo');

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) => throw UnsupportedError('bezierCurveTo');

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) =>
      throw UnsupportedError('arcTo');

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) => throw UnsupportedError('arc');

  @override
  void rect(double x, double y, double w, double h) =>
      throw UnsupportedError('rect');
}

class _OrthoToEquirectPainter({
  required final double blend,
  required final double lambda,
  required final double phi,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail sphere outline is a
  /// hairline whose alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final proj = _blendedProjection(
      blend: blend,
      lambda: lambda,
      phi: phi,
      size: size,
      compact: compact,
    );
    final path = d3g.geoPath(proj);
    final dark = colorScheme.brightness == Brightness.dark;

    final oceanColor = dark ? const Color(0xFF13263E) : const Color(0xFFDBEAFE);
    final landColor = dark ? const Color(0xFF34D399) : const Color(0xFF2F855A);
    final graticuleColor = dark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFF64748B).withValues(alpha: 0.25);

    // The page draws its thin strokes as straight segments with flat ends,
    // one drawRawPoints call per path: a stroked path with joins costs far
    // more to render on the web. The projection morphs each frame, so the
    // segments come from the same projection pass as the fill paths.
    final sphere = compact ? null : _SegmentRecorder(Path());
    if (sphere != null) path.draw(_sphere, sphere);
    final spherePath = sphere?.path ?? path.toUiPath(_sphere);
    canvas.drawPath(spherePath, Paint()..color = oceanColor);
    // The thumbnail leaves out the sub-pixel graticule and coastline strokes:
    // faint separators that cost most of its raster time on a phone.
    if (!compact) {
      final graticule = _SegmentRecorder();
      path.draw(_graticule10, graticule);
      canvas.drawRawPoints(
        ui.PointMode.lines,
        graticule.segments,
        Paint()
          ..color = graticuleColor
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.75,
      );
    }

    final land = compact ? null : _SegmentRecorder(Path());
    if (land != null) path.draw(_worldLand, land);
    final landPath = land?.path ?? path.toUiPath(_worldLand);
    canvas.drawPath(
      landPath,
      Paint()..color = landColor.withValues(alpha: 0.86),
    );
    if (land != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        land.segments,
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.9,
      );
    }
    // The thumbnail outline is a hairline (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 1 logical px stroke.
    final spherePaint = Paint()
      ..color = colorScheme.onSurface.withValues(
        alpha: compact ? (0.45 * devicePixelRatio).clamp(0.0, 1.0) : 0.45,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.4;
    if (sphere != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        sphere.segments,
        spherePaint..strokeCap = StrokeCap.butt,
      );
    } else {
      canvas.drawPath(spherePath, spherePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrthoToEquirectPainter oldDelegate) =>
      blend != oldDelegate.blend ||
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
