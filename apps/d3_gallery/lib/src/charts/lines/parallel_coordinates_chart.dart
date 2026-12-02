// Original code, not ported from D3: Parallel coordinates (@d3/parallel-coordinates).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_array_port/flutter_d3_array_port.dart' as d3arr;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _CarDim(final String label, final String shortLabel) {
  mpg('MPG', 'MPG'),
  cylinders('Cylinders', 'Cyl'),
  displacement('Displacement', 'Disp (cu in)'),
  horsepower('Horsepower', 'HP'),
  weight('Weight', 'Weight (lb)'),
  acceleration('Acceleration', '0-60 (s)'),
  year('Year', 'Year'),
}

final class const _CarRecord({
  required final String name,
  required final double mpg,
  required final double cylinders,
  required final double displacement,
  required final double horsepower,
  required final double weight,
  required final double acceleration,
  required final double year,
}) {
  double valueOf(_CarDim dim) => switch (dim) {
    _CarDim.mpg => mpg,
    _CarDim.cylinders => cylinders,
    _CarDim.displacement => displacement,
    _CarDim.horsepower => horsepower,
    _CarDim.weight => weight,
    _CarDim.acceleration => acceleration,
    _CarDim.year => year,
  };
}

List<_CarRecord> _generateCars() {
  const names = <String>[
    'Chevrolet Chevelle',
    'Buick Skylark',
    'Plymouth Satellite',
    'AMC Rebel SST',
    'Ford Torino',
    'Ford Galaxie 500',
    'Chevrolet Impala',
    'Pontiac Catalina',
    'Dodge Challenger',
    'Toyota Corona',
    'Datsun 510',
    'Volkswagen Beetle',
    'Peugeot 504',
    'Audi 100 LS',
    'Saab 99e',
    'BMW 2002',
    'AMC Gremlin',
    'Ford Maverick',
    'Chevrolet Vega',
    'Honda Civic',
    'Toyota Corolla',
    'Mazda RX-3',
    'Volvo 144EA',
    'Fiat 128',
    'Opel Manta',
    'Ford Pinto',
    'Mercury Capri',
    'Oldsmobile Cutlass',
    'Chrysler Newport',
    'Dodge Dart',
    'Chevrolet Nova',
    'Plymouth Valiant',
    'Datsun 210',
    'Subaru DL',
    'Volkswagen Rabbit',
    'Honda Accord',
    'Toyota Celica',
    'Ford Mustang II',
    'Pontiac Firebird',
    'Chevrolet Camaro',
    'Mercedes-Benz 240D',
    'Volvo 245',
    'BMW 320i',
    'Saab 99GLE',
    'Audi 5000',
    'Mazda GLC',
    'Datsun 280-ZX',
    'Ford Fairmont',
    'Chevrolet Citation',
    'Plymouth Horizon',
    'Dodge Omni',
    'Toyota Tercel',
    'Honda Prelude',
    'Volkswagen Jetta',
    'Nissan Stanza',
    'Ford Escort',
    'Chevrolet Cavalier',
    'Pontiac Sunbird',
    'Oldsmobile Ciera',
    'Toyota Cressida',
  ];

  final rng = math.Random(1975);
  final records = <_CarRecord>[];

  for (var i = 0; i < names.length; i++) {
    final year = 1970.0 + (i * 12 / (names.length - 1)).round();
    final efficiencyBias = (year - 1970) / 12;
    final roll = rng.nextDouble();
    final double cyl;
    if (roll < 0.42 + efficiencyBias * 0.25) {
      cyl = 4;
    } else if (roll < 0.72 + efficiencyBias * 0.12) {
      cyl = 6;
    } else {
      cyl = 8;
    }

    final disp = switch (cyl) {
      4.0 => 82.0 + rng.nextDouble() * 68,
      6.0 => 168.0 + rng.nextDouble() * 88,
      _ => 295.0 + rng.nextDouble() * 145,
    };
    final hp = (disp * 0.43 + 22 + (rng.nextDouble() - 0.5) * 32).clamp(
      48.0,
      230.0,
    );
    final weight = (1650 + disp * 6.9 + (rng.nextDouble() - 0.5) * 480).clamp(
      1650.0,
      4950.0,
    );
    final accel =
        (22.5 - hp * 0.055 + (weight - 2500) * 0.0012 + rng.nextDouble() * 2.4)
            .clamp(8.5, 23.5);
    final mpg =
        (46.0 - weight * 0.0068 + efficiencyBias * 6.4 + rng.nextDouble() * 4.5)
            .clamp(11.0, 44.0);

    records.add(
      _CarRecord(
        name: names[i],
        mpg: mpg,
        cylinders: cyl,
        displacement: disp,
        horsepower: hp,
        weight: weight,
        acceleration: accel,
        year: year,
      ),
    );
  }
  return records;
}

