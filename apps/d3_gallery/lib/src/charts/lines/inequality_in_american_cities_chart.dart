// Original code, not ported from D3: Inequality in American cities (@d3/inequality-in-american-cities).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _CityShift(
  final String name,
  final double pop1980,
  final double pop2015,
  final double ineq1980,
  final double ineq2015,
) {
  bool get lessEqual => ineq2015 >= ineq1980;
  double get deltaIneq => ineq2015 - ineq1980;
  double get popGrowthPct => (pop2015 - pop1980) / pop1980;
}

const List<_CityShift> _citiesData = <_CityShift>[
  _CityShift('New York', 15600000, 20180000, 46.8, 55.1),
  _CityShift('Los Angeles', 9480000, 13340000, 44.2, 50.8),
  _CityShift('Chicago', 7930000, 9550000, 42.1, 48.9),
  _CityShift('Dallas', 3050000, 7100000, 41.5, 47.2),
  _CityShift('Houston', 3120000, 6650000, 42.8, 49.4),
  _CityShift('Washington', 3480000, 6090000, 40.6, 46.3),
  _CityShift('Philadelphia', 5150000, 6070000, 41.9, 48.2),
  _CityShift('Miami', 3220000, 6010000, 45.4, 51.6),
  _CityShift('Atlanta', 2230000, 5710000, 42.3, 47.8),
  _CityShift('Boston', 3970000, 4770000, 41.2, 48.5),
  _CityShift('San Francisco', 3250000, 4650000, 42.7, 51.4),
  _CityShift('Phoenix', 1600000, 4570000, 41.8, 45.9),
  _CityShift('Detroit', 4490000, 4300000, 40.1, 47.6),
  _CityShift('Seattle', 2090000, 3730000, 39.8, 45.4),
  _CityShift('Minneapolis', 2190000, 3520000, 38.4, 43.2),
  _CityShift('San Diego', 1860000, 3300000, 42.5, 47.1),
  _CityShift('Denver', 1430000, 2810000, 40.3, 45.2),
  _CityShift('Baltimore', 2200000, 2790000, 41.1, 46),
  _CityShift('St. Louis', 2410000, 2810000, 40.8, 46.1),
  _CityShift('Pittsburgh', 2570000, 2350000, 39.7, 45.8),
  _CityShift('Portland', 1340000, 2390000, 40.2, 44.3),
  _CityShift('Austin', 585000, 2000000, 41.9, 46.7),
  _CityShift('San Jose', 1295000, 1975000, 38.9, 48.7),
  _CityShift('Las Vegas', 463000, 2115000, 42.6, 44.1),
  _CityShift('Nashville', 850000, 1830000, 42, 45.8),
  _CityShift('New Orleans', 1304000, 1262000, 45.7, 50.2),
  _CityShift('Raleigh', 560000, 1273000, 41, 43.9),
  _CityShift('Salt Lake City', 725000, 1170000, 38.8, 41.9),
  _CityShift('Midland', 82000, 165000, 44.5, 47.9),
  _CityShift('Anchorage', 185000, 399000, 43.1, 40.4),
  _CityShift('Fayetteville', 247000, 380000, 44.8, 42.1),
  _CityShift('McAllen', 283000, 842000, 50.6, 48.2),
  _CityShift('Brownsville', 209000, 422000, 49.8, 47.4),
  _CityShift('El Paso', 480000, 838000, 47.2, 45.3),
  _CityShift('Laredo', 99000, 269000, 50.2, 47.9),
  _CityShift('Odessa', 115000, 159000, 43.4, 41.8),
  _CityShift('Cheyenne', 69000, 97000, 41.2, 39.4),
];

enum _TrendFilter(final String label) {
  all('All metros'),
  lessEqual('Less equal'),
  moreEqual('More equal'),
}

const Color _lessEqualColor = Color(0xFF9333EA);
const Color _moreEqualColor = Color(0xFF0D9488);

