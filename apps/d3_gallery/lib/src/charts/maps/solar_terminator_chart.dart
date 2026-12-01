// Original code, not ported from D3: Solar terminator day/night map (@d3/solar-terminator).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

class const _SolarPosition({
  required final double subsolarLon,
  required final double subsolarLat,
  required final double declinationDeg,
  required final double equationOfTimeMin,
});

double _wrapLon(double lon) {
  var x = lon % 360.0;
  if (x > 180.0) x -= 360.0;
  if (x < -180.0) x += 360.0;
  return x;
}

/// Computes the subsolar longitude/latitude, declination, and equation of time
/// for a given [dayOfYear] (`1..365`) and [utcHour] (`0..24`) using Spencer's
/// (1971) astronomical Fourier series.
_SolarPosition _computeSolarPosition(int dayOfYear, double utcHour) {
  final gamma = 2.0 * math.pi / 365.0 * (dayOfYear - 1 + (utcHour - 12.0) / 24);
  final cos1 = math.cos(gamma);
  final sin1 = math.sin(gamma);
  final cos2 = math.cos(2 * gamma);
  final sin2 = math.sin(2 * gamma);
  final cos3 = math.cos(3 * gamma);
  final sin3 = math.sin(3 * gamma);

  final eot =
      229.18 *
      (0.000075 +
          0.001868 * cos1 -
          0.032077 * sin1 -
          0.014615 * cos2 -
          0.040849 * sin2);

  final declRad =
      0.006918 -
      0.399912 * cos1 +
      0.070257 * sin1 -
      0.006758 * cos2 +
      0.000907 * sin2 -
      0.002697 * cos3 +
      0.001480 * sin3;

  final declDeg = declRad * 180.0 / math.pi;
  final subLon = _wrapLon((12.0 - utcHour) * 15.0 - eot / 4.0);

  return _SolarPosition(
    subsolarLon: subLon,
    subsolarLat: declDeg,
    declinationDeg: declDeg,
    equationOfTimeMin: eot,
  );
}

String _formatDayOfYear(int dayOfYear) {
  const monthDays = <int>[31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  const monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  var rem = dayOfYear.clamp(1, 365);
  for (var m = 0; m < 12; m++) {
    if (rem <= monthDays[m]) {
      return '${monthNames[m]} $rem';
    }
    rem -= monthDays[m];
  }
  return 'Dec 31';
}

String _formatUtcHour(double hour) {
  final totalMin = (hour * 60).round() % (24 * 60);
  final h = totalMin ~/ 60;
  final m = totalMin % 60;
  final hh = h.toString().padLeft(2, '0');
  final mm = m.toString().padLeft(2, '0');
  return '$hh:$mm UTC';
}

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

const d3g.GeoSphere _sphere = d3g.GeoSphere();
final d3g.GeoMultiLineString _graticule = (d3g.geoGraticule()
  ..stepMinor = (15, 15))();

d3g.GeoLineString _parallelLine(double lat) =>
    d3g.GeoLineString(<d3g.GeoPosition>[
      for (var lon = -180.0; lon <= 180.0; lon += 6.0) (lon, lat),
    ]);

final d3g.GeoLineString _tropicCancer = _parallelLine(23.4393);
final d3g.GeoLineString _tropicCapricorn = _parallelLine(-23.4393);
final d3g.GeoLineString _equatorLine = _parallelLine(0);

enum _TerminatorProj(final String label) {
  naturalEarth('Natural Earth'),
  equirectangular('Equirectangular'),
}

enum _SeasonPreset(final String label, final int dayOfYear) {
  marEquinox('Mar Equinox', 80),
  junSolstice('Jun Solstice', 172),
  sepEquinox('Sep Equinox', 266),
  decSolstice('Dec Solstice', 355),
}

d3g.GeoProjection _makeTerminatorProjection(
  _TerminatorProj mode,
  Size size,
  bool compact,
) {
  final pad = compact ? 6.0 : 20.0;
  final w = math.max<double>(20, size.width - pad * 2);
  final h = math.max<double>(20, size.height - pad * 2);
  return switch (mode) {
    _TerminatorProj.naturalEarth => d3g.geoNaturalEarth1(),
    _TerminatorProj.equirectangular => d3g.geoEquirectangular(),
  }..fitExtent(((pad, pad), (pad + w, pad + h)), _sphere);
}

/// Static miniature thumbnail for the Solar terminator gallery card.
class const SolarTerminatorThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SolarTerminatorThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SolarTerminatorPainter(
        mode: _TerminatorProj.naturalEarth,
        dayOfYear: 172,
        utcHour: 15.5,
        showTwilight: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Solar terminator day/night hemisphere map
/// (`@d3/solar-terminator`).
class const SolarTerminatorPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SolarTerminatorPage].
  this;

  @override
  State<SolarTerminatorPage> createState() => _SolarTerminatorPageState();
}

