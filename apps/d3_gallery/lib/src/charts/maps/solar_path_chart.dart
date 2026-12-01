// Original code, not ported from D3: Polar stereographic solar path diagram (@d3/solar-path).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

const double _deg2rad = math.pi / 180.0;
const double _rad2deg = 180.0 / math.pi;

enum _SolarCity(final String label, final double latitude) {
  sanFrancisco('San Francisco', 37.8),
  london('London', 51.5),
  tokyo('Tokyo', 35.7),
  sydney('Sydney', -33.9),
  reykjavik('Reykjavik', 64.1),
  quito('Quito', 0),
}

/// Computes `(declinationRad, equationOfTimeMinutes)` for [dayOfYear].
(double, double) _solarDeclAndEot(double dayOfYear) {
  final gamma = 2.0 * math.pi / 365.0 * (dayOfYear - 1.0);
  final c1 = math.cos(gamma);
  final s1 = math.sin(gamma);
  final c2 = math.cos(2 * gamma);
  final s2 = math.sin(2 * gamma);
  final c3 = math.cos(3 * gamma);
  final s3 = math.sin(3 * gamma);
  final eot =
      229.18 *
      (0.000075 +
          0.001868 * c1 -
          0.032077 * s1 -
          0.014615 * c2 -
          0.040849 * s2);
  final decl =
      0.006918 -
      0.399912 * c1 +
      0.070257 * s1 -
      0.006758 * c2 +
      0.000907 * s2 -
      0.002697 * c3 +
      0.001480 * s3;
  return (decl, eot);
}

/// Computes solar `(azimuthDeg, altitudeDeg)` for observer [latDeg], solar
/// declination [declRad], and hour angle [hourAngleRad] (`0` at solar noon,
/// positive in afternoon / West).
(double, double) _solarAltAz(
  double latDeg,
  double declRad,
  double hourAngleRad,
) {
  final phi = latDeg * _deg2rad;
  final sinPhi = math.sin(phi);
  final cosPhi = math.cos(phi);
  final sinDecl = math.sin(declRad);
  final cosDecl = math.cos(declRad);
  final cosH = math.cos(hourAngleRad);
  final sinH = math.sin(hourAngleRad);

  final sinAlt = (sinPhi * sinDecl + cosPhi * cosDecl * cosH).clamp(-1.0, 1.0);
  final altDeg = math.asin(sinAlt) * _rad2deg;

  final east = -cosDecl * sinH;
  final north = cosPhi * sinDecl - sinPhi * cosDecl * cosH;
  final azDeg = (math.atan2(east, north) * _rad2deg + 360.0) % 360.0;
  return (azDeg, altDeg);
}

/// Converts sky `(azimuthDeg, altitudeDeg)` to `(lon, lat)` for a zenith-up
/// stereographic projection where North (`0°`) is up and East (`90°`) is right.
d3g.GeoPosition _skyToGeo(double azDeg, double altDeg) =>
    (180.0 - azDeg, altDeg);

/// Builds a zenith-centered polar stereographic projection fitted to [size].
(d3g.GeoProjection, Offset, double) _makeSkyProjection(
  Size size,
  bool compact,
) {
  final pad = compact ? 8.0 : 34.0;
  final radius = math.max<double>(
    16,
    math.min(size.width, size.height) / 2 - pad,
  );
  final cx = size.width / 2;
  final cy = size.height / 2;
  final proj = d3g.geoStereographic()
    ..rotate = (0, -90, 0)
    ..clipAngle = 90
    ..scale = radius
    ..translate = (cx, cy);
  return (proj, Offset(cx, cy), radius);
}

String _compassName(double azDeg) {
  const dirs = <String>[
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSW',
    'SW',
    'WSW',
    'W',
    'WNW',
    'NW',
    'NNW',
  ];
  return dirs[((azDeg + 11.25) ~/ 22.5) % 16];
}

/// Static miniature thumbnail for the Solar path gallery card.
class const SolarPathThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SolarPathThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SolarPathPainter(
        latitude: 37.8,
        showAnalemmas: true,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive polar stereographic solar path & analemma sky diagram
/// (`@d3/solar-path`).
class const SolarPathPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SolarPathPage].
  this;

  @override
  State<SolarPathPage> createState() => _SolarPathPageState();
}

class _SolarPathPageState() extends State<SolarPathPage> {
  double _latitude = 37.8;
  bool _showAnalemmas = true;
  final ValueNotifier<_SkyProbe?> _probe = ValueNotifier<_SkyProbe?>(null);

  @override
  void dispose() {
    _probe.dispose();
    super.dispose();
  }