Offset _arcControlPoint(Offset p0, Offset p1) {
  final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
  final dx = p1.dx - p0.dx;
  final dy = p1.dy - p0.dy;
  final dist = math.sqrt(dx * dx + dy * dy);
  if (dist < 1e-3) return mid;
  // Bend gracefully perpendicular to the displacement vector.
  final bend = math.min<double>(26, dist * 0.24);
  return Offset(mid.dx - dy / dist * bend, mid.dy + dx / dist * bend);
}

/// Adds the curved arc from [p0] to [p1] to [arc] and its arrow head to
/// [head], so arcs of one color can share one stroke and one fill.
void _addArrowArc(
  Path arc,
  Path head,
  Offset p0,
  Offset p1, {
  required double headSize,
}) {
  final ctrl = _arcControlPoint(p0, p1);
  arc
    ..moveTo(p0.dx, p0.dy)
    ..quadraticBezierTo(ctrl.dx, ctrl.dy, p1.dx, p1.dy);

  // Tangent at t = 1 of quadratic Bezier is (p1 - ctrl).
  final tx = p1.dx - ctrl.dx;
  final ty = p1.dy - ctrl.dy;
  final angle = math.atan2(ty, tx);
  head
    ..moveTo(p1.dx, p1.dy)
    ..lineTo(
      p1.dx - headSize * math.cos(angle - 0.48),
      p1.dy - headSize * math.sin(angle - 0.48),
    )
    ..lineTo(
      p1.dx - headSize * math.cos(angle + 0.48),
      p1.dy - headSize * math.sin(angle + 0.48),
    )
    ..close();
}

void _drawArrowArc(
  Canvas canvas,
  Offset p0,
  Offset p1,
  Color color, {
  required double strokeWidth,
  required double headSize,
  required bool showOriginDot,
}) {
  final arc = Path();
  final head = Path();
  _addArrowArc(arc, head, p0, p1, headSize: headSize);

  canvas
    ..drawPath(
      arc,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    )
    ..drawPath(head, Paint()..color = color);

  if (showOriginDot) {
    canvas.drawCircle(p0, strokeWidth * 1.15, Paint()..color = color);
  }
}

/// Live miniature thumbnail for the Inequality in American cities gallery card.
class const InequalityCitiesThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [InequalityCitiesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _InequalityThumbPainter(axisColor: scheme.outlineVariant),
    );
  }
}

