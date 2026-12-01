// Original code, not ported from D3: Diverging bar chart example (@d3/diverging-bar-chart/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _StateChangeDatum(
  final String code,
  final String name,
  final int pop2010,
  final int pop2019,
) {
  int get absoluteChange => pop2019 - pop2010;
  double get relativeChange => (pop2019 - pop2010) / pop2010;
}

/// Representative US state population counts 2010 vs 2019 (US Census).
const List<_StateChangeDatum> _stateChanges = [
  _StateChangeDatum('UT', 'Utah', 2763885, 3205958),
  _StateChangeDatum('TX', 'Texas', 25145561, 28995881),
  _StateChangeDatum('ID', 'Idaho', 1567582, 1787065),
  _StateChangeDatum('CO', 'Colorado', 5029196, 5758736),
  _StateChangeDatum('NV', 'Nevada', 2700551, 3080156),
  _StateChangeDatum('FL', 'Florida', 18801310, 21477737),
  _StateChangeDatum('WA', 'Washington', 6724540, 7614893),
  _StateChangeDatum('AZ', 'Arizona', 6392017, 7278717),
  _StateChangeDatum('SC', 'South Carolina', 4625364, 5148714),
  _StateChangeDatum('NC', 'North Carolina', 9535483, 10488084),
  _StateChangeDatum('OR', 'Oregon', 3831074, 4217737),
  _StateChangeDatum('GA', 'Georgia', 9687653, 10617423),
  _StateChangeDatum('TN', 'Tennessee', 6346105, 6829174),
  _StateChangeDatum('VA', 'Virginia', 8001024, 8535519),
  _StateChangeDatum('CA', 'California', 37253956, 39512223),
  _StateChangeDatum('MA', 'Massachusetts', 6547629, 6892503),
  _StateChangeDatum('OH', 'Ohio', 11536504, 11689100),
  _StateChangeDatum('PA', 'Pennsylvania', 12702379, 12801989),
  _StateChangeDatum('MI', 'Michigan', 9883640, 9986857),
  _StateChangeDatum('NY', 'New York', 19378102, 19453561),
  _StateChangeDatum('VT', 'Vermont', 625741, 623989),
  _StateChangeDatum('CT', 'Connecticut', 3574097, 3565287),
  _StateChangeDatum('MS', 'Mississippi', 2967297, 2976149),
  _StateChangeDatum('IL', 'Illinois', 12830632, 12671821),
  _StateChangeDatum('WV', 'West Virginia', 1852994, 1792147),
];

enum _DivergingMetric(final String label) {
  relative('Relative (%)'),
  absolute('Absolute (people)'),
}

List<_StateChangeDatum> _sortedChanges(_DivergingMetric metric) {
  final list = List<_StateChangeDatum>.of(_stateChanges);
  if (metric == _DivergingMetric.relative) {
    list.sort((a, b) => b.relativeChange.compareTo(a.relativeChange));
  } else {
    list.sort((a, b) => b.absoluteChange.compareTo(a.absoluteChange));
  }
  return list;
}

/// Live miniature thumbnail for the Diverging bar chart gallery card.
class const DivergingBarThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [DivergingBarThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DivergingBarThumbnailPainter(axisColor: scheme.outlineVariant),
    );
  }
}