final List<_CarRecord> _carsData = _generateCars();

/// Live miniature thumbnail for the Parallel coordinates gallery card.
class const ParallelCoordinatesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ParallelCoordinatesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ParallelThumbPainter(
        axisColor: scheme.outline,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _ParallelThumbPainter({
  required final Color axisColor,
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final Color Function(double) _interp = interpolateTurbo
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 12.0;
    const padY = 10.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    const dims = _CarDim.values;
    final x = scalePoint<_CarDim>(domain: dims, range: [padX, padX + w]);

    final yScales = <_CarDim, ScaleLinear<double>>{};
    for (final dim in dims) {
      final ext = d3arr.extentBy<_CarRecord, double>(
        _carsData,
        (d) => d.valueOf(dim),
      )!;
      yScales[dim] = scaleLinear(
        domain: [ext.$1, ext.$2],
        range: [padY + h, padY],
      );
    }

    final mpgExt = d3arr.extentBy<_CarRecord, double>(_carsData, (d) => d.mpg)!;
    final colorScale = scaleSequential<Color>(
      _interp,
      domain: [mpgExt.$1, mpgExt.$2],
    )..clamp = true;

    // The lines and the axes are hairlines, the cheapest stroke on the web
    // renderer; the alpha keeps the ink of the old 0.85 and 1 logical px.
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0;
    final lineAlpha = (0.42 * 0.85 * devicePixelRatio).clamp(0.0, 1.0);

    for (final car in _carsData) {
      final path = Path();
      for (var i = 0; i < dims.length; i++) {
        final dim = dims[i];
        final px = x(dim)!;
        final py = yScales[dim]!(car.valueOf(dim));
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      linePaint.color = colorScale(car.mpg).withValues(alpha: lineAlpha);
      canvas.drawPath(path, linePaint);
    }

    final axisPaint = Paint()
      ..color = axisColor.withValues(
        alpha: (0.65 * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..strokeWidth = 0;
    for (final dim in dims) {
      final px = x(dim)!;
      canvas.drawLine(Offset(px, padY), Offset(px, padY + h), axisPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParallelThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive multi-axis parallel coordinates plot (`@d3/parallel-coordinates`).
class const ParallelCoordinatesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ParallelCoordinatesPage].
  this;

  @override
  State<ParallelCoordinatesPage> createState() =>
      _ParallelCoordinatesPageState();
}

class _ParallelCoordinatesPageState() extends State<ParallelCoordinatesPage> {
  _CarDim _colorDim = _CarDim.mpg;
  final ValueNotifier<int?> _hoveredCar = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _intFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _oneFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredCar.dispose();
    super.dispose();
  }

  int? _hitTestCar(Offset local, Size size) {
    const marginLeft = 48.0;
    const marginRight = 32.0;
    const marginTop = 36.0;
    const marginBottom = 24.0;
    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    const dims = _CarDim.values;
    final x = scalePoint<_CarDim>(
      domain: dims,
      range: [marginLeft, marginLeft + plotW],
    );

    final yScales = <_CarDim, ScaleLinear<double>>{};
    for (final dim in dims) {
      final ext = d3arr.extentBy<_CarRecord, double>(
        _carsData,
        (d) => d.valueOf(dim),
      )!;
      yScales[dim] = scaleLinear(
        domain: [ext.$1, ext.$2],
        range: [marginTop + plotH, marginTop],
      )..nice();
    }

    var bestIdx = -1;
    var bestDist = 14.0;

    for (var i = 0; i < _carsData.length; i++) {
      final car = _carsData[i];
      for (var d = 0; d < dims.length - 1; d++) {
        final d0 = dims[d];
        final d1 = dims[d + 1];
        final ax = x(d0)!;
        final ay = yScales[d0]!(car.valueOf(d0));
        final bx = x(d1)!;
        final by = yScales[d1]!(car.valueOf(d1));
        final dist = _pointToSegmentDistance(
          local,
          Offset(ax, ay),
          Offset(bx, by),
        );
        if (dist < bestDist) {
          bestDist = dist;
          bestIdx = i;
        }
      }
    }
    return bestIdx >= 0 ? bestIdx : null;
  }

  static double _pointToSegmentDistance(Offset p, Offset a, Offset b) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final lenSq = dx * dx + dy * dy;
    if (lenSq == 0) return (p - a).distance;
    final t = (((p.dx - a.dx) * dx + (p.dy - a.dy) * dy) / lenSq).clamp(
      0.0,
      1.0,
    );
    final proj = Offset(a.dx + t * dx, a.dy + t * dy);
    return (p - proj).distance;
  }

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
            'Color by',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final dim in _CarDim.values)
            ChoiceChip(
              label: Text(dim.label),
              selected: _colorDim == dim,
              onSelected: (_) => setState(() => _colorDim = dim),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredCar,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover any polyline to isolate a car and inspect all 7 '
              'dimensions across parallel axes.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final car = _carsData[idx];
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${car.name} (${car.year.round()})',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_oneFmt(car.mpg)} mpg · ${car.cylinders.round()} cyl · '
                '${_intFmt(car.horsepower)} hp · '
                '${_intFmt(car.weight)} lb · ${_oneFmt(car.acceleration)}s',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace', color: scheme.primary),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) =>
                _hoveredCar.value = _hitTestCar(e.localPosition, size),
            onExit: (_) => _hoveredCar.value = null,
            child: GestureDetector(
              onPanUpdate: (d) =>
                  _hoveredCar.value = _hitTestCar(d.localPosition, size),
              onTapDown: (d) =>
                  _hoveredCar.value = _hitTestCar(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _ParallelChartPainter(
                  colorDim: _colorDim,
                  hoveredCar: _hoveredCar,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scalePoint for dimensions, '
          'per-axis scaleLinear, scaleSequential), '
          'flutter_d3_scale_chromatic_port (interpolateTurbo), '
          'flutter_d3_shape_port (line), and flutter_d3_axis_port.',
    );
  }
}

class _ParallelChartPainter({
  required final _CarDim colorDim,
  required final ValueNotifier<int?> hoveredCar,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredCar);

  static final Color Function(double) _turbo = interpolateTurbo
      .toUiColorInterpolator();
  static final d3fmt.NumberFormat _intFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 48.0;
    const marginRight = 32.0;
    const marginTop = 36.0;
    const marginBottom = 24.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    const dims = _CarDim.values;
    final x = scalePoint<_CarDim>(domain: dims, range: [0, plotWidth]);

    final yScales = <_CarDim, ScaleLinear<double>>{};
    for (final dim in dims) {
      final ext = d3arr.extentBy<_CarRecord, double>(
        _carsData,
        (d) => d.valueOf(dim),
      )!;
      yScales[dim] = scaleLinear(
        domain: [ext.$1, ext.$2],
        range: [plotHeight, 0],
      )..nice();
    }

    final colorExt = d3arr.extentBy<_CarRecord, double>(
      _carsData,
      (d) => d.valueOf(colorDim),
    )!;
    final colorScale = scaleSequential<Color>(
      _turbo,
      domain: [colorExt.$1, colorExt.$2],
    )..clamp = true;

    final activeIdx = hoveredCar.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    // Draw all car polylines first. Each car is its straight segments with
    // flat ends, in one drawRawPoints call: a stroked path with round joins
    // costs about 7 times as much to render on the web. Each joint lies on a
    // dimension axis, which is drawn on top.
    final paintLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;
    final segments = Float32List((dims.length - 1) * 4);

    for (var i = 0; i < _carsData.length; i++) {
      if (i == activeIdx) continue;
      final car = _carsData[i];
      for (var d = 0; d + 1 < dims.length; d++) {
        segments
          ..[d * 4] = x(dims[d])!
          ..[d * 4 + 1] = yScales[dims[d]]!(car.valueOf(dims[d]))
          ..[d * 4 + 2] = x(dims[d + 1])!
          ..[d * 4 + 3] = yScales[dims[d + 1]]!(car.valueOf(dims[d + 1]));
      }
      final baseColor = colorScale(car.valueOf(colorDim));
      paintLine
        ..color = baseColor.withValues(alpha: activeIdx == null ? 0.42 : 0.1)
        ..strokeWidth = activeIdx == null ? 1.35 : 1.0;
      canvas.drawRawPoints(ui.PointMode.lines, segments, paintLine);
    }

    canvas.restore();

    // Draw each vertical dimension axis with Axis.linear(AxisOrientation.left).
    final domainColor = colorScheme.onSurface.withValues(alpha: 0.72);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 10.5,
      fontFamily: 'sans-serif',
      backgroundColor: colorScheme.surfaceContainerLowest.withValues(
        alpha: 0.75,
      ),
    );

    for (final dim in dims) {
      final axisX = marginLeft + x(dim)!;
      final axis = Axis.linear(AxisOrientation.left, yScales[dim]!)
        ..ticksCount(dim == _CarDim.cylinders ? 3 : 5)
        ..tickSizeInner = 5
        ..tickSizeOuter = 0
        ..tickFormat = (dim == _CarDim.year || dim == _CarDim.cylinders
            ? _intFmt.call
            : null);

      paintAxis(
        canvas,
        axis.layout(),
        origin: Offset(axisX, marginTop),
        cache: axisCache,
        style: AxisStyle(
          domainColor: domainColor,
          domainStrokeWidth: dim == colorDim ? 2.0 : 1.1,
          labelStyle: labelStyle,
        ),
      );

      final header = TextPainter(
        text: TextSpan(
          text: dim.shortLabel,
          style: TextStyle(
            color: dim == colorDim
                ? colorScheme.primary
                : colorScheme.onSurface,
            fontSize: 11.5,
            fontWeight: dim == colorDim ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      header.paint(
        canvas,
        Offset(axisX - header.width / 2, marginTop - header.height - 10),
      );
    }

    // Draw highlighted car polyline on top of axes for crystal clarity.
    if (activeIdx != null) {
      final car = _carsData[activeIdx];
      final highlightColor = colorScale(car.valueOf(colorDim));
      final lineGen = line<_CarDim>()
        ..x = ((dim, _, _) => x(dim)!)
        ..y = ((dim, _, _) => yScales[dim]!(car.valueOf(dim)));
      canvas
        ..save()
        ..translate(marginLeft, marginTop)
        ..drawPath(
          lineGen.toUiPath(dims),
          Paint()
            ..color = colorScheme.surfaceContainerLowest
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.4
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          lineGen.toUiPath(dims),
          Paint()
            ..color = highlightColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
      for (final dim in dims) {
        final pt = Offset(x(dim)!, yScales[dim]!(car.valueOf(dim)));
        canvas
          ..drawCircle(
            pt,
            4.8,
            Paint()..color = colorScheme.surfaceContainerLowest,
          )
          ..drawCircle(pt, 3.3, Paint()..color = highlightColor);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ParallelChartPainter oldDelegate) =>
      colorDim != oldDelegate.colorDim ||
      colorScheme != oldDelegate.colorScheme;
}
