// Original code, not ported from D3: World tour (@d3/world-tour).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:material_ui/material_ui.dart';

const double _rad = math.pi / 180;
const double _deg = 180 / math.pi;

typedef _Quat = (double, double, double, double);
typedef _Euler = (double, double, double);

/// Converts d3-geo Euler angles `(lambda, phi, gamma)` in degrees into a unit
/// versor matching `R_x(gamma) * R_y(-phi) * R_z(lambda)`.
_Quat _versorFromAngles(_Euler e) {
  final l = e.$1 * _rad * 0.5;
  final p = e.$2 * _rad * 0.5;
  final g = e.$3 * _rad * 0.5;
  final sl = math.sin(l);
  final cl = math.cos(l);
  final sp = math.sin(p);
  final cp = math.cos(p);
  final sg = math.sin(g);
  final cg = math.cos(g);
  return (
    cl * cp * cg + sl * sp * sg,
    cl * cp * sg - sl * sp * cg,
    -cl * sp * cg - sl * cp * sg,
    sl * cp * cg - cl * sp * sg,
  );
}

/// Converts a unit versor back into d3-geo Euler angles `(lambda, phi, gamma)`
/// in degrees.
_Euler _versorToAngles(_Quat q) {
  final (w, x, y, z) = q;
  return (
    math.atan2(2 * (w * z - x * y), 1 - 2 * (y * y + z * z)) * _deg,
    math.asin((-2 * (w * y + x * z)).clamp(-1.0, 1.0)) * _deg,
    math.atan2(2 * (w * x - y * z), 1 - 2 * (x * x + y * y)) * _deg,
  );
}

/// Spherical linear interpolation (slerp) between two unit versors.
_Quat _versorSlerp(_Quat a, _Quat b, double t) {
  final (aw, ax, ay, az) = a;
  var (bw, bx, by, bz) = b;
  var dot = aw * bw + ax * bx + ay * by + az * bz;
  if (dot < 0) {
    dot = -dot;
    bw = -bw;
    bx = -bx;
    by = -by;
    bz = -bz;
  }
  if (dot > 0.9995) {
    final w = aw + (bw - aw) * t;
    final x = ax + (bx - ax) * t;
    final y = ay + (by - ay) * t;
    final z = az + (bz - az) * t;
    final inv = 1 / math.sqrt(w * w + x * x + y * y + z * z);
    return (w * inv, x * inv, y * inv, z * inv);
  }
  final theta0 = math.acos(dot.clamp(-1.0, 1.0));
  final theta = theta0 * t;
  final sinTheta = math.sin(theta);
  final sinTheta0 = math.sin(theta0);
  final s0 = math.cos(theta) - dot * sinTheta / sinTheta0;
  final s1 = sinTheta / sinTheta0;
  return (
    s0 * aw + s1 * bw,
    s0 * ax + s1 * bx,
    s0 * ay + s1 * by,
    s0 * az + s1 * bz,
  );
}

final class const _TourStop({
  required final String name,
  required final String region,
  required final d3g.GeoPosition centroid,
  required final d3g.GeoPolygon highlight,
});

