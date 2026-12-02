// Original code, not ported from D3: Pie chart example (@d3/pie-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _AgeSlice(final String ageGroup, final int population);

/// U.S. population by age group (matching `@d3/pie-chart/2`).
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

enum _PieSortMode(final String label) {
  natural('Natural order'),
  byPopulation('By population'),
}

List<Color> _spectralColors(int count) {
  final interp = interpolateSpectral.toUiColorInterpolator();
  return List<Color>.generate(
    count,
    (i) => interp(0.08 + 0.84 * (i / math.max(1, count - 1))),
    growable: false,
  );
}

List<PieArc<_AgeSlice>> _buildPieArcs(_PieSortMode sortMode) {
  final pieGen = pie<_AgeSlice>()
    ..value = ((d, _, _) => d.population.toDouble());
  if (sortMode == _PieSortMode.natural) {
    pieGen.sort = null;
  } else {
    pieGen.sortValues = shapeDescending;
  }
  return pieGen(_agePopulation);
}

/// Live miniature thumbnail for the Pie chart gallery card.
class const PieChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PieChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PieThumbnailPainter(
        strokeColor: scheme.surfaceContainerLowest,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _PieThumbnailPainter({
  required final Color strokeColor,

  /// The device pixel ratio of the view: the slice outline is a hairline
  /// whose alpha keeps the ink of its logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _colors = _spectralColors(_agePopulation.length);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.44;
    final arcs = _buildPieArcs(_PieSortMode.natural);
    final arcGen = arc<PieArc<_AgeSlice>>()
      ..innerRadiusConst(0)
      ..outerRadiusConst(radius);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old 1 logical px stroke.
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor.withValues(
        alpha: (strokeColor.a * devicePixelRatio).clamp(0.0, 1.0),
      )
      ..strokeWidth = 0;

    for (var i = 0; i < arcs.length; i++) {
      final a = arcs[i];
      arcGen
        ..startAngleConst(a.startAngle)
        ..endAngleConst(a.endAngle)
        ..padAngleConst(a.padAngle);
      final path = arcGen.toUiPath(a);
      fillPaint.color = _colors[i];
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PieThumbnailPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Pie chart visualization (`@d3/pie-chart/2`).
class const PieChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PieChartPage].
  this;

  @override
  State<PieChartPage> createState() => _PieChartPageState();
}

class _PieChartPageState() extends State<PieChartPage> {
  _PieSortMode _sortMode = _PieSortMode.natural;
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
    final arcs = _buildPieArcs(_sortMode);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Slice order',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _PieSortMode.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _sortMode == mode,
              onSelected: (_) => setState(() => _sortMode = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Hover or tap any slice to inspect U.S. population share '
              '(total ${_popFmt(_totalPopulation)}).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final slice = _agePopulation[idx];
          final share = slice.population / _totalPopulation;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Ages ${slice.ageGroup}',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                _popFmt(slice.population),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '(${_pctFmt(share)} of total)',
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
            final cx = size.width / 2;
            final cy = size.height / 2;
            final dx = local.dx - cx;
            final dy = local.dy - cy;
            final r = math.sqrt(dx * dx + dy * dy);
            final outerR = math.min(size.width, size.height) * 0.43;
            if (r > outerR + 12) {
              _hoveredIndex.value = null;
              return;
            }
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
                painter: _PieChartPainter(
                  arcs: arcs,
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
          'flutter_d3_format_port (format).',
    );
  }
}

class _PieChartPainter({
  required final List<PieArc<_AgeSlice>> arcs,
  required final ValueNotifier<int?> hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final List<Color> _colors = _spectralColors(_agePopulation.length);
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.43;
    final labelR = outerR * 0.72;
    final hovered = hoveredIndex.value;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final arcGen = arc<PieArc<_AgeSlice>>()..innerRadiusConst(0);
    final labelArc = arc<PieArc<_AgeSlice>>()
      ..innerRadiusConst(labelR)
      ..outerRadiusConst(labelR);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.surfaceContainerLowest
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;

    for (var i = 0; i < arcs.length; i++) {
      final a = arcs[i];
      final isHovered = hovered == i;
      arcGen
        ..outerRadiusConst(isHovered ? outerR + 10 : outerR)
        ..startAngleConst(a.startAngle)
        ..endAngleConst(a.endAngle)
        ..padAngleConst(a.padAngle);

      final color = _colors[i];
      fillPaint.color = hovered != null && !isHovered
          ? color.withValues(alpha: 0.45)
          : color;
      final path = arcGen.toUiPath(a);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);
    }

    // Draw age group and percentage labels on slices wide enough to fit.
    for (var i = 0; i < arcs.length; i++) {
      final a = arcs[i];
      final span = a.endAngle - a.startAngle;
      if (span < 0.22) continue;

      final isHovered = hovered == i;
      final lr = isHovered ? labelR + 6 : labelR;
      labelArc
        ..innerRadiusConst(lr)
        ..outerRadiusConst(lr)
        ..startAngleConst(a.startAngle)
        ..endAngleConst(a.endAngle);
      final (lx, ly) = labelArc.centroid(a);

      final share = _pctFmt(a.data.population / _totalPopulation);
      final labelTp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: a.data.ageGroup,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (span > 0.28)
              TextSpan(
                text: '\n$share',
                style: const TextStyle(
                  color: Color(0xCC111827),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      labelTp.paint(
        canvas,
        Offset(lx - labelTp.width / 2, ly - labelTp.height / 2),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) =>
      arcs != oldDelegate.arcs || colorScheme != oldDelegate.colorScheme;
}