class _SolarTerminatorPageState() extends State<SolarTerminatorPage> {
  _TerminatorProj _mode = _TerminatorProj.naturalEarth;
  int _dayOfYear = 172; // June Solstice
  double _utcHour = 15.5;
  bool _showTwilight = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final solar = _computeSolarPosition(_dayOfYear, _utcHour);

    final latStr =
        '${solar.subsolarLat.abs().toStringAsFixed(1)}°'
        '${solar.subsolarLat >= 0 ? 'N' : 'S'}';
    final lonStr =
        '${solar.subsolarLon.abs().toStringAsFixed(1)}°'
        '${solar.subsolarLon >= 0 ? 'E' : 'W'}';
    final eotSign = solar.equationOfTimeMin >= 0 ? '+' : '';

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final m in _TerminatorProj.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() => _mode = m),
            ),
          for (final s in _SeasonPreset.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _dayOfYear == s.dayOfYear,
              onSelected: (_) => setState(() => _dayOfYear = s.dayOfYear),
            ),
          FilterChip(
            label: const Text('Twilight bands'),
            selected: _showTwilight,
            onSelected: (v) => setState(() => _showTwilight = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'UTC',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _utcHour,
                  max: 24,
                  divisions: 96,
                  onChanged: (v) => setState(() => _utcHour = v),
                ),
              ),
              SizedBox(
                width: 68,
                child: Text(
                  _formatUtcHour(_utcHour),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Date',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _dayOfYear.toDouble(),
                  min: 1,
                  max: 365,
                  divisions: 364,
                  onChanged: (v) => setState(() => _dayOfYear = v.round()),
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  _formatDayOfYear(_dayOfYear),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: Text(
        '${_formatDayOfYear(_dayOfYear)} · ${_formatUtcHour(_utcHour)} · '
        'Subsolar $latStr, $lonStr · '
        'δ = ${solar.declinationDeg >= 0 ? '+' : ''}'
        '${solar.declinationDeg.toStringAsFixed(1)}° · '
        'EoT = $eotSign${solar.equationOfTimeMin.toStringAsFixed(1)} min',
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          color: scheme.onSurface,
        ),
      ),
      chart: CustomPaint(
        painter: _SolarTerminatorPainter(
          mode: _mode,
          dayOfYear: _dayOfYear,
          utcHour: _utcHour,
          showTwilight: _showTwilight,
          colorScheme: scheme,
          compact: false,
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoCircle 90°/84°/78°/72° antipodal '
          'hemispheres, geoNaturalEarth1, geoEquirectangular, geoGraticule, '
          'geoPath) using Spencer’s solar declination and equation of time.',
    );
  }
}

/// The projected paths of one solar terminator frame.
final class _TerminatorGeometry({
  required final Path sphere,
  required final Path? graticule,
  required final List<Path>? references,
  required final Path land,
  required final Path night90,
  required final List<Path>? twilightBands,
  required final Offset? sun,
});

_TerminatorGeometry _buildTerminatorGeometry(
  _TerminatorProj mode,
  Size size, {
  required int dayOfYear,
  required double utcHour,
  required bool showTwilight,
  required bool compact,
}) {
  final proj = _makeTerminatorProjection(mode, size, compact);
  // The thumbnail resamples coarser: fewer path points, no visible change.
  if (compact) proj.precision = 1;
  final path = d3g.geoPath(proj);

  final solar = _computeSolarPosition(dayOfYear, utcHour);
  final antipode = (_wrapLon(solar.subsolarLon + 180.0), -solar.subsolarLat);
  final circlePrecision = compact ? 3.0 : 1.5;
  final nightCircle90 = d3g.geoCircle(
    center: antipode,
    precision: circlePrecision,
  )();
  final night90 = path.toUiPath(nightCircle90);
  final sunScreen = proj((solar.subsolarLon, solar.subsolarLat));

  return _TerminatorGeometry(
    sphere: path.toUiPath(_sphere),
    // The thumbnail drops the faint sub-pixel graticule.
    graticule: compact ? null : path.toUiPath(_graticule),
    references: compact
        ? null
        : <Path>[
            path.toUiPath(_equatorLine),
            path.toUiPath(_tropicCancer),
            path.toUiPath(_tropicCapricorn),
          ],
    land: path.toUiPath(_worldLand),
    night90: night90,
    twilightBands: showTwilight
        ? <Path>[
            night90,
            for (final radius in const <double>[84, 78, 72])
              path.toUiPath(
                d3g.geoCircle(
                  center: antipode,
                  radius: radius,
                  precision: circlePrecision,
                )(),
              ),
          ]
        : null,
    sun: sunScreen == null ? null : Offset(sunScreen.$1, sunScreen.$2),
  );
}

