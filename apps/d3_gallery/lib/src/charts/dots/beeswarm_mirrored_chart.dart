// Original code, not ported from D3: Mirrored beeswarm example (@d3/beeswarm-mirrored/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _CarOrigin(final String label) {
  usa('USA'),
  europe('Europe'),
  japan('Japan'),
}

final class const _CarWeight({
  required final String name,
  required final double weight,
  required final double mpg,
  required final _CarOrigin origin,
});

final class const _MirroredDot({
  required final int index,
  required final double x,
  required final double y,
});

/// Classic automobile weight dataset (matching Observable's `cars-2.csv` used
/// in `@d3/beeswarm-mirrored/2`).
const List<_CarWeight> _cars = <_CarWeight>[
  _CarWeight(
    name: 'Datsun 1200',
    weight: 1613,
    mpg: 35,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Honda Civic 1200',
    weight: 1649,
    mpg: 31,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Toyota Starlet',
    weight: 1755,
    mpg: 39.1,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Honda Civic CVCC',
    weight: 1760,
    mpg: 36.1,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Subaru Hatchback',
    weight: 1773,
    mpg: 31,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Honda Civic 1500',
    weight: 1795,
    mpg: 33,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Renault LeCar',
    weight: 1800,
    mpg: 36.1,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Volkswagen Rabbit',
    weight: 1825,
    mpg: 29.5,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Renault 5 GTL',
    weight: 1834,
    mpg: 36,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Volkswagen Beetle',
    weight: 1835,
    mpg: 26,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Mazda GLC',
    weight: 1845,
    mpg: 46.6,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Honda Civic GL',
    weight: 1850,
    mpg: 44.6,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Fiat 128',
    weight: 1867,
    mpg: 29,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Dodge Colt',
    weight: 1915,
    mpg: 35.7,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Volkswagen Dasher',
    weight: 1925,
    mpg: 31.9,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'VW Rabbit Diesel',
    weight: 1937,
    mpg: 43.1,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Fiat Strada',
    weight: 1945,
    mpg: 37.3,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Toyota Tercel',
    weight: 1950,
    mpg: 37.7,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Datsun 210',
    weight: 1965,
    mpg: 37,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Toyota Corolla 1200',
    weight: 1975,
    mpg: 34.1,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Mazda 323',
    weight: 1985,
    mpg: 34.1,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Ford Fiesta',
    weight: 1990,
    mpg: 36.1,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Plymouth Champ',
    weight: 2019,
    mpg: 37.2,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Datsun B210',
    weight: 2045,
    mpg: 32,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Chevrolet Chevette',
    weight: 2051,
    mpg: 30.5,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Subaru DL',
    weight: 2070,
    mpg: 33.8,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'VW Scirocco',
    weight: 2085,
    mpg: 31.5,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Ford Escort 4W',
    weight: 2108,
    mpg: 34.4,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Datsun 510',
    weight: 2130,
    mpg: 27,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Toyota Corolla',
    weight: 2155,
    mpg: 30,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Plymouth Horizon',
    weight: 2160,
    mpg: 34.2,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Renault 12TL',
    weight: 2189,
    mpg: 26,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'VW Jetta',
    weight: 2190,
    mpg: 33,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Honda Accord',
    weight: 2205,
    mpg: 32,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'BMW 2002',
    weight: 2234,
    mpg: 26,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Toyota Corona',
    weight: 2265,
    mpg: 27.5,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(name: 'Ford Pinto', weight: 2278, mpg: 26, origin: _CarOrigin.usa),
  _CarWeight(
    name: 'Datsun 710',
    weight: 2300,
    mpg: 24,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Mazda 626',
    weight: 2320,
    mpg: 31.3,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Honda Prelude',
    weight: 2370,
    mpg: 33.7,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Chevrolet Vega',
    weight: 2408,
    mpg: 21,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Mazda RX-7 GS',
    weight: 2420,
    mpg: 23.7,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Audi 100LS',
    weight: 2430,
    mpg: 24,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Toyota Celica GT',
    weight: 2464,
    mpg: 28,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Dodge Omni',
    weight: 2490,
    mpg: 30.9,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Saab 99E',
    weight: 2515,
    mpg: 25,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Mercury Capri',
    weight: 2542,
    mpg: 25,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'AMC Gremlin',
    weight: 2587,
    mpg: 21,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Pontiac Sunbird',
    weight: 2615,
    mpg: 24.5,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Ford Mustang II',
    weight: 2639,
    mpg: 23,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Citation',
    weight: 2670,
    mpg: 28,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'BMW 320i',
    weight: 2694,
    mpg: 21.5,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Toyota Cressida',
    weight: 2720,
    mpg: 25.4,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Peugeot 504',
    weight: 2755,
    mpg: 25,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Datsun 280-ZX',
    weight: 2790,
    mpg: 32.7,
    origin: _CarOrigin.japan,
  ),
  _CarWeight(
    name: 'Ford Fairmont',
    weight: 2835,
    mpg: 26.4,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Audi 5000',
    weight: 2875,
    mpg: 20.3,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Buick Skylark',
    weight: 2904,
    mpg: 23,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Volvo 244DL',
    weight: 2930,
    mpg: 22,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Pontiac Phoenix',
    weight: 2965,
    mpg: 27,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Ford Maverick',
    weight: 3012,
    mpg: 24,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Nova',
    weight: 3050,
    mpg: 18,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Volvo 264GL',
    weight: 3140,
    mpg: 17,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Mercedes-Benz 240D',
    weight: 3190,
    mpg: 30,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Dodge Aspen',
    weight: 3221,
    mpg: 20,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'AMC Concord',
    weight: 3270,
    mpg: 19.4,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Malibu',
    weight: 3329,
    mpg: 19.2,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Pontiac Firebird',
    weight: 3380,
    mpg: 19,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Oldsmobile Cutlass',
    weight: 3425,
    mpg: 19.9,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Camaro',
    weight: 3465,
    mpg: 17,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Mercedes-Benz 280S',
    weight: 3530,
    mpg: 16.5,
    origin: _CarOrigin.europe,
  ),
  _CarWeight(
    name: 'Ford Granada',
    weight: 3574,
    mpg: 18,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Plymouth Fury',
    weight: 3632,
    mpg: 16,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'AMC Matador',
    weight: 3672,
    mpg: 15,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Buick Century',
    weight: 3735,
    mpg: 17,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Mercury Monarch',
    weight: 3820,
    mpg: 15,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Monte Carlo',
    weight: 3897,
    mpg: 15.5,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Dodge Diplomat',
    weight: 3962,
    mpg: 15.5,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chevrolet Caprice',
    weight: 4054,
    mpg: 15.5,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(name: 'Ford LTD', weight: 4129, mpg: 14, origin: _CarOrigin.usa),
  _CarWeight(
    name: 'Chrysler Newport',
    weight: 4209,
    mpg: 14,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Buick Electra 225',
    weight: 4325,
    mpg: 15,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Oldsmobile 98',
    weight: 4464,
    mpg: 12,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Lincoln Continental',
    weight: 4654,
    mpg: 13,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Ford Country Squire',
    weight: 4746,
    mpg: 13,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Chrysler New Yorker',
    weight: 4952,
    mpg: 12,
    origin: _CarOrigin.usa,
  ),
  _CarWeight(
    name: 'Pontiac Safari SW',
    weight: 5140,
    mpg: 13,
    origin: _CarOrigin.usa,
  ),
];

Color _originColor(_CarOrigin origin, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (origin) {
    _CarOrigin.usa => dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
    _CarOrigin.europe =>
      dark ? const Color(0xFF34D399) : const Color(0xFF059669),
    _CarOrigin.japan =>
      dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
  };
}

/// Exact D3 symmetric mirrored geometric dodge algorithm
/// (`@d3/beeswarm-mirrored/2`): places each dot at the vertical offset `y`
/// with minimum `|y|` (above or below the center line) that clears every
/// already placed circle within horizontal separation [separation].
List<_MirroredDot> _dodgeMirrored(List<double> xPositions, double separation) {
  final n = xPositions.length;
  final radius2 = separation * separation;
  const epsilon = 1e-6;

  final order = List<int>.generate(n, (i) => i)
    ..sort((a, b) => xPositions[a].compareTo(xPositions[b]));

  final placed = <_MirroredDot>[];
  var activeStart = 0;

  bool intersects(double x, double y) {
    for (var k = activeStart; k < placed.length; k++) {
      final b = placed[k];
      final dx = b.x - x;
      final dy = b.y - y;
      if (dx * dx + dy * dy < radius2 - epsilon) return true;
    }
    return false;
  }

  for (var step = 0; step < order.length; step++) {
    final idx = order[step];
    final xi = xPositions[idx];
    while (activeStart < placed.length &&
        (xi - placed[activeStart].x) * (xi - placed[activeStart].x) > radius2) {
      activeStart++;
    }

    var bestY = 0.0;
    if (intersects(xi, 0)) {
      var bestAbs = double.infinity;
      final preferPositive = step.isEven;

      void consider(double cand) {
        final a = cand.abs();
        final isBetter =
            a < bestAbs - epsilon ||
            ((a - bestAbs).abs() <= epsilon &&
                (preferPositive ? cand > bestY : cand < bestY));
        if (isBetter && !intersects(xi, cand)) {
          bestAbs = a;
          bestY = cand;
        }
      }

      for (var k = activeStart; k < placed.length; k++) {
        final b = placed[k];
        final dx = xi - b.x;
        final rem = radius2 - dx * dx;
        if (rem <= 0) continue;
        final dy = math.sqrt(rem);
        consider(b.y + dy);
        consider(b.y - dy);
      }
    }

    placed.add(_MirroredDot(index: idx, x: xi, y: bestY));
  }

  return placed;
}

/// Live miniature thumbnail for the Mirrored beeswarm gallery card.
class const BeeswarmMirroredThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BeeswarmMirroredThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BeeswarmMirroredThumbnailPainter(
        dotColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _BeeswarmMirroredThumbnailPainter({
  required final Color dotColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    final w = math.max<double>(20, size.width - padX * 2);
    final midY = size.height * 0.48;

    final x = scaleLinear(domain: [1500, 5200], range: [padX, padX + w]);
    final xs = [for (final c in _cars) x(c.weight)];
    const r = 2.5;
    final dots = _dodgeMirrored(xs, r * 2 + 1.0);

    canvas.drawLine(
      Offset(padX, midY),
      Offset(padX + w, midY),
      Paint()
        ..color = axisColor.withValues(alpha: 0.7)
        ..strokeWidth = 0.9,
    );

    final fillPaint = Paint()..color = dotColor;
    for (final d in dots) {
      final cy = midY + d.y;
      if (cy >= 4 && cy <= size.height - 4) {
        canvas.drawCircle(Offset(d.x, cy), r, fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BeeswarmMirroredThumbnailPainter oldDelegate) =>
      dotColor != oldDelegate.dotColor || axisColor != oldDelegate.axisColor;
}

/// Interactive symmetric Mirrored beeswarm plot (`@d3/beeswarm-mirrored/2`).
class const BeeswarmMirroredPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BeeswarmMirroredPage].
  this;

  @override
  State<BeeswarmMirroredPage> createState() => _BeeswarmMirroredPageState();
}

class _BeeswarmMirroredPageState() extends State<BeeswarmMirroredPage> {
  static const double _marginLeft = 28;
  static const double _marginRight = 28;
  static const double _marginTop = 26;
  static const double _marginBottom = 56;
  static const double _padding = 1.5;

  double _dotRadius = 4.8;
  bool _colorByOrigin = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _weightFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _mpgFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 380,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Dot radius',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _dotRadius,
                  min: 2.5,
                  max: 8,
                  onChanged: (v) => setState(() => _dotRadius = v),
                ),
              ),
              Text(
                '${_dotRadius.toStringAsFixed(1)} px',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Color by origin'),
            selected: _colorByOrigin,
            onSelected: (v) => setState(() => _colorByOrigin = v),
          ),
          if (_colorByOrigin)
            for (final origin in _CarOrigin.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _originColor(origin, scheme.brightness),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    origin.label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover or tap any dot to inspect a vehicle (${_cars.length} cars '
              'symmetrically dodged around the center baseline).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final car = _cars[idx];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                car.name,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_weightFmt(car.weight)} lbs',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_mpgFmt(car.mpg)} mpg  ·  ${car.origin.label}',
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

          void hitTest(Offset local) {
            final plotW = math.max<double>(
              40,
              size.width - _marginLeft - _marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final centerY = _marginTop + plotH / 2;

            final x = scaleLinear(domain: [1500, 5200], range: [0, plotW])
              ..nice();
            final xs = [for (final c in _cars) x(c.weight)];
            final dots = _dodgeMirrored(xs, _dotRadius * 2 + _padding);

            int? bestIdx;
            var bestDistSq = math.pow(_dotRadius + 14, 2).toDouble();
            for (final d in dots) {
              final cx = _marginLeft + d.x;
              final cy = centerY + d.y;
              final dx = cx - local.dx;
              final dy = cy - local.dy;
              final dSq = dx * dx + dy * dy;
              if (dSq < bestDistSq) {
                bestDistSq = dSq;
                bestIdx = d.index;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _BeeswarmMirroredPainter(
                  dotRadius: _dotRadius,
                  colorByOrigin: _colorByOrigin,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_axis_port (Axis.bottom, paintAxis), and '
          'flutter_d3_format_port (format). Symmetrically dodges circles above '
          'and below the horizontal midline to reveal density like a discrete '
          'violin plot.',
    );
  }
}

class _BeeswarmMirroredPainter({
  required final double dotRadius,
  required final bool colorByOrigin,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 28;
  static const double _marginRight = 28;
  static const double _marginTop = 26;
  static const double _marginBottom = 56;
  static const double _padding = 1.5;

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );
    final baseline = _marginTop + plotH;
    final centerY = _marginTop + plotH / 2;

    final x = scaleLinear(domain: [1500, 5200], range: [0, plotW])..nice();
    final xs = [for (final c in _cars) x(c.weight)];
    final dots = _dodgeMirrored(xs, dotRadius * 2 + _padding);

    final bottomAxis = Axis.bottom(AxisScale.linear(x))
      ..ticksCount(8)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(_marginLeft, baseline),
      cache: axisCache,
      style: AxisStyle(
        domainColor: colorScheme.onSurface.withValues(alpha: 0.65),
        labelStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.8),
          fontSize: 11,
          fontFamily: 'sans-serif',
        ),
        gridColor: colorScheme.outlineVariant.withValues(alpha: 0.35),
        gridLength: plotH,
      ),
    );

    // Subtle center symmetry guideline.
    canvas.drawLine(
      Offset(_marginLeft, centerY),
      Offset(_marginLeft + plotW, centerY),
      Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.65)
        ..strokeWidth = 1.0,
    );

    final axisTitle = TextPainter(
      text: TextSpan(
        text: 'Weight (lbs) →',
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    axisTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - axisTitle.width, baseline + 28),
    );

    final hovered = hoveredIndex.value;
    final defaultDotColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1F2937);

    _MirroredDot? hoveredDot;
    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (final d in dots) {
      final car = _cars[d.index];
      final cx = _marginLeft + d.x;
      final cy = centerY + d.y;
      if (d.index == hovered) {
        hoveredDot = d;
        continue;
      }
      final base = colorByOrigin
          ? _originColor(car.origin, colorScheme.brightness)
          : defaultDotColor;
      fillPaint.color = hovered != null ? base.withValues(alpha: 0.35) : base;
      canvas.drawCircle(Offset(cx, cy), dotRadius, fillPaint);
    }

    if (hovered != null && hoveredDot != null) {
      final car = _cars[hovered];
      final cx = _marginLeft + hoveredDot.x;
      final cy = centerY + hoveredDot.y;

      canvas
        ..drawLine(
          Offset(cx, cy),
          Offset(cx, baseline),
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.55)
            ..strokeWidth = 1.2,
        )
        ..drawCircle(
          Offset(cx, cy),
          dotRadius + 2.0,
          Paint()..color = colorScheme.primary,
        )
        ..drawCircle(
          Offset(cx, cy),
          dotRadius + 2.0,
          Paint()
            ..color = colorScheme.surface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );

      final tp = TextPainter(
        text: TextSpan(
          text: '${car.name} · ${_tickFmt(car.weight)} lbs',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      var lx = cx - tp.width / 2;
      lx = lx.clamp(12.0, size.width - tp.width - 12.0);
      var ly = cy - dotRadius - tp.height - 14;
      if (ly < 8) ly = cy + dotRadius + 10;

      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 7, ly - 4, tp.width + 14, tp.height + 8),
        const Radius.circular(6),
      );
      canvas
        ..drawRRect(bg, Paint()..color = colorScheme.primaryContainer)
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = colorScheme.primary.withValues(alpha: 0.5)
            ..strokeWidth = 1.0,
        );
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _BeeswarmMirroredPainter oldDelegate) =>
      dotRadius != oldDelegate.dotRadius ||
      colorByOrigin != oldDelegate.colorByOrigin ||
      colorScheme != oldDelegate.colorScheme;
}