class _DivergingBarThumbnailPainter({required final Color axisColor})
    extends CustomPainter {
  static final List<Color> _rdBu3 = schemeRdBu[3]!.toUiColors();
  static const List<double> _sample = [
    0.16,
    0.15,
    0.14,
    0.12,
    0.10,
    0.07,
    0.04,
    0.01,
    -0.01,
    -0.02,
    -0.05,
    -0.09,
    -0.13,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 8.0;
    final w = math.max<double>(1, size.width - padX * 2);
    final h = math.max<double>(1, size.height - padY * 2);

    final x = scaleLinear(domain: [-0.16, 0.18], range: [padX, padX + w]);
    final y = scaleBand<int>(
      domain: [for (var i = 0; i < _sample.length; i++) i],
      range: [padY, padY + h],
    )..padding = 0.2;

    final zeroX = x(0);
    final bh = y.bandwidth;
    final negPaint = Paint()..color = _rdBu3[0];
    final posPaint = Paint()..color = _rdBu3[2];

    for (var i = 0; i < _sample.length; i++) {
      final v = _sample[i];
      final by = y(i);
      if (by == null) continue;
      final vx = x(v);
      final left = math.min<double>(zeroX, vx);
      final right = math.max<double>(zeroX, vx);
      canvas.drawRect(
        Rect.fromLTRB(left, by, right, by + bh),
        v >= 0 ? posPaint : negPaint,
      );
    }

    canvas.drawLine(
      Offset(zeroX, padY),
      Offset(zeroX, padY + h),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _DivergingBarThumbnailPainter oldDelegate) =>
      axisColor != oldDelegate.axisColor;
}

/// Interactive Diverging bar chart visualization (`@d3/diverging-bar-chart/2`).
class const DivergingBarPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [DivergingBarPage].
  this;

  @override
  State<DivergingBarPage> createState() => _DivergingBarPageState();
}

class _DivergingBarPageState() extends State<DivergingBarPage> {
  _DivergingMetric _metric = _DivergingMetric.relative;
  final ValueNotifier<String?> _hoveredState = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _relFmt = d3fmt.format('+.1%');
  final d3fmt.NumberFormat _absFmt = d3fmt.format('+,d');
  final d3fmt.NumberFormat _popFmt = d3fmt.format(',d');