  String _formatLat(double lat) =>
      '${lat.abs().toStringAsFixed(1)}°${lat >= 0 ? 'N' : 'S'}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final city in _SolarCity.values)
            ChoiceChip(
              label: Text(city.label),
              selected: (_latitude - city.latitude).abs() < 0.15,
              onSelected: (_) => setState(() => _latitude = city.latitude),
            ),
          FilterChip(
            label: const Text('Analemmas'),
            selected: _showAnalemmas,
            onSelected: (v) => setState(() => _showAnalemmas = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Latitude',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 136,
                child: Slider(
                  value: _latitude,
                  min: -66.5,
                  max: 66.5,
                  divisions: 266,
                  onChanged: (v) => setState(() => _latitude = v),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  _formatLat(_latitude),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<_SkyProbe?>(
        valueListenable: _probe,
        builder: (context, p, _) {
          if (p == null) {
            final summerNoon = (90.0 - (_latitude - 23.44).abs()).clamp(
              0.0,
              90.0,
            );
            final winterNoon = (90.0 - (_latitude + 23.44).abs()).clamp(
              0.0,
              90.0,
            );
            return Text(
              'Latitude ${_formatLat(_latitude)} · '
              'Jun noon ${summerNoon.toStringAsFixed(1)}° · '
              'Dec noon ${winterNoon.toStringAsFixed(1)}° · '
              'Hover sky dome for altitude & azimuth',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          return Text(
            'Altitude ${p.altitude.toStringAsFixed(1)}° · '
            'Azimuth ${p.azimuth.toStringAsFixed(1)}° '
            '(${_compassName(p.azimuth)}) · '
            'Latitude ${_formatLat(_latitude)}',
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
          final (proj, center, radius) = _makeSkyProjection(size, false);

          void inspect(Offset pos) {
            final dist = (pos - center).distance;
            if (dist > radius) {
              _probe.value = null;
              return;
            }
            final geo = proj.invert((pos.dx, pos.dy));
            if (geo == null || !geo.$1.isFinite || !geo.$2.isFinite) {
              _probe.value = null;
              return;
            }
            final az = (180.0 - geo.$1 + 360.0) % 360.0;
            final alt = geo.$2.clamp(0.0, 90.0);
            _probe.value = _SkyProbe(screen: pos, azimuth: az, altitude: alt);
          }

          return MouseRegion(
            onHover: (e) => inspect(e.localPosition),
            onExit: (_) => _probe.value = null,
            child: GestureDetector(
              onTapDown: (d) => inspect(d.localPosition),
              onPanUpdate: (d) => inspect(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SolarPathPainter(
                  latitude: _latitude,
                  showAnalemmas: _showAnalemmas,
                  colorScheme: scheme,
                  compact: false,
                ),
                foregroundPainter: _SolarProbePainter(
                  probe: _probe,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoStereographic zenith projection, '
          'geoCircle altitude rings, geoPath, invert) using solar declination '
          'and equation of time for solstice, equinox, monthly arcs, and '
          'hourly figure-8 analemmas.',
    );
  }
}

class const _SkyProbe({
  required final Offset screen,
  required final double azimuth,
  required final double altitude,
});

/// The projected sky paths of one size and latitude.
final class _SkyPaths({
  required final ui.Path rings,
  required final ui.Path spokes,
  required final List<ui.Path> monthly,
  required final ui.Path june,
  required final ui.Path equinox,
  required final ui.Path december,
  required final ui.Path analemmas,
  required final List<(Offset, String)> hourLabels,
});

ui.Path _dayArcPath(d3g.GeoPath path, double latitude, double declRad) {
  final coords = <d3g.GeoPosition>[];
  for (var h = -180.0; h <= 180.0; h += 3.0) {
    final (az, alt) = _solarAltAz(latitude, declRad, h * _deg2rad);
    coords.add(_skyToGeo(az, alt));
  }
  return path.toUiPath(d3g.GeoLineString(coords));
}

_SkyPaths _buildSkyPaths(
  Size size,
  double latitude, {
  required bool showAnalemmas,
  required bool compact,
}) {
  final (proj, _, _) = _makeSkyProjection(size, compact);
  final path = d3g.geoPath(proj);

  // Altitude rings (15°, 30°, 45°, 60°, 75°) via d3-geo geoCircle, and
  // azimuth spokes every 30°. A thumbnail has none: they are thin
  // separators there.
  final rings = ui.Path();
  final spokes = ui.Path();
  if (!compact) {
    for (final alt in const <double>[15, 30, 45, 60, 75]) {
      final circle = d3g.geoCircle(
        center: (0, 90),
        radius: 90 - alt,
        precision: 2,
      )();
      rings.addPath(path.toUiPath(circle), Offset.zero);
    }
    for (var az = 0.0; az < 360.0; az += 30.0) {
      final spoke = d3g.GeoLineString(<d3g.GeoPosition>[
        _skyToGeo(az, 0),
        _skyToGeo(az, 89.9),
      ]);
      spokes.addPath(path.toUiPath(spoke), Offset.zero);
    }
  }

  // Intermediate monthly sun-path arcs (21st of each month). Two arcs of
  // the page can nearly coincide, so each keeps its own draw there; a
  // thumbnail merges them into one path.
  const monthlyDays = <int>[21, 52, 111, 141, 202, 233, 294, 325];
  final monthly = <ui.Path>[];
  final mergedMonthly = ui.Path();
  for (final day in monthlyDays) {
    final (decl, _) = _solarDeclAndEot(day.toDouble());
    final arc = _dayArcPath(path, latitude, decl);
    if (compact) {
      mergedMonthly.addPath(arc, Offset.zero);
    } else {
      monthly.add(arc);
    }
  }
  if (compact) monthly.add(mergedMonthly);

  // Hourly figure-8 solar analemma loops, one path: the loops of two hours
  // never overlap.
  final analemmas = ui.Path();
  final hourLabels = <(Offset, String)>[];
  if (showAnalemmas) {
    for (var hour = 0; hour < 24; hour++) {
      final coords = <d3g.GeoPosition>[];
      var anyAbove = false;
      for (var day = 1; day <= 366; day += 5) {
        final (decl, eot) = _solarDeclAndEot(day.toDouble());
        final hRad = ((hour - 12.0) * 15.0 + eot / 4.0) * _deg2rad;
        final (az, alt) = _solarAltAz(latitude, decl, hRad);
        if (alt > -1) anyAbove = true;
        coords.add(_skyToGeo(az, alt));
      }
      if (!anyAbove) continue;
      // Close the loop smoothly back to day 1.
      coords.add(coords.first);
      analemmas.addPath(path.toUiPath(d3g.GeoLineString(coords)), Offset.zero);

      // Hour label at equinox solar position when above horizon.
      if (!compact && hour.isEven) {
        final (azEq, altEq) = _solarAltAz(
          latitude,
          0,
          (hour - 12.0) * 15.0 * _deg2rad,
        );
        if (altEq > 4) {
          final pt = proj(_skyToGeo(azEq, altEq));
          if (pt != null) hourLabels.add((Offset(pt.$1, pt.$2), '${hour}h'));
        }
      }
    }
  }

  return _SkyPaths(
    rings: rings,
    spokes: spokes,
    monthly: monthly,
    june: _dayArcPath(path, latitude, 23.4393 * _deg2rad),
    equinox: _dayArcPath(path, latitude, 0),
    december: _dayArcPath(path, latitude, -23.4393 * _deg2rad),
    analemmas: analemmas,
    hourLabels: hourLabels,
  );
}

/// The thumbnail paths by size: the thumbnail latitude is fixed, so its six
/// copies compute the sky once.
final Map<Size, _SkyPaths> _thumbnailPaths = <Size, _SkyPaths>{};

class _SolarPathPainter({
  required final double latitude,
  required final bool showAnalemmas,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final (proj, center, radius) = _makeSkyProjection(size, compact);
    final dark = colorScheme.brightness == Brightness.dark;
    final _SkyPaths sky;
    if (compact) {
      final cached = _thumbnailPaths[size];
      if (cached != null) {
        sky = cached;
      } else {
        if (_thumbnailPaths.length > 8) _thumbnailPaths.clear();
        sky = _thumbnailPaths[size] = _buildSkyPaths(
          size,
          latitude,
          showAnalemmas: showAnalemmas,
          compact: true,
        );
      }
    } else {
      sky = _buildSkyPaths(
        size,
        latitude,
        showAnalemmas: showAnalemmas,
        compact: false,
      );
    }

    final horizonClip = ui.Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    // Sky dome background.
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            dark
                ? const <Color>[Color(0xFF132238), Color(0xFF0A1220)]
                : const <Color>[Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
          ),
      )
      ..save()
      ..clipPath(horizonClip);

    if (!compact) {
      final gridPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..color = (dark ? Colors.white : const Color(0xFF334155)).withValues(
          alpha: dark ? 0.14 : 0.18,
        );
      canvas
        ..drawPath(sky.rings, gridPaint)
        ..drawPath(sky.spokes, gridPaint);
    }

    final monthlyPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.65 : 0.9
      ..color = (dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706))
          .withValues(alpha: 0.3);
    for (final arc in sky.monthly) {
      canvas.drawPath(arc, monthlyPaint);
    }

    // Highlighted Solstice and Equinox arcs.
    final junColor = dark ? const Color(0xFFFACC15) : const Color(0xFFD97706);
    final eqColor = dark ? const Color(0xFFFB923C) : const Color(0xFFEA580C);
    final decColor = dark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);

    canvas
      ..drawPath(
        sky.june,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.5 : 2.3
          ..color = junColor,
      )
      ..drawPath(
        sky.equinox,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.2 : 1.85
          ..color = eqColor,
      )
      ..drawPath(
        sky.december,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.5 : 2.3
          ..color = decColor,
      );

    // Hourly figure-8 solar analemma loops.
    if (showAnalemmas) {
      canvas.drawPath(
        sky.analemmas,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0.65 : 1.05
          ..color = (dark ? const Color(0xFFE2E8F0) : const Color(0xFF334155))
              .withValues(alpha: compact ? 0.45 : 0.62),
      );
      for (final (pos, label) in sky.hourLabels) {
        _paintSmallText(
          canvas,
          label,
          pos,
          dark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
          9.5,
        );
      }
    }

    canvas
      ..restore()
      // Outer horizon ring.
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.0 : 1.6
          ..color = colorScheme.onSurface.withValues(alpha: 0.65),
      );

    // Cardinal labels (N / E / S / W) & altitude degree markers.
    if (!compact) {
      for (final (label, angleRad) in const <(String, double)>[
        ('N', -math.pi / 2),
        ('E', 0.0),
        ('S', math.pi / 2),
        ('W', math.pi),
      ]) {
        final pos = Offset(
          center.dx + math.cos(angleRad) * (radius + 15),
          center.dy + math.sin(angleRad) * (radius + 15),
        );
        _paintSmallText(
          canvas,
          label,
          pos,
          colorScheme.onSurface,
          12,
          bold: true,
        );
      }
      for (final alt in const <int>[30, 60]) {
        final pt = proj(_skyToGeo(45, alt.toDouble()));
        if (pt != null) {
          _paintSmallText(
            canvas,
            '$alt°',
            Offset(pt.$1, pt.$2),
            colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
            9.5,
          );
        }
      }
      _paintArcLegend(canvas, size, junColor, eqColor, decColor);
    }
  }

  void _paintSmallText(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    double fontSize, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          fontFamily: 'monospace',
          color: color,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  void _paintArcLegend(
    Canvas canvas,
    Size size,
    Color junColor,
    Color eqColor,
    Color decColor,
  ) {
    if (size.width < 320) return;
    final items = <(String, Color)>[
      ('Jun Solstice', junColor),
      ('Equinox', eqColor),
      ('Dec Solstice', decColor),
    ];
    var y = 14.0;
    for (final (label, col) in items) {
      canvas.drawLine(
        Offset(16, y + 6),
        Offset(32, y + 6),
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = col,
      );
      TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 10.5,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(38, y));
      y += 16;
    }
  }

  @override
  bool shouldRepaint(covariant _SolarPathPainter oldDelegate) =>
      latitude != oldDelegate.latitude ||
      showAnalemmas != oldDelegate.showAnalemmas ||
      colorScheme != oldDelegate.colorScheme;
}

/// The hover crosshair and altitude circle over the sky dome: a pointer
/// move repaints it alone.
class _SolarProbePainter({
  required final ValueNotifier<_SkyProbe?> probe,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: probe);

  @override
  void paint(Canvas canvas, Size size) {
    final p = probe.value;
    if (p == null) return;
    final (proj, center, radius) = _makeSkyProjection(size, false);
    final altCircle = d3g.geoCircle(
      center: (0, 90),
      radius: 90 - p.altitude,
      precision: 2,
    )();
    canvas
      ..save()
      ..clipPath(
        ui.Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      )
      ..drawPath(
        d3g.geoPath(proj).toUiPath(altCircle),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = colorScheme.primary.withValues(alpha: 0.55),
      )
      ..drawLine(
        center,
        p.screen,
        Paint()
          ..strokeWidth = 1.0
          ..color = colorScheme.primary.withValues(alpha: 0.5),
      )
      ..drawCircle(p.screen, 4.5, Paint()..color = colorScheme.primary)
      ..drawCircle(
        p.screen,
        4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colorScheme.onPrimary,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _SolarProbePainter oldDelegate) =>
      probe != oldDelegate.probe || colorScheme != oldDelegate.colorScheme;
}
