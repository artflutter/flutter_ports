// Original code, not ported from D3: Scatterplot example (@d3/scatterplot/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _CarPoint({
  required final String name,
  required final double mpg,
  required final double hp,
  required final int cylinders,
});

/// Classic `mtcars` fuel economy vs. horsepower dataset (matching
/// `@d3/scatterplot/2`).
const List<_CarPoint> _cars = [
  _CarPoint(name: 'Mazda RX4', mpg: 21, hp: 110, cylinders: 6),
  _CarPoint(name: 'Mazda RX4 Wag', mpg: 21, hp: 110, cylinders: 6),
  _CarPoint(name: 'Datsun 710', mpg: 22.8, hp: 93, cylinders: 4),
  _CarPoint(name: 'Hornet 4 Drive', mpg: 21.4, hp: 110, cylinders: 6),
  _CarPoint(name: 'Hornet Sportabout', mpg: 18.7, hp: 175, cylinders: 8),
  _CarPoint(name: 'Valiant', mpg: 18.1, hp: 105, cylinders: 6),
  _CarPoint(name: 'Duster 360', mpg: 14.3, hp: 245, cylinders: 8),
  _CarPoint(name: 'Merc 240D', mpg: 24.4, hp: 62, cylinders: 4),
  _CarPoint(name: 'Merc 230', mpg: 22.8, hp: 95, cylinders: 4),
  _CarPoint(name: 'Merc 280', mpg: 19.2, hp: 123, cylinders: 6),
  _CarPoint(name: 'Merc 280C', mpg: 17.8, hp: 123, cylinders: 6),
  _CarPoint(name: 'Merc 450SE', mpg: 16.4, hp: 180, cylinders: 8),
  _CarPoint(name: 'Merc 450SL', mpg: 17.3, hp: 180, cylinders: 8),
  _CarPoint(name: 'Merc 450SLC', mpg: 15.2, hp: 180, cylinders: 8),
  _CarPoint(name: 'Cadillac Fleetwood', mpg: 10.4, hp: 205, cylinders: 8),
  _CarPoint(name: 'Lincoln Continental', mpg: 10.4, hp: 215, cylinders: 8),
  _CarPoint(name: 'Chrysler Imperial', mpg: 14.7, hp: 230, cylinders: 8),
  _CarPoint(name: 'Fiat 128', mpg: 32.4, hp: 66, cylinders: 4),
  _CarPoint(name: 'Honda Civic', mpg: 30.4, hp: 52, cylinders: 4),
  _CarPoint(name: 'Toyota Corolla', mpg: 33.9, hp: 65, cylinders: 4),
  _CarPoint(name: 'Toyota Corona', mpg: 21.5, hp: 97, cylinders: 4),
  _CarPoint(name: 'Dodge Challenger', mpg: 15.5, hp: 150, cylinders: 8),
  _CarPoint(name: 'AMC Javelin', mpg: 15.2, hp: 150, cylinders: 8),
  _CarPoint(name: 'Camaro Z28', mpg: 13.3, hp: 245, cylinders: 8),
  _CarPoint(name: 'Pontiac Firebird', mpg: 19.2, hp: 175, cylinders: 8),
  _CarPoint(name: 'Fiat X1-9', mpg: 27.3, hp: 66, cylinders: 4),
  _CarPoint(name: 'Porsche 914-2', mpg: 26, hp: 91, cylinders: 4),
  _CarPoint(name: 'Lotus Europa', mpg: 30.4, hp: 113, cylinders: 4),
  _CarPoint(name: 'Ford Pantera L', mpg: 15.8, hp: 264, cylinders: 8),
  _CarPoint(name: 'Ferrari Dino', mpg: 19.7, hp: 175, cylinders: 6),
  _CarPoint(name: 'Maserati Bora', mpg: 15, hp: 335, cylinders: 8),
  _CarPoint(name: 'Volvo 142E', mpg: 21.4, hp: 109, cylinders: 4),
];

Color _cylinderColor(int cylinders, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return switch (cylinders) {
    4 => isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
    6 => isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
    _ => isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
  };
}

