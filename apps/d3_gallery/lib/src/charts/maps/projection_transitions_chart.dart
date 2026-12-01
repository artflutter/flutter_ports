// Original code, not ported from D3: Projection transitions (@d3/projection-transitions).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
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

final d3g.GeoMultiLineString _graticule10 = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

/// Safe raw Mercator clamping latitude to ±82° so morphs never diverge.
final d3g.GeoRawProjection _safeMercatorRaw = d3g.geoRawProjection((
  lambda,
  phi,
) {
  final p = phi.clamp(-1.43, 1.43);
  return d3g.geoMercatorRaw(lambda, p);
});

/// Safe raw Stereographic guarding the antipodal singularity.
final d3g.GeoRawProjection _safeStereographicRaw = d3g.geoRawProjection((
  lambda,
  phi,
) {
  final cy = math.cos(phi);
  final k = math.max<double>(0.12, 1 + math.cos(lambda) * cy);
  return (cy * math.sin(lambda) / k, math.sin(phi) / k);
});

enum _RawProjOption(
  final String label,
  final double normScale,
  final double? clipAngle,
) {
  naturalEarth1('Natural Earth', 0.365, null),
  equalEarth('Equal Earth', 0.368, null),
  mercator('Mercator', 0.318, null),
  orthographic('Orthographic', 0.88, 90),
  azimuthalEqualArea('Azimuthal Equal Area', 0.45, 179),
  stereographic('Stereographic', 0.48, 138),
  equirectangular('Equirectangular', 0.318, null),
}

extension on _RawProjOption {
  d3g.GeoRawProjection get raw => switch (this) {
    _RawProjOption.naturalEarth1 => d3g.geoNaturalEarth1Raw,
    _RawProjOption.equalEarth => d3g.geoEqualEarthRaw,
    _RawProjOption.mercator => _safeMercatorRaw,
    _RawProjOption.orthographic => d3g.geoOrthographicRaw,
    _RawProjOption.azimuthalEqualArea => d3g.geoAzimuthalEqualAreaRaw,
    _RawProjOption.stereographic => _safeStereographicRaw,
    _RawProjOption.equirectangular => d3g.geoEquirectangularRaw,
  };
}

d3g.GeoProjection _blendedProjection(
  _RawProjOption from,
  _RawProjOption to,
  double alpha,
  Size size, {
  required bool compact,
}) {
  final rawA = from.raw;
  final rawB = to.raw;
  final sA = from.normScale;
  final sB = to.normScale;
  final t = alpha.clamp(0.0, 1.0);
  final inv = 1 - t;

  final blendedRaw = d3g.geoRawProjection((lambda, phi) {
    final a = rawA(lambda, phi);
    final b = rawB(lambda, phi);
    return (inv * a.$1 * sA + t * b.$1 * sB, inv * a.$2 * sA + t * b.$2 * sB);
  });

  final pad = compact ? 8.0 : 24.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  // Normalized unit projections span roughly [-1, 1] in x and [-0.55..1] in y.
  final fitScale = math.min<double>(w * 0.47, h * 0.46);

  final proj = d3g.geoProjection(blendedRaw)
    ..scale = fitScale
    ..translate = (size.width * 0.5, size.height * 0.5)
    // A coarser resampling is invisible at thumbnail size.
    ..precision = compact ? 2 : 0.35;

  final clipA = from.clipAngle;
  final clipB = to.clipAngle;
  if (clipA != null || clipB != null) {
    final aDeg = clipA ?? 180.0;
    final bDeg = clipB ?? 180.0;
    final blendedClip = inv * aDeg + t * bDeg;
    if (blendedClip < 179.5) {
      proj.clipAngle = blendedClip;
    }
  }
  return proj;
}

/// The thumbnail sphere and land by size: the thumbnail blend is fixed, so
/// its six copies project the map once.
final Map<Size, (Path, Path)> _thumbnailPaths = <Size, (Path, Path)>{};

(Path, Path) _thumbnailSphereAndLand(
  _RawProjOption from,
  _RawProjOption to,
  double alpha,
  Size size,
) {
  final cached = _thumbnailPaths[size];
  if (cached != null) return cached;
  if (_thumbnailPaths.length > 8) _thumbnailPaths.clear();
  final geoPath = d3g.geoPath(
    _blendedProjection(from, to, alpha, size, compact: true),
  );
  return _thumbnailPaths[size] = (
    geoPath.toUiPath(_sphere),
    geoPath.toUiPath(_worldLand),
  );
}

/// Live miniature thumbnail for the Projection transitions gallery card.
class const ProjectionTransitionsThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [ProjectionTransitionsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ProjectionTransitionPainter(
        from: _RawProjOption.orthographic,
        to: _RawProjOption.naturalEarth1,
        alpha: 0.45,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive D3 map projection morphing (`@d3/projection-transitions`).
class const ProjectionTransitionsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ProjectionTransitionsPage].
  this;

  @override
  State<ProjectionTransitionsPage> createState() =>
      _ProjectionTransitionsPageState();
}

