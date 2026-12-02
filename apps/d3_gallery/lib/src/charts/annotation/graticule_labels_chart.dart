// Original code, not ported from D3: Graticule labels, stereographic (@d3/graticule-labels-stereographic).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:material_ui/material_ui.dart';

/// Simplified world landmasses for spatial reference beneath the graticule.
const d3g.GeoMultiPolygon _stereoLand = d3g.GeoMultiPolygon(
  <List<List<d3g.GeoPosition>>>[
    // North America
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-168, 65),
        (-141, 70),
        (-110, 68),
        (-82, 66),
        (-64, 60),
        (-56, 52),
        (-67, 45),
        (-75, 38),
        (-81, 25),
        (-90, 29),
        (-97, 26),
        (-88, 21),
        (-83, 10),
        (-92, 15),
        (-105, 20),
        (-117, 33),
        (-124, 48),
        (-138, 59),
        (-160, 56),
        (-168, 65),
      ],
    ],
    // Greenland
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-44, 60),
        (-55, 70),
        (-68, 76),
        (-35, 83),
        (-18, 81),
        (-25, 70),
        (-44, 60),
      ],
    ],
    // South America
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-78, 9),
        (-62, 10),
        (-50, 2),
        (-35, -6),
        (-42, -23),
        (-58, -38),
        (-68, -55),
        (-74, -52),
        (-71, -30),
        (-81, -5),
        (-78, 9),
      ],
    ],
    // Africa
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-17, 15),
        (-6, 36),
        (10, 37),
        (33, 31),
        (43, 12),
        (51, 11),
        (40, -15),
        (28, -33),
        (18, -34),
        (12, -6),
        (2, 6),
        (-16, 11),
        (-17, 15),
      ],
    ],
    // Eurasia
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-9, 37),
        (-4, 48),
        (8, 54),
        (15, 68),
        (40, 67),
        (70, 73),
        (104, 77),
        (140, 73),
        (178, 66),
        (160, 56),
        (140, 53),
        (129, 35),
        (122, 31),
        (108, 16),
        (103, 2),
        (90, 22),
        (80, 8),
        (66, 25),
        (44, 13),
        (35, 29),
        (23, 38),
        (8, 44),
        (-9, 37),
      ],
    ],
    // Australia
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (114, -22),
        (131, -12),
        (142, -11),
        (153, -28),
        (150, -37),
        (135, -34),
        (115, -34),
        (114, -22),
      ],
    ],
    // Antarctica
    <List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-160, -74),
        (-80, -73),
        (-60, -64),
        (0, -70),
        (80, -67),
        (165, -72),
        (-160, -74),
      ],
    ],
  ],
);

const d3g.GeoSphere _sphere = d3g.GeoSphere();

enum _GeoPreset(final String label, final double lambda, final double phi) {
  atlantic('Atlantic', 20, -25),
  northPole('North Pole', 0, -90),
  pacific('Pacific', 165, -15),
  southPole('South Pole', 0, 90),
}

String _formatLon(int deg) {
  if (deg == 0) return '0°';
  if (deg.abs() == 180) return '180°';
  return deg < 0 ? '${-deg}°W' : '$deg°E';
}

String _formatLat(int deg) {
  if (deg == 0) return '0°';
  return deg < 0 ? '${-deg}°S' : '$deg°N';
}

/// Live miniature thumbnail for the Graticule labels gallery card.
class const GraticuleLabelsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [GraticuleLabelsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _GraticuleLabelsPainter(
        lambda: 20,
        phi: -35,
        step: 30,
        showLand: true,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Stereographic Graticule Labels chart
/// (`@d3/graticule-labels-stereographic`).
class const GraticuleLabelsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GraticuleLabelsPage].
  this;

  @override
  State<GraticuleLabelsPage> createState() => _GraticuleLabelsPageState();
}

class _GraticuleLabelsPageState() extends State<GraticuleLabelsPage> {
  double _lambda = 20;
  double _phi = -25;
  int _step = 30;
  bool _showLand = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'View',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final preset in _GeoPreset.values)
            ActionChip(
              label: Text(preset.label),
              onPressed: () => setState(() {
                _lambda = preset.lambda;
                _phi = preset.phi;
              }),
            ),
          const SizedBox(width: 6),
          for (final s in const [15, 30])
            ChoiceChip(
              label: Text('$s° grid'),
              selected: _step == s,
              onSelected: (_) => setState(() => _step = s),
            ),
          FilterChip(
            label: const Text('Land'),
            selected: _showLand,
            onSelected: (v) => setState(() => _showLand = v),
          ),
        ],
      ),
      readout: Text(
        'Drag to rotate stereographic globe · '
        'λ = ${_lambda.toStringAsFixed(1)}°, φ = ${_phi.toStringAsFixed(1)}° · '
        'Meridian & parallel degree labels align to local tangent',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _lambda = ((_lambda + details.delta.dx * 0.45 + 180) % 360) - 180;
            _phi = (_phi - details.delta.dy * 0.45).clamp(-90.0, 90.0);
          });
        },
        child: CustomPaint(
          painter: _GraticuleLabelsPainter(
            lambda: _lambda,
            phi: _phi,
            step: _step,
            showLand: _showLand,
            colorScheme: scheme,
            compact: false,
            devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_geo_port (geoStereographic, geoGraticule, '
          'geoDistance, geoPath, GeoPathUi.toUiPath).',
    );
  }
}

