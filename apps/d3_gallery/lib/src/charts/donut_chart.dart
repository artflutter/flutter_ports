// Original code, not ported from D3: Donut chart example (@d3/donut-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _AgeSlice(final String ageGroup, final int population);

/// U.S. population by age bracket (inspired by `@d3/donut-chart/2`).
const List<_AgeSlice> _agePopulation = [
  _AgeSlice('<5', 19912018),
  _AgeSlice('5–9', 20501982),
  _AgeSlice('10–14', 20679786),
  _AgeSlice('15–19', 21354481),
  _AgeSlice('20–24', 22604232),
  _AgeSlice('25–29', 21698010),
  _AgeSlice('30–34', 21183639),
  _AgeSlice('35–39', 19855782),
  _AgeSlice('40–44', 20796128),
  _AgeSlice('45–49', 21370368),
  _AgeSlice('50–54', 22525490),
  _AgeSlice('55–59', 21001947),
  _AgeSlice('60–64', 18415681),
  _AgeSlice('65–69', 14547446),
  _AgeSlice('70–74', 10587721),
  _AgeSlice('75–79', 7730129),
  _AgeSlice('80+', 11792978),
];

final int _totalPopulation = _agePopulation.fold<int>(
  0,
  (sum, d) => sum + d.population,
);

List<Color> _spectralColors(int count) {
  final interp = interpolateSpectral.toUiColorInterpolator();
  return List<Color>.generate(
    count,
    (i) => interp(0.08 + 0.84 * (i / math.max(1, count - 1))),
    growable: false,
  );
}

/// Live miniature thumbnail for the Donut chart gallery card.
class const DonutChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DonutChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DonutThumbnailPainter());
  }
}

class _DonutThumbnailPainter() extends CustomPainter {
  static final List<Color> _colors = _spectralColors(_agePopulation.length);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.44;
    final pieGen = pie<_AgeSlice>()
      ..value = ((d, _, _) => d.population.toDouble())
      ..sort = null
      ..padAngleConst(0.015);
    final arcs = pieGen(_agePopulation);
    final arcGen = arc<PieArc<_AgeSlice>>()
      ..innerRadiusConst(radius * 0.58)
      ..outerRadiusConst(radius);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < arcs.length; i++) {
      final a = arcs[i];
      arcGen
        ..startAngleConst(a.startAngle)
        ..endAngleConst(a.endAngle)
        ..padAngleConst(a.padAngle);
      paint.color = _colors[i];
      canvas.drawPath(arcGen.toUiPath(a), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DonutThumbnailPainter oldDelegate) => false;
}

/// Interactive Donut / Pie chart visualization (`@d3/donut-chart/2`).
class const DonutChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DonutChartPage].
  this;

  @override
  State<DonutChartPage> createState() => _DonutChartPageState();
}

class _DonutChartPageState() extends State<DonutChartPage> {
  double _innerRatio = 0.62;
  bool _padded = true;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _popFmt = d3fmt.format(',');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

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
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Inner radius',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _innerRatio,
                  max: 0.78,
                  onChanged: (v) => setState(() => _innerRatio = v),
                ),
              ),
              Text(
                '${(_innerRatio * 100).round()}%',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Pad angle'),
            selected: _padded,
            onSelected: (v) => setState(() => _padded = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover or tap any age slice to inspect population share '
              '(total ${_popFmt(_totalPopulation)}).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final slice = _agePopulation[idx];
          final share = slice.population / _totalPopulation;
          return Row(
            children: [
              Text(
                'Ages ${slice.ageGroup}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Text(
                '${_popFmt(slice.population)} (${_pctFmt(share)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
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
          final pieGen = pie<_AgeSlice>()
            ..value = ((d, _, _) => d.population.toDouble())
            ..sort = null
            ..padAngleConst(_padded ? 0.012 : 0);
          final arcs = pieGen(_agePopulation);

          void hitTest(Offset local) {
            final cx = size.width / 2;
            final cy = size.height / 2;
            final dx = local.dx - cx;
            final dy = local.dy - cy;
            final r = math.sqrt(dx * dx + dy * dy);
            final outerR = math.min(size.width, size.height) * 0.42;
            final innerR = outerR * _innerRatio;
            if (r < innerR || r > outerR + 10) {
              _hoveredIndex.value = null;
              return;
            }
            // D3 angles start at 12 o'clock (0) and proceed clockwise.
            var angle = math.atan2(dy, dx) + math.pi / 2;
            if (angle < 0) angle += math.pi * 2;
            for (var i = 0; i < arcs.length; i++) {
              if (angle >= arcs[i].startAngle && angle <= arcs[i].endAngle) {
                _hoveredIndex.value = i;
                return;
              }
            }
            _hoveredIndex.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _DonutChartPainter(
                  arcs: arcs,
                  innerRatio: _innerRatio,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (pie, arc, ArcUiPath.toUiPath), '
          'flutter_d3_scale_chromatic_port (interpolateSpectral), and '
          'flutter_d3_format_port.',
    );
  }
}

class _DonutChartPainter({
  required final List<PieArc<_AgeSlice>> arcs,
  required final double innerRatio,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final List<Color> _colors = _spectralColors(_agePopulation.length);
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.42;
    final innerR = outerR * innerRatio;
    final hovered = hoveredIndex.value;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final arcGen = arc<PieArc<_AgeSlice>>();
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < arcs.length; i++) {
      final a = arcs[i];
      final isHovered = hovered == i;
      arcGen
        ..innerRadiusConst(innerR)
        ..outerRadiusConst(isHovered ? outerR + 8 : outerR)
        ..startAngleConst(a.startAngle)
        ..endAngleConst(a.endAngle)
        ..padAngleConst(a.padAngle)
        ..cornerRadiusConst(3);

      final color = _colors[i];
      paint.color = hovered != null && !isHovered
          ? color.withValues(alpha: 0.45)
          : color;
      canvas.drawPath(arcGen.toUiPath(a), paint);

      // Draw crisp slice label when wide enough.
      if (a.endAngle - a.startAngle > 0.22) {
        final (lx, ly) = arcGen.centroid(a);
        final tp = TextPainter(
          text: TextSpan(
            text: a.data.ageGroup,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(lx - tp.width / 2, ly - tp.height / 2));
      }
    }

    // Center KPI readout when donut hole is large enough.
    if (innerR > 48) {
      final title = hovered == null
          ? 'Total'
          : 'Ages ${_agePopulation[hovered].ageGroup}';
      final value = hovered == null
          ? '316.5M'
          : _pctFmt(_agePopulation[hovered].population / _totalPopulation);

      final titleTp = TextPainter(
        text: TextSpan(
          text: title,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final valTp = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      titleTp.paint(canvas, Offset(-titleTp.width / 2, -valTp.height / 2 - 12));
      valTp.paint(canvas, Offset(-valTp.width / 2, -valTp.height / 2 + 6));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      arcs != oldDelegate.arcs ||
      innerRatio != oldDelegate.innerRatio ||
      colorScheme != oldDelegate.colorScheme;
}