class _ProjectionTransitionsPageState()
    extends State<ProjectionTransitionsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2200),
        )
        ..addListener(_onTick)
        ..addStatusListener(_onStatus);

  final ValueNotifier<double> _alpha = ValueNotifier<double>(0);

  _RawProjOption _from = _RawProjOption.naturalEarth1;
  _RawProjOption _to = _RawProjOption.orthographic;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onTick() {
    _alpha.value = easeCubicInOut(_controller.value);
  }

  void _onStatus(AnimationStatus status) {
    if (!_playing || status != AnimationStatus.completed) return;
    const values = _RawProjOption.values;
    final nextIdx = (_to.index + 1) % values.length;
    setState(() {
      _from = _to;
      _to = values[nextIdx];
    });
    _alpha.value = 0;
    _controller
      ..value = 0
      ..forward();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      if (_controller.value >= 1) {
        _controller.value = 0;
      }
      _controller.forward();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _alpha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 16),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'From ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              DropdownButton<_RawProjOption>(
                value: _from,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final opt in _RawProjOption.values)
                    DropdownMenuItem(value: opt, child: Text(opt.label)),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _from = v);
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'To ',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              DropdownButton<_RawProjOption>(
                value: _to,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final opt in _RawProjOption.values)
                    DropdownMenuItem(value: opt, child: Text(opt.label)),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _to = v);
                },
              ),
            ],
          ),
          ValueListenableBuilder<double>(
            valueListenable: _alpha,
            builder: (context, t, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Blend',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: Slider(
                    value: t.clamp(0.0, 1.0),
                    onChanged: (v) {
                      if (_playing) {
                        setState(() => _playing = false);
                        _controller.stop();
                      }
                      _controller.value = v;
                      _alpha.value = v;
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<double>(
        valueListenable: _alpha,
        builder: (context, t, _) => Text(
          '${_from.label} → ${_to.label} · '
          'α = ${(t * 100).round()}% · '
          '${_playing ? 'Auto-cycling 7 projections' : 'Manual blend'}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      chart: ClipRect(
        child: ValueListenableBuilder<double>(
          valueListenable: _alpha,
          builder: (context, t, _) => CustomPaint(
            painter: _ProjectionTransitionPainter(
              from: _from,
              to: _to,
              alpha: t,
              colorScheme: scheme,
              compact: false,
            ),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoProjection, geoRawProjection, '
          'geoNaturalEarth1Raw, geoEqualEarthRaw, geoMercatorRaw, '
          'geoOrthographicRaw, geoAzimuthalEqualAreaRaw, '
          'geoStereographicRaw, geoEquirectangularRaw, geoGraticule10) and '
          'flutter_d3_ease_port (easeCubicInOut).',
    );
  }
}

class _ProjectionTransitionPainter({
  required final _RawProjOption from,
  required final _RawProjOption to,
  required final double alpha,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final Path spherePath;
    final Path landPath;
    Path? graticulePath;
    if (compact) {
      (spherePath, landPath) = _thumbnailSphereAndLand(from, to, alpha, size);
    } else {
      final geoPath = d3g.geoPath(
        _blendedProjection(from, to, alpha, size, compact: false),
      );
      spherePath = geoPath.toUiPath(_sphere);
      landPath = geoPath.toUiPath(_worldLand);
      graticulePath = geoPath.toUiPath(_graticule10);
    }
    final oceanColor = dark ? const Color(0xFF0F1D32) : const Color(0xFFE0F2FE);
    final landColor = dark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
    final gratColor = dark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFF64748B).withValues(alpha: 0.25);

    canvas
      ..save()
      ..clipPath(spherePath)
      ..drawPath(spherePath, Paint()..color = oceanColor);
    // The graticule and the coast outline are thin separators: a thumbnail
    // leaves them out.
    if (graticulePath != null) {
      canvas.drawPath(
        graticulePath,
        Paint()
          ..color = gratColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }

    canvas.drawPath(
      landPath,
      Paint()..color = landColor.withValues(alpha: dark ? 0.78 : 0.82),
    );
    if (!compact) {
      canvas.drawPath(
        landPath,
        Paint()
          ..color = colorScheme.surface.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }
    canvas
      ..restore()
      ..drawPath(
        spherePath,
        Paint()
          ..color = colorScheme.onSurface.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0.9 : 1.35,
      );
  }

  @override
  bool shouldRepaint(covariant _ProjectionTransitionPainter oldDelegate) =>
      from != oldDelegate.from ||
      to != oldDelegate.to ||
      alpha != oldDelegate.alpha ||
      colorScheme != oldDelegate.colorScheme;
}