class _SolarTerminatorPainter({
  required final _TerminatorProj mode,
  required final int dayOfYear,
  required final double utcHour,
  required final bool showTwilight,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  static Size? _compactSize;
  static _TerminatorGeometry? _compactGeometry;

  _TerminatorGeometry _geometry(Size size) {
    _TerminatorGeometry build() => _buildTerminatorGeometry(
      mode,
      size,
      dayOfYear: dayOfYear,
      utcHour: utcHour,
      showTwilight: showTwilight,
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
    final geometry = _geometry(size);
    final spherePath = geometry.sphere;
    final dark = colorScheme.brightness == Brightness.dark;

    final dayOcean = dark ? const Color(0xFF1D4D74) : const Color(0xFFDBEAFE);
    final dayLand = dark ? const Color(0xFF2F6B55) : const Color(0xFFA7F3D0);
    final landStroke = dark
        ? const Color(0xFF6EE7B7).withValues(alpha: 0.45)
        : const Color(0xFF047857).withValues(alpha: 0.45);

    // The projection already clips each geometry to the sphere; the thumbnail
    // skips the path clip, which only trims sub-pixel stroke overhangs.
    if (!compact) {
      canvas
        ..save()
        ..clipPath(spherePath);
    }
    canvas.drawPath(spherePath, Paint()..color = dayOcean);
    if (geometry.graticule case final graticule?) {
      canvas.drawPath(
        graticule,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = (dark ? Colors.white : const Color(0xFF334155)).withValues(
            alpha: 0.14,
          ),
      );
    }

    // Equator and Tropics reference parallels.
    if (geometry.references case [
      final equator,
      final cancer,
      final capricorn,
    ]) {
      final refPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..color = (dark ? Colors.amberAccent : const Color(0xFFB45309))
            .withValues(alpha: 0.35);
      canvas
        ..drawPath(equator, refPaint)
        ..drawPath(
          cancer,
          refPaint..color = refPaint.color.withValues(alpha: 0.25),
        )
        ..drawPath(capricorn, refPaint);
    }

    canvas.drawPath(geometry.land, Paint()..color = dayLand);
    // The thumbnail drops the faint sub-pixel coastline.
    if (!compact) {
      canvas.drawPath(
        geometry.land,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..color = landStroke,
      );
    }

    // Night hemisphere and concentric twilight bands around the antipode.
    if (geometry.twilightBands case final bands?) {
      const alphas = <double>[
        0.24, // Civil twilight (0° to -6°)
        0.20, // Nautical twilight (-6° to -12°)
        0.18, // Astronomical twilight (-12° to -18°)
        0.22, // Full astronomical night (< -18°)
      ];
      for (var i = 0; i < bands.length; i++) {
        canvas.drawPath(
          bands[i],
          Paint()..color = const Color(0xFF07122B).withValues(alpha: alphas[i]),
        );
      }
    } else {
      canvas.drawPath(
        geometry.night90,
        Paint()..color = const Color(0xFF07122B).withValues(alpha: 0.62),
      );
    }

    // Crisp terminator sunset/sunrise line.
    canvas.drawPath(
      geometry.night90,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.9 : 1.45
        ..color = const Color(0xFFF59E0B).withValues(alpha: 0.78),
    );

    // Golden subsolar point marker.
    if (geometry.sun case final sunOffset?) {
      final r = compact ? 4.5 : 8.5;
      canvas
        ..drawCircle(
          sunOffset,
          r * 2.5,
          Paint()
            ..shader = ui.Gradient.radial(sunOffset, r * 2.5, <Color>[
              const Color(0xFFFDE047).withValues(alpha: 0.65),
              const Color(0xFFF59E0B).withValues(alpha: 0),
            ]),
        )
        ..drawCircle(sunOffset, r, Paint()..color = const Color(0xFFFACC15))
        ..drawCircle(
          sunOffset,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = compact ? 0.9 : 1.5
            ..color = const Color(0xFFFEF9C3),
        );
    }

    if (!compact) canvas.restore();
    canvas.drawPath(
      spherePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.9 : 1.35
        ..color = colorScheme.onSurface.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _SolarTerminatorPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      dayOfYear != oldDelegate.dayOfYear ||
      utcHour != oldDelegate.utcHour ||
      showTwilight != oldDelegate.showTwilight ||
      colorScheme != oldDelegate.colorScheme;
}