const List<_TourStop> _stops = <_TourStop>[
  _TourStop(
    name: 'Japan',
    region: 'East Asia',
    centroid: (138.2, 36.2),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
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
    ]),
  ),
  _TourStop(
    name: 'Brazil',
    region: 'South America',
    centroid: (-51.9, -14.2),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-73, -7),
        (-60, 4),
        (-50, 2),
        (-35, -6),
        (-38, -14),
        (-42, -23),
        (-53, -33),
        (-58, -26),
        (-65, -14),
        (-73, -7),
      ],
    ]),
  ),
  _TourStop(
    name: 'France',
    region: 'Western Europe',
    centroid: (2.2, 46.2),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-4.5, 48.0),
        (2.5, 51.0),
        (7.8, 48.8),
        (7.2, 43.7),
        (3.0, 42.4),
        (-1.8, 43.3),
        (-4.5, 48.0),
      ],
    ]),
  ),
  _TourStop(
    name: 'Egypt',
    region: 'North Africa',
    centroid: (30.8, 26.8),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (25.0, 31.6),
        (34.2, 31.3),
        (36.8, 22.0),
        (25.0, 22.0),
        (25.0, 31.6),
      ],
    ]),
  ),
  _TourStop(
    name: 'Australia',
    region: 'Oceania',
    centroid: (133.8, -25.3),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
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
    ]),
  ),
  _TourStop(
    name: 'Canada',
    region: 'North America',
    centroid: (-106.3, 56.1),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-141, 69),
        (-125, 70),
        (-95, 68),
        (-78, 62),
        (-64, 60),
        (-56, 52),
        (-64, 46),
        (-75, 45),
        (-83, 43),
        (-95, 49),
        (-123, 49),
        (-130, 54),
        (-141, 60),
        (-141, 69),
      ],
    ]),
  ),
  _TourStop(
    name: 'India',
    region: 'South Asia',
    centroid: (78.9, 20.6),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (70, 24),
        (76, 33),
        (88, 27),
        (94, 24),
        (87, 21),
        (80, 8),
        (73, 19),
        (70, 24),
      ],
    ]),
  ),
  _TourStop(
    name: 'South Africa',
    region: 'Southern Africa',
    centroid: (24.0, -29.0),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (16.5, -28.6),
        (22.0, -24.8),
        (31.5, -22.3),
        (32.9, -27.0),
        (28.0, -33.0),
        (18.0, -34.0),
        (16.5, -28.6),
      ],
    ]),
  ),
  _TourStop(
    name: 'Iceland',
    region: 'Northern Europe',
    centroid: (-19.0, 64.9),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-24.0, 65.5),
        (-16.0, 66.4),
        (-13.5, 65.0),
        (-19.0, 63.4),
        (-24.0, 64.0),
        (-24.0, 65.5),
      ],
    ]),
  ),
  _TourStop(
    name: 'Argentina',
    region: 'South America',
    centroid: (-64.0, -36.0),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-68, -22),
        (-56, -26),
        (-58, -38),
        (-65, -43),
        (-68, -55),
        (-73, -50),
        (-70, -34),
        (-68, -22),
      ],
    ]),
  ),
  _TourStop(
    name: 'New Zealand',
    region: 'Oceania',
    centroid: (172.5, -41.0),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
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
    ]),
  ),
  _TourStop(
    name: 'Mexico',
    region: 'North America',
    centroid: (-102.5, 23.6),
    highlight: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-117, 32.5),
        (-106, 31.8),
        (-97, 26),
        (-96, 19),
        (-88, 21),
        (-92, 15),
        (-105, 20),
        (-110, 24),
        (-117, 32.5),
      ],
    ]),
  ),
];