/// Live miniature thumbnail for the Scatterplot gallery card.
class const ScatterplotThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ScatterplotThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ScatterplotThumbnailPainter(
        pointColor: const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _ScatterplotThumbnailPainter({
  required final Color pointColor,
  required final Color axisColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 10.0;
    const padRight = 10.0;
    const padTop = 10.0;
    const padBottom = 10.0;
    final w = math.max<double>(1, size.width - padLeft - padRight);
    final h = math.max<double>(1, size.height - padTop - padBottom);

    final x = scaleLinear(domain: [9, 36], range: [padLeft, padLeft + w]);
    final y = scaleLinear(domain: [40, 350], range: [padTop + h, padTop]);

    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1;
    canvas
      ..drawLine(
        const Offset(padLeft, padTop),
        Offset(padLeft, padTop + h),
        axisPaint,
      )
      ..drawLine(
        Offset(padLeft, padTop + h),
        Offset(padLeft + w, padTop + h),
        axisPaint,
      );

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = pointColor
      ..strokeWidth = 1.4;
    final fillPaint = Paint()..color = pointColor.withValues(alpha: 0.25);

    for (final c in _cars) {
      final center = Offset(x(c.mpg), y(c.hp));
      canvas
        ..drawCircle(center, 2.8, fillPaint)
        ..drawCircle(center, 2.8, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterplotThumbnailPainter oldDelegate) =>
      pointColor != oldDelegate.pointColor ||
      axisColor != oldDelegate.axisColor;
}

/// Interactive Scatterplot visualization (`@d3/scatterplot/2`).
class const ScatterplotPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ScatterplotPage].
  this;

  @override
  State<ScatterplotPage> createState() => _ScatterplotPageState();
}

class _ScatterplotPageState() extends State<ScatterplotPage> {
  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  bool _showLabels = true;
  bool _colorByCylinders = false;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _intFmt = d3fmt.format('.0f');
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
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Show labels'),
            selected: _showLabels,
            onSelected: (v) => setState(() => _showLabels = v),
          ),
          FilterChip(
            label: const Text('Color by cylinders'),
            selected: _colorByCylinders,
            onSelected: (v) => setState(() => _colorByCylinders = v),
          ),
          if (_colorByCylinders) ...[
            for (final cyl in const [4, 6, 8])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _cylinderColor(cyl, scheme.brightness),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$cyl cyl',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
          ],
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Move pointer over the chart to highlight the nearest car '
              '(${_cars.length} models, miles per gallon vs. horsepower).',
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
                '${_mpgFmt(car.mpg)} mpg',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_intFmt(car.hp)} hp  ·  ${car.cylinders} cylinders',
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

          void findNearest(Offset local) {
            final plotW = math.max<double>(
              40,
              size.width - _marginLeft - _marginRight,
            );
            final plotH = math.max<double>(
              40,
              size.height - _marginTop - _marginBottom,
            );
            final x = scaleLinear(domain: [9, 36], range: [0, plotW])..nice();
            final y = scaleLinear(domain: [40, 350], range: [plotH, 0])..nice();

            final px = local.dx - _marginLeft;
            final py = local.dy - _marginTop;
            if (px < -16 || px > plotW + 16 || py < -16 || py > plotH + 16) {
              _hoveredIndex.value = null;
              return;
            }

            int? bestIdx;
            var bestDistSq = 48.0 * 48.0;
            for (var i = 0; i < _cars.length; i++) {
              final dx = x(_cars[i].mpg) - px;
              final dy = y(_cars[i].hp) - py;
              final dSq = dx * dx + dy * dy;
              if (dSq < bestDistSq) {
                bestDistSq = dSq;
                bestIdx = i;
              }
            }
            _hoveredIndex.value = bestIdx;
          }

          return MouseRegion(
            onHover: (e) => findNearest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => findNearest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ScatterplotPainter(
                  showLabels: _showLabels,
                  colorByCylinders: _colorByCylinders,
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
          'flutter_d3_axis_port (Axis.bottom, Axis.left, paintAxis), and '
          'flutter_d3_format_port (format).',
    );
  }
}