class _GraticuleLabelsPainter({
  required final double lambda,
  required final double phi,
  required final int step,
  required final bool showLand,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.max<double>(20, math.min(cx, cy) - (compact ? 6 : 16));

    // Stereographic with clipAngle 90° renders a conformal hemisphere disk.
    final projection = d3g.geoStereographic()
      ..clipAngle = 90
      ..rotate = (lambda, phi, 0)
      ..scale = radius
      ..translate = (cx, cy);

    final geoPath = d3g.geoPath(projection);
    final graticule = d3g.geoGraticule()
      ..stepMajor = (step.toDouble(), step.toDouble())
      ..stepMinor = (step.toDouble(), step.toDouble());

    final dark = colorScheme.brightness == Brightness.dark;
    final oceanColor = dark ? const Color(0xFF0F1D32) : const Color(0xFFEFF6FF);
    final landColor = dark ? const Color(0xFF2B4C3F) : const Color(0xFFCBD5E1);
    final gratColor = dark
        ? Colors.white.withValues(alpha: 0.24)
        : const Color(0xFF475569).withValues(alpha: 0.32);

    final diskClip = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: radius));

    canvas
      ..save()
      ..drawPath(diskClip, Paint()..color = oceanColor)
      ..clipPath(diskClip);

    if (showLand) {
      canvas.drawPath(
        geoPath.toUiPath(_stereoLand),
        Paint()..color = landColor,
      );
    }

    // The thumbnail strokes are hairlines (width 0, one device pixel), the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old logical width.
    canvas.drawPath(
      geoPath.toUiPath(graticule()),
      Paint()
        ..color = compact
            ? gratColor.withValues(
                alpha: (gratColor.a * 0.6 * devicePixelRatio).clamp(0.0, 1.0),
              )
            : gratColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0 : 0.9,
    );

    // Highlight Equator and Prime Meridian.
    final equator = d3g.GeoLineString([
      for (var lon = -180.0; lon <= 180.0; lon += 5) (lon, 0.0),
    ]);
    final prime = d3g.GeoLineString([
      for (var lat = -85.0; lat <= 85.0; lat += 5) (0.0, lat),
    ]);
    final highlightPaint = Paint()
      ..color = colorScheme.primary.withValues(
        alpha: compact ? (0.45 * 0.9 * devicePixelRatio).clamp(0.0, 1.0) : 0.55,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.3;
    canvas
      ..drawPath(geoPath.toUiPath(equator), highlightPaint)
      ..drawPath(geoPath.toUiPath(prime), highlightPaint);

    if (!compact) {
      final centerGeo = (-lambda, -phi);
      const maxAngularDist = math.pi * 0.46; // stay cleanly inside hemisphere

      void paintRotatedLabel(
        String text,
        d3g.GeoPosition p,
        d3g.GeoPosition pNext,
        Color color,
      ) {
        if (d3g.geoDistance(centerGeo, p) > maxAngularDist) return;
        final s0 = projection(p);
        final s1 = projection(pNext);
        if (s0 == null || s1 == null) return;
        final dx = s0.$1 - cx;
        final dy = s0.$2 - cy;
        if (dx * dx + dy * dy > (radius - 14) * (radius - 14)) return;

        var angle = math.atan2(s1.$2 - s0.$2, s1.$1 - s0.$1);
        if (angle > math.pi / 2) angle -= math.pi;
        if (angle < -math.pi / 2) angle += math.pi;

        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        canvas
          ..save()
          ..translate(s0.$1, s0.$2)
          ..rotate(angle)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: tp.width + 6,
                height: tp.height + 2,
              ),
              const Radius.circular(3),
            ),
            Paint()..color = oceanColor.withValues(alpha: 0.82),
          );
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }

      // Longitude labels along the equator (or mid-latitude when polar).
      final labelLat = phi.abs() > 55 ? (phi < 0 ? 60.0 : -60.0) : 0.0;
      for (var lon = -180; lon < 180; lon += step) {
        paintRotatedLabel(
          _formatLon(lon),
          (lon.toDouble(), labelLat),
          (lon.toDouble(), labelLat + 2.0),
          colorScheme.primary,
        );
      }

      // Latitude labels along a central visible meridian.
      final centralLon = (((-lambda) / step).round() * step).toDouble();
      for (var lat = -60; lat <= 60; lat += step) {
        if (lat == 0 && labelLat == 0) continue;
        paintRotatedLabel(
          _formatLat(lat),
          (centralLon, lat.toDouble()),
          (centralLon + 2.0, lat.toDouble()),
          colorScheme.onSurface,
        );
      }
    }

    canvas
      ..restore()
      ..drawPath(
        geoPath.toUiPath(_sphere),
        Paint()
          ..color = colorScheme.onSurface.withValues(
            alpha: compact ? (0.45 * devicePixelRatio).clamp(0.0, 1.0) : 0.45,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0 : 1.4,
      );
  }

  @override
  bool shouldRepaint(covariant _GraticuleLabelsPainter oldDelegate) =>
      lambda != oldDelegate.lambda ||
      phi != oldDelegate.phi ||
      step != oldDelegate.step ||
      showLand != oldDelegate.showLand ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