const d3g.GeoMultiPolygon _worldLand = d3g.GeoMultiPolygon(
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

final d3g.GeoMultiLineString _graticule10 = d3g.geoGraticule10();
const d3g.GeoSphere _sphere = d3g.GeoSphere();

d3g.GeoLineString _greatCircleArc(
  d3g.GeoPosition from,
  d3g.GeoPosition to,
  double progress,
) {
  final interp = d3g.geoInterpolate(from, to);
  const steps = 36;
  final count = math.max(2, (steps * progress.clamp(0.0, 1.0)).round());
  return d3g.GeoLineString(<d3g.GeoPosition>[
    for (var i = 0; i <= count; i++) interp((i / steps) * progress),
  ]);
}

/// Live miniature thumbnail for the World tour gallery card.
class const WorldTourThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WorldTourThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stop = _stops[1]; // Brazil
    final prev = _stops[0]; // Japan
    return CustomPaint(
      painter: _WorldTourPainter(
        rotation: (-stop.centroid.$1, -stop.centroid.$2, 0),
        activeStop: stop,
        prevStop: prev,
        flightProgress: 1,
        pulse: 0.4,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Animated orthographic World tour globe (`@d3/world-tour`).
class const WorldTourPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WorldTourPage].
  this;

  @override
  State<WorldTourPage> createState() => _WorldTourPageState();
}

final class const _TourFrame({
  required final _Euler rotation,
  required final double flightProgress,
  required final double pulse,
});

class _WorldTourPageState()
    extends State<WorldTourPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2600),
        )
        ..addListener(_onTick)
        ..addStatusListener(_onStatus);

  late final ValueNotifier<_TourFrame> _frame = ValueNotifier<_TourFrame>(
    _TourFrame(
      rotation: (-_stops[0].centroid.$1, -_stops[0].centroid.$2, 0),
      flightProgress: 1,
      pulse: 0,
    ),
  );

  int _index = 0;
  int _prevIndex = _stops.length - 1;
  bool _playing = true;
  late _Quat _qFrom = _versorFromAngles((
    -_stops[_prevIndex].centroid.$1,
    -_stops[_prevIndex].centroid.$2,
    0,
  ));
  late _Quat _qTo = _versorFromAngles((
    -_stops[0].centroid.$1,
    -_stops[0].centroid.$2,
    0,
  ));

  @override
  void initState() {
    super.initState();
    _flyTo(0, fromIndex: _stops.length - 1);
  }

  void _flyTo(int nextIndex, {int? fromIndex}) {
    final normalized =
        (nextIndex % _stops.length + _stops.length) % _stops.length;
    _prevIndex = fromIndex ?? _index;
    _index = normalized;
    _qFrom = _versorFromAngles(_frame.value.rotation);
    final c = _stops[_index].centroid;
    _qTo = _versorFromAngles((-c.$1, -c.$2, 0));
    _controller
      ..stop()
      ..value = 0
      ..forward();
    if (mounted) setState(() {});
  }

  void _onTick() {
    // First 62% of the cycle rotates via versor slerp; remaining 38% dwells
    // while pulsing the destination beacon.
    final v = _controller.value;
    final flightT = easeCubicInOut((v / 0.62).clamp(0.0, 1.0));
    final q = _versorSlerp(_qFrom, _qTo, flightT);
    final pulse = v > 0.55 ? ((v - 0.55) / 0.45) : 0.0;
    _frame.value = _TourFrame(
      rotation: _versorToAngles(q),
      flightProgress: flightT,
      pulse: pulse,
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _playing) {
      _flyTo(_index + 1);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      if (_controller.isCompleted) {
        _flyTo(_index + 1);
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stop = _stops[_index];

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: () => _flyTo(_index - 1),
            icon: const Icon(Icons.skip_previous, size: 18),
            label: const Text('Prev'),
          ),
          OutlinedButton.icon(
            onPressed: () => _flyTo(_index + 1),
            icon: const Icon(Icons.skip_next, size: 18),
            label: const Text('Next'),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${_index + 1} / ${_stops.length} · ${stop.name} '
              '(${stop.region})',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      readout: ValueListenableBuilder<_TourFrame>(
        valueListenable: _frame,
        builder: (context, frame, _) {
          final (lon, lat) = stop.centroid;
          return Text(
            'Destination: ${stop.name} '
            '(${lat.toStringAsFixed(1)}°, ${lon.toStringAsFixed(1)}°) · '
            'Globe λ = ${frame.rotation.$1.toStringAsFixed(1)}°, '
            'φ = ${frame.rotation.$2.toStringAsFixed(1)}°',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<_TourFrame>(
            valueListenable: _frame,
            builder: (context, frame, _) => CustomPaint(
              painter: _WorldTourPainter(
                rotation: frame.rotation,
                activeStop: stop,
                prevStop: _stops[_prevIndex],
                flightProgress: frame.flightProgress,
                pulse: frame.pulse,
                colorScheme: scheme,
                compact: false,
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 16,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stop.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      stop.region,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      notes:
          'Built with flutter_d3_geo_port (geoOrthographic, geoGraticule10, '
          'geoPath, geoInterpolate), flutter_d3_ease_port (easeCubicInOut), '
          'and unit-quaternion versor slerp for smooth great-circle rotation.',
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

class _WorldTourPainter({
  required final _Euler rotation,
  required final _TourStop activeStop,
  required final _TourStop prevStop,
  required final double flightProgress,
  required final double pulse,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 6.0 : 22.0;
    final w = math.max<double>(20, size.width - pad * 2);
    final h = math.max<double>(20, size.height - pad * 2);

    final proj = d3g.geoOrthographic()
      ..rotate = rotation
      ..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
    final path = d3g.geoPath(proj);
    final dark = colorScheme.brightness == Brightness.dark;

    final center = Offset(size.width * 0.5, size.height * 0.5);
    final r = proj.scale;
    // The orthographic sphere outline is the circle of radius `scale` at the
    // projection center: draw it as a circle, not as a resampled polygon.
    final (sx, sy) = proj.translate;
    final sphereCenter = Offset(sx, sy);
    canvas.drawCircle(
      sphereCenter,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.28),
          radius: 1.05,
          colors: dark
              ? const [Color(0xFF1E3A5F), Color(0xFF0B1628)]
              : const [Color(0xFFEFF6FF), Color(0xFFBFDBFE)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    // The thumbnail leaves out the thin graticule and land separators, which
    // are sub-pixel at card size. The page draws its thin strokes as straight
    // segments with flat ends, one drawRawPoints call per path: a stroked
    // path with joins costs far more to render on the web. The globe turns
    // each frame, so the segments come from the same projection pass as the
    // fill paths.
    if (!compact) {
      final graticule = _SegmentRecorder();
      path.draw(_graticule10, graticule);
      canvas.drawRawPoints(
        ui.PointMode.lines,
        graticule.segments,
        Paint()
          ..color = (dark ? Colors.white : const Color(0xFF64748B)).withValues(
            alpha: dark ? 0.14 : 0.24,
          )
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.75,
      );
    }

    final land = compact ? null : _SegmentRecorder(Path());
    if (land != null) path.draw(_worldLand, land);
    final landPath = land?.path ?? path.toUiPath(_worldLand);
    final landColor = dark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);
    canvas.drawPath(landPath, Paint()..color = landColor);
    if (land != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        land.segments,
        Paint()
          ..color = colorScheme.surface.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 0.8,
      );
    }

    // Highlight active country polygon.
    final activeColor = dark
        ? const Color(0xFFFB7185)
        : const Color(0xFFE11D48);
    final highlight = compact ? null : _SegmentRecorder(Path());
    if (highlight != null) path.draw(activeStop.highlight, highlight);
    final highlightPath =
        highlight?.path ?? path.toUiPath(activeStop.highlight);
    final highlightStroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.8 : 1.3;
    canvas.drawPath(highlightPath, Paint()..color = activeColor);
    if (highlight != null) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        highlight.segments,
        highlightStroke..strokeCap = StrokeCap.butt,
      );
    } else {
      canvas.drawPath(highlightPath, highlightStroke);
    }

    // Great-circle flight trail from previous stop to active stop.
    if (flightProgress > 0.02) {
      final arc = _greatCircleArc(
        prevStop.centroid,
        activeStop.centroid,
        flightProgress,
      );
      canvas.drawPath(
        path.toUiPath(arc),
        Paint()
          ..color = colorScheme.tertiary.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = compact ? 1.2 : 2.0,
      );
    }

    // Pulsing centroid beacon.
    final projectedCentroid = proj(activeStop.centroid);
    if (projectedCentroid != null) {
      final pt = Offset(projectedCentroid.$1, projectedCentroid.$2);
      if (pulse > 0) {
        final ringR = (compact ? 6.0 : 10.0) + pulse * (compact ? 8.0 : 20.0);
        canvas.drawCircle(
          pt,
          ringR,
          Paint()
            ..color = activeColor.withValues(alpha: (1 - pulse) * 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 1.2 : 2.0,
        );
      }
      canvas
        ..drawCircle(pt, compact ? 2.5 : 4.2, Paint()..color = Colors.white)
        ..drawCircle(pt, compact ? 1.6 : 2.7, Paint()..color = activeColor);
    }

    canvas.drawCircle(
      sphereCenter,
      r,
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.0 : 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _WorldTourPainter oldDelegate) =>
      rotation != oldDelegate.rotation ||
      activeStop != oldDelegate.activeStop ||
      prevStop != oldDelegate.prevStop ||
      flightProgress != oldDelegate.flightProgress ||
      pulse != oldDelegate.pulse ||
      colorScheme != oldDelegate.colorScheme;
}