  @override
  void dispose() {
    _hoveredState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _sortedChanges(_metric);
    final scheme = Theme.of(context).colorScheme;
    final byCode = <String, _StateChangeDatum>{for (final d in data) d.code: d};

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 540,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Metric',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final metric in _DivergingMetric.values)
            ChoiceChip(
              label: Text(metric.label),
              selected: _metric == metric,
              onSelected: (_) => setState(() => _metric = metric),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredState,
        builder: (context, code, _) {
          if (code == null) {
            return Text(
              'Hover or tap any state to compare 2010–2019 population change '
              '(blue = growth, coral-red = decline).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final d = byCode[code];
          if (d == null) return const SizedBox.shrink();
          final rdBu = schemeRdBu[3]!.toUiColors();
          final valueColor = d.absoluteChange >= 0 ? rdBu[2] : rdBu[0];
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${d.name} (${d.code})',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${_relFmt(d.relativeChange)}  (${_absFmt(d.absoluteChange)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_popFmt(d.pop2010)} → ${_popFmt(d.pop2019)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          void updateHover(Offset localPosition) {
            const top = 36.0;
            const bottom = 14.0;
            final plotH = math.max<double>(1, size.height - top - bottom);
            final y = scaleBand<String>(
              domain: [for (final d in data) d.code],
              range: [top, top + plotH],
            )..padding = 0.16;
            final step = y.step;
            if (step <= 0 ||
                localPosition.dy < top ||
                localPosition.dy > top + plotH) {
              _hoveredState.value = null;
              return;
            }
            final idx = ((localPosition.dy - top) / step).floor().clamp(
              0,
              data.length - 1,
            );
            _hoveredState.value = data[idx].code;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredState.value = null,
            child: GestureDetector(
              onTapDown: (d) => updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _DivergingBarPainter(
                  data: data,
                  metric: _metric,
                  hoveredState: _hoveredState,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port (Axis.linear top, Axis.band left), '
          'flutter_d3_scale_chromatic_port (schemeRdBu), and '
          "flutter_d3_format_port (format('+.1%') / format('+,d')).",
    );
  }
}

class _DivergingBarPainter({
  required final List<_StateChangeDatum> data,
  required final _DivergingMetric metric,
  required final ValueNotifier<String?> hoveredState,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hoveredState);

  static final List<Color> _rdBu3 = schemeRdBu[3]!.toUiColors();
  static final d3fmt.NumberFormat _relTickFmt = d3fmt.format('+.0%');
  static final d3fmt.NumberFormat _relBarFmt = d3fmt.format('+.1%');
  static final d3fmt.NumberFormat _absTickFmt = d3fmt.format('+.2s');
  static final d3fmt.NumberFormat _absBarFmt = d3fmt.format('+,d');

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 108.0;
    const marginRight = 76.0;
    const marginTop = 36.0;
    const marginBottom = 14.0;

    final plotW = math.max<double>(40, size.width - marginLeft - marginRight);
    final plotH = math.max<double>(40, size.height - marginTop - marginBottom);

    double valueOf(_StateChangeDatum d) => metric == _DivergingMetric.relative
        ? d.relativeChange
        : d.absoluteChange.toDouble();

    var minVal = 0.0;
    var maxVal = 0.0;
    for (final d in data) {
      final v = valueOf(d);
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }

    final x = scaleLinear(domain: [minVal, maxVal], range: [0, plotW])..nice();
    final y = scaleBand<String>(
      domain: [for (final d in data) d.name],
      range: [0, plotH],
    )..padding = 0.16;

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.7);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final topAxis = Axis.linear(AxisOrientation.top, x)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = (v) =>
          metric == _DivergingMetric.relative ? _relTickFmt(v) : _absTickFmt(v);

    final leftAxis = Axis.band<String>(AxisOrientation.left, y)
      ..tickSizeOuter = 0;

    paintAxis(
      canvas,
      topAxis.layout(),
      origin: const Offset(marginLeft, marginTop),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotH,
      ),
    );

    final zeroX = marginLeft + x(0);
    final hovered = hoveredState.value;
    final bh = y.bandwidth;
    final negColor = _rdBu3[0];
    final posColor = _rdBu3[2];
    final barPaint = Paint()..style = PaintingStyle.fill;
    final barLabelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.82),
      fontSize: 10,
      fontFamily: 'monospace',
    );

    for (final d in data) {
      final by = y(d.name);
      if (by == null) continue;
      final v = valueOf(d);
      final vx = marginLeft + x(v);
      final isPos = v >= 0;
      final baseColor = isPos ? posColor : negColor;
      final isHovered = hovered == d.code;
      barPaint.color = isHovered
          ? baseColor
          : hovered == null
          ? baseColor.withValues(alpha: 0.9)
          : baseColor.withValues(alpha: 0.35);

      final left = math.min<double>(zeroX, vx);
      final right = math.max<double>(zeroX, vx);
      final rect = Rect.fromLTRB(
        left,
        marginTop + by,
        math.max<double>(left + 1, right),
        marginTop + by + bh,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: isPos ? Radius.zero : const Radius.circular(3),
          bottomLeft: isPos ? Radius.zero : const Radius.circular(3),
          topRight: isPos ? const Radius.circular(3) : Radius.zero,
          bottomRight: isPos ? const Radius.circular(3) : Radius.zero,
        ),
        barPaint,
      );

      final text = metric == _DivergingMetric.relative
          ? _relBarFmt(v)
          : _absBarFmt(d.absoluteChange);
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: isHovered
              ? barLabelStyle.copyWith(fontWeight: FontWeight.w700)
              : barLabelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final textY = marginTop + by + (bh - tp.height) / 2;
      final textX = isPos ? right + 5 : left - tp.width - 5;
      if (textX >= marginLeft + 2 && textX + tp.width <= size.width - 4) {
        tp.paint(canvas, Offset(textX, textY));
      }
    }

    // Crisp zero baseline.
    canvas.drawLine(
      Offset(zeroX, marginTop),
      Offset(zeroX, marginTop + plotH),
      Paint()
        ..color = domainColor
        ..strokeWidth = 1.4,
    );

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
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _DivergingBarPainter oldDelegate) =>
      data != oldDelegate.data ||
      metric != oldDelegate.metric ||
      colorScheme != oldDelegate.colorScheme;
}