class _ScatterplotPainter({
  required final bool showLabels,
  required final bool colorByCylinders,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const double _marginLeft = 58;
  static const double _marginRight = 28;
  static const double _marginTop = 28;
  static const double _marginBottom = 46;

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final x = scaleLinear(domain: [9, 36], range: [0, plotW])..nice();
    final y = scaleLinear(domain: [40, 350], range: [plotH, 0])..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomAxis = Axis.bottom(AxisScale.linear(x))
      ..ticksCount(8)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    final leftAxis = Axis.left(AxisScale.linear(y))
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _tickFmt.call;

    // Horizontal & vertical gridlines via paintAxis.
    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, _marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(_marginLeft, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    // Axis titles.
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
    );
    TextPainter(
        text: TextSpan(text: '↑ Horsepower (hp)', style: titleStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(_marginLeft - 24, 6));

    final xTitle = TextPainter(
      text: TextSpan(text: 'Miles per gallon (mpg) →', style: titleStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(_marginLeft + plotW - xTitle.width, _marginTop + plotH + 26),
    );

    final hovered = hoveredIndex.value;
    final defaultColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);

    // Crosshair guides for hovered car.
    if (hovered != null) {
      final c = _cars[hovered];
      final cx = _marginLeft + x(c.mpg);
      final cy = _marginTop + y(c.hp);
      final guidePaint = Paint()
        ..color = colorScheme.primary.withValues(alpha: 0.4)
        ..strokeWidth = 1.0;
      canvas
        ..drawLine(
          Offset(cx, _marginTop),
          Offset(cx, _marginTop + plotH),
          guidePaint,
        )
        ..drawLine(
          Offset(_marginLeft, cy),
          Offset(_marginLeft + plotW, cy),
          guidePaint,
        );
    }

    // Track placed label rects to avoid cluttered overlapping text.
    final placedLabels = <Rect>[];
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < _cars.length; i++) {
      final c = _cars[i];
      final center = Offset(_marginLeft + x(c.mpg), _marginTop + y(c.hp));
      final baseColor = colorByCylinders
          ? _cylinderColor(c.cylinders, colorScheme.brightness)
          : defaultColor;
      final isHovered = hovered == i;

      strokePaint.color = hovered != null && !isHovered
          ? baseColor.withValues(alpha: 0.4)
          : baseColor;
      fillPaint.color = isHovered
          ? colorScheme.primary.withValues(alpha: 0.28)
          : baseColor.withValues(alpha: hovered != null ? 0.1 : 0.16);

      canvas
        ..drawCircle(center, isHovered ? 6.5 : 4.2, fillPaint)
        ..drawCircle(center, isHovered ? 6.5 : 4.2, strokePaint);

      if (showLabels && !isHovered) {
        final tp = TextPainter(
          text: TextSpan(
            text: c.name,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(
                alpha: hovered != null ? 0.35 : 0.78,
              ),
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        var lx = center.dx + 7;
        final ly = center.dy - tp.height / 2;
        if (lx + tp.width > _marginLeft + plotW + 10) {
          lx = center.dx - tp.width - 7;
        }
        final rect = Rect.fromLTWH(lx - 2, ly - 1, tp.width + 4, tp.height + 2);
        final overlaps = placedLabels.any(rect.overlaps);
        if (!overlaps) {
          placedLabels.add(rect);
          tp.paint(canvas, Offset(lx, ly));
        }
      }
    }

    // Always draw the hovered car's label sharply on top with a halo pill.
    if (hovered != null) {
      final c = _cars[hovered];
      final center = Offset(_marginLeft + x(c.mpg), _marginTop + y(c.hp));
      final tp = TextPainter(
        text: TextSpan(
          text: '${c.name} (${_tickFmt(c.hp)} hp, ${c.mpg} mpg)',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      var lx = center.dx + 10;
      var ly = center.dy - tp.height / 2;
      if (lx + tp.width + 10 > size.width - 8) {
        lx = center.dx - tp.width - 14;
      }
      ly = ly.clamp(8.0, size.height - tp.height - 8.0);
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx - 6, ly - 3, tp.width + 12, tp.height + 6),
        const Radius.circular(6),
      );
      canvas
        ..drawRRect(bg, Paint()..color = colorScheme.primaryContainer)
        ..drawRRect(
          bg,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = colorScheme.primary.withValues(alpha: 0.5)
            ..strokeWidth = 1,
        );
      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterplotPainter oldDelegate) =>
      showLabels != oldDelegate.showLabels ||
      colorByCylinders != oldDelegate.colorByCylinders ||
      colorScheme != oldDelegate.colorScheme;
}