class _InequalityThumbPainter({required final Color axisColor})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    final x = scaleLog(domain: [50000, 25000000], range: [pad, pad + w]);
    final y = scaleLinear(domain: [37, 57], range: [pad + h, pad]);

    canvas.drawLine(
      Offset(pad, pad + h),
      Offset(pad + w, pad + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );

    // One stroke path and one head path per color: four draws in place of
    // two per city.
    final lessArcs = Path();
    final lessHeads = Path();
    final moreArcs = Path();
    final moreHeads = Path();
    for (final c in _citiesData) {
      final p0 = Offset(x(c.pop1980), y(c.ineq1980));
      final p1 = Offset(x(c.pop2015), y(c.ineq2015));
      _addArrowArc(
        c.lessEqual ? lessArcs : moreArcs,
        c.lessEqual ? lessHeads : moreHeads,
        p0,
        p1,
        headSize: 4,
      );
    }
    for (final (arcs, heads, color) in [
      (lessArcs, lessHeads, _lessEqualColor),
      (moreArcs, moreHeads, _moreEqualColor),
    ]) {
      final paint = Paint()..color = color.withValues(alpha: 0.72);
      canvas
        ..drawPath(
          arcs,
          Paint()
            ..color = paint.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.15
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(heads, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _InequalityThumbPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive curved-arc trajectory chart of US metro inequality 1980–2015
/// (`@d3/inequality-in-american-cities`).
class const InequalityCitiesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [InequalityCitiesPage].
  this;

  @override
  State<InequalityCitiesPage> createState() => _InequalityCitiesPageState();
}

class _InequalityCitiesPageState() extends State<InequalityCitiesPage> {
  _TrendFilter _filter = _TrendFilter.all;
  bool _showLabels = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _popFmt = d3fmt.format('.2s');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.0%');
  final d3fmt.NumberFormat _deltaFmt = d3fmt.format('+.1f');
  final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  bool _matchesFilter(_CityShift city) => switch (_filter) {
    _TrendFilter.all => true,
    _TrendFilter.lessEqual => city.lessEqual,
    _TrendFilter.moreEqual => !city.lessEqual,
  };

  int? _hitTest(Offset local, Size size) {
    const marginLeft = 56.0;
    const marginRight = 32.0;
    const marginTop = 24.0;
    const marginBottom = 42.0;
    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    final x = scaleLog(
      domain: [50000, 25000000],
      range: [marginLeft, marginLeft + plotW],
    );
    final y = scaleLinear(
      domain: [37, 57],
      range: [marginTop + plotH, marginTop],
    );

    var bestIdx = -1;
    var bestDist = 20.0;
    for (var i = 0; i < _citiesData.length; i++) {
      final c = _citiesData[i];
      if (!_matchesFilter(c)) continue;
      final p0 = Offset(x(c.pop1980), y(c.ineq1980));
      final p1 = Offset(x(c.pop2015), y(c.ineq2015));
      final ctrl = _arcControlPoint(p0, p1);
      // Sample 7 points along the quadratic arc for accurate hover hit testing.
      for (var s = 0; s <= 6; s++) {
        final t = s / 6;
        final mt = 1 - t;
        final px = mt * mt * p0.dx + 2 * mt * t * ctrl.dx + t * t * p1.dx;
        final py = mt * mt * p0.dy + 2 * mt * t * ctrl.dy + t * t * p1.dy;
        final d = (local - Offset(px, py)).distance;
        if (d < bestDist) {
          bestDist = d;
          bestIdx = i;
        }
      }
    }
    return bestIdx >= 0 ? bestIdx : null;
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
            'Direction',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final f in _TrendFilter.values)
            ChoiceChip(
              avatar: f == _TrendFilter.all
                  ? null
                  : CircleAvatar(
                      backgroundColor: f == _TrendFilter.lessEqual
                          ? _lessEqualColor
                          : _moreEqualColor,
                      radius: 5,
                    ),
              label: Text(f.label),
              selected: _filter == f,
              onSelected: (_) {
                _hoveredIndex.value = null;
                setState(() => _filter = f);
              },
            ),
          const SizedBox(width: 6),
          FilterChip(
            label: const Text('City labels'),
            selected: _showLabels,
            onSelected: (v) => setState(() => _showLabels = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Each curved arrow traces a US metro from 1980 to 2015. Purple '
              'arcs became less equal; teal arcs became more equal.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final c = _citiesData[idx];
          final color = c.lessEqual ? _lessEqualColor : _moreEqualColor;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                c.name,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Pop ${_popFmt(c.pop1980)} → ${_popFmt(c.pop2015)} '
                '(${_pctFmt(c.popGrowthPct)})',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
              Text(
                'Inequality ${_valFmt(c.ineq1980)} → ${_valFmt(c.ineq2015)} '
                '(${_deltaFmt(c.deltaIneq)})',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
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
                _hoveredIndex.value = _hitTest(e.localPosition, size),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onPanUpdate: (d) =>
                  _hoveredIndex.value = _hitTest(d.localPosition, size),
              onTapDown: (d) =>
                  _hoveredIndex.value = _hitTest(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _InequalityChartPainter(
                  filter: _filter,
                  showLabels: _showLabels,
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
          'Built with flutter_d3_scale_port (scaleLog for metro population, '
          'scaleLinear for inequality index), flutter_d3_axis_port '
          '(Axis.log, Axis.linear), and flutter_d3_format_port.',
    );
  }
}

class _InequalityChartPainter({
  required final _TrendFilter filter,
  required final bool showLabels,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final d3fmt.NumberFormat _xFmt = d3fmt.format('.0s');
  static const Set<String> _featuredLabels = <String>{
    'New York',
    'Los Angeles',
    'San Francisco',
    'Boston',
    'Houston',
    'Detroit',
    'Austin',
    'San Jose',
    'Minneapolis',
    'McAllen',
    'Anchorage',
    'Cheyenne',
  };

  bool _matches(_CityShift c) => switch (filter) {
    _TrendFilter.all => true,
    _TrendFilter.lessEqual => c.lessEqual,
    _TrendFilter.moreEqual => !c.lessEqual,
  };

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 32.0;
    const marginTop = 24.0;
    const marginBottom = 42.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );

    final x = scaleLog(domain: [50000, 25000000], range: [0, plotWidth]);
    final y = scaleLinear(domain: [37, 57], range: [plotHeight, 0]);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.5);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0;
    final bottomAxis = Axis.log(AxisOrientation.bottom, x)
      ..tickValues = <num>[100000, 500000, 1000000, 5000000, 10000000, 20000000]
      ..tickSizeOuter = 0
      ..tickFormat = _xFmt.call;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotWidth,
      ),
    );
    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(marginLeft, marginTop + plotHeight),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotHeight,
      ),
    );

    // Axis title captions.
    final xTitle = TextPainter(
      text: TextSpan(
        text: 'Population (log scale) →',
        style: labelStyle.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(
        marginLeft + plotWidth - xTitle.width,
        marginTop + plotHeight + 22,
      ),
    );

    TextPainter(
        text: TextSpan(
          text: '↑ Inequality index',
          style: labelStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, const Offset(marginLeft + 6, marginTop - 16));

    final activeIdx = hoveredIndex.value;

    canvas
      ..save()
      ..translate(marginLeft, marginTop);

    for (var i = 0; i < _citiesData.length; i++) {
      final c = _citiesData[i];
      if (!_matches(c)) continue;
      if (i == activeIdx) continue;
      final p0 = Offset(x(c.pop1980), y(c.ineq1980));
      final p1 = Offset(x(c.pop2015), y(c.ineq2015));
      final base = c.lessEqual ? _lessEqualColor : _moreEqualColor;
      final alpha = activeIdx == null ? 0.72 : 0.16;
      _drawArrowArc(
        canvas,
        p0,
        p1,
        base.withValues(alpha: alpha),
        strokeWidth: 1.65,
        headSize: 6.2,
        showOriginDot: true,
      );

      if (showLabels && activeIdx == null && _featuredLabels.contains(c.name)) {
        final tp = TextPainter(
          text: TextSpan(
            text: c.name,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.78),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(p1.dx + 6, p1.dy - tp.height / 2));
      }
    }

    if (activeIdx != null) {
      final c = _citiesData[activeIdx];
      final p0 = Offset(x(c.pop1980), y(c.ineq1980));
      final p1 = Offset(x(c.pop2015), y(c.ineq2015));
      final color = c.lessEqual ? _lessEqualColor : _moreEqualColor;

      _drawArrowArc(
        canvas,
        p0,
        p1,
        color,
        strokeWidth: 3,
        headSize: 9,
        showOriginDot: true,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${c.name} (1980 → 2015)',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final lx = (p1.dx + 8).clamp(
        4.0,
        math.max<double>(4, plotWidth - tp.width - 4),
      );
      final ly = (p1.dy - tp.height - 6).clamp(4.0, plotHeight - tp.height - 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(lx - 4, ly - 2, tp.width + 8, tp.height + 4),
          const Radius.circular(4),
        ),
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.92),
      );
      tp.paint(canvas, Offset(lx, ly));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InequalityChartPainter oldDelegate) =>
      filter != oldDelegate.filter ||
      showLabels != oldDelegate.showLabels ||
      colorScheme != oldDelegate.colorScheme;
}
