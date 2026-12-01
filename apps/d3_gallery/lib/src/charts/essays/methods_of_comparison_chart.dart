// Original code, not ported from D3: Methods of comparison, compared (@mbostock/methods-of-comparison-compared).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:flutter_d3_time_format_port/flutter_d3_time_format_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _ComparePoint(
  final DateTime date,
  final double a,
  final double b,
);

final List<_ComparePoint> _compareData = _buildCompareSeries();

List<_ComparePoint> _buildCompareSeries() {
  final out = <_ComparePoint>[];
  var a = 82.0;
  var b = 104.0;
  for (var i = 0; i < 60; i++) {
    final date = DateTime.utc(2020 + (i ~/ 12), (i % 12) + 1);
    final t = i / 59.0;
    a =
        82.0 * math.exp(0.72 * t) * (1 + 0.12 * math.sin(i * 0.35)) +
        6.0 * math.cos(i * 0.17);
    b =
        104.0 * math.exp(0.32 * t) * (1 + 0.10 * math.cos(i * 0.28 + 0.7)) -
        5.0 * math.sin(i * 0.22);
    out.add(_ComparePoint(date, a, b));
  }
  return out;
}

enum _ComparisonEncoding(final String label) {
  twoLines('Two lines (A & B)'),
  linearDiff('Linear difference (A − B)'),
  logRatio('Log ratio (A / B)'),
  indexedPct('Indexed % change'),
}

enum _ViewMode(final String label) {
  grid('2×2 Comparison grid'),
  focus('Focus single view'),
}

/// Live miniature thumbnail for the Methods of comparison gallery card.
class const MethodsOfComparisonThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MethodsOfComparisonThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ComparisonGridPainter(
        mode: _ViewMode.grid,
        focusedEncoding: _ComparisonEncoding.twoLines,
        baselineIndex: 0,
        hoveredIndex: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
    );
  }
}

/// Interactive Methods of comparison visual essay
/// (`@mbostock/methods-of-comparison-compared`).
class const MethodsOfComparisonPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MethodsOfComparisonPage].
  this;

  @override
  State<MethodsOfComparisonPage> createState() =>
      _MethodsOfComparisonPageState();
}

class _MethodsOfComparisonPageState() extends State<MethodsOfComparisonPage> {
  _ViewMode _mode = _ViewMode.grid;
  _ComparisonEncoding _focused = _ComparisonEncoding.logRatio;
  int _baselineIndex = 0;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  static final d3fmt.NumberFormat _valFmt = d3fmt.format('.1f');
  static final d3fmt.NumberFormat _diffFmt = d3fmt.format('+.1f');
  static final d3fmt.NumberFormat _ratioFmt = d3fmt.format('.2f');
  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('+.1%');
  static final TimeFormat _monthFmt = utcFormat('%b %Y');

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
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final m in _ViewMode.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _mode == m,
              onSelected: (_) => setState(() => _mode = m),
            ),
          if (_mode == _ViewMode.focus) ...[
            const SizedBox(width: 4),
            for (final enc in _ComparisonEncoding.values)
              ChoiceChip(
                label: Text(enc.label),
                selected: _focused == enc,
                onSelected: (_) => setState(() => _focused = enc),
              ),
          ],
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Index baseline',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _baselineIndex.toDouble(),
                  max: (_compareData.length - 1).toDouble(),
                  divisions: _compareData.length - 1,
                  onChanged: (v) => setState(() => _baselineIndex = v.round()),
                ),
              ),
              Text(
                _monthFmt(_compareData[_baselineIndex].date),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontFamily: 'monospace'),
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
              'Hover any panel to synchronize the vertical crosshair across '
              'all four comparison encodings. Drag the baseline slider to '
              'rebase the Indexed % chart.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final pt = _compareData[idx];
          final base = _compareData[_baselineIndex];
          final diff = pt.a - pt.b;
          final ratio = pt.a / pt.b;
          final idxA = pt.a / base.a - 1;
          final idxB = pt.b / base.b - 1;
          return Text(
            '${_monthFmt(pt.date)} · A=${_valFmt(pt.a)}, B=${_valFmt(pt.b)} · '
            'A−B=${_diffFmt(diff)} · A/B=${_ratioFmt(ratio)}× · '
            'Indexed: A ${_pctFmt(idxA)}, B ${_pctFmt(idxB)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);

          void locate(Offset pos) {
            final isGrid = _mode == _ViewMode.grid;
            final cols = isGrid ? 2 : 1;
            final cellW = size.width / cols;
            final localX = isGrid ? (pos.dx % cellW) : pos.dx;
            const mL = 48.0;
            const mR = 16.0;
            final plotW = math.max<double>(20, cellW - mL - mR);
            final t = ((localX - mL) / plotW).clamp(0.0, 1.0);
            _hoveredIndex.value = (t * (_compareData.length - 1)).round();
          }

          return MouseRegion(
            onHover: (e) => locate(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => locate(d.localPosition),
              onPanUpdate: (d) => locate(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ComparisonGridPainter(
                  mode: _mode,
                  focusedEncoding: _focused,
                  baselineIndex: _baselineIndex,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleUtc, scaleLinear, scaleLog), '
          'flutter_d3_axis_port, flutter_d3_shape_port (line, area), '
          'flutter_d3_format_port, and flutter_d3_time_format_port.',
    );
  }
}

class _ComparisonGridPainter({
  required final _ViewMode mode,
  required final _ComparisonEncoding focusedEncoding,
  required final int baselineIndex,
  required final ValueNotifier<int?>? hoveredIndex,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static const Color _colorA = Color(0xFF2563EB);
  static const Color _colorB = Color(0xFFEA580C);
  static const Color _posColor = Color(0xFF16A34A);
  static const Color _negColor = Color(0xFFDC2626);
  static final TimeFormat _yrFmt = utcFormat('%Y');

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredIndex?.value;
    if (mode == _ViewMode.focus && !compact) {
      _paintPanel(
        canvas: canvas,
        rect: Offset.zero & size,
        encoding: focusedEncoding,
        hovered: hovered,
      );
      return;
    }

    final halfW = size.width / 2;
    final halfH = size.height / 2;
    const encodings = _ComparisonEncoding.values;
    for (var i = 0; i < 4; i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final rect = Rect.fromLTWH(col * halfW, row * halfH, halfW, halfH);
      _paintPanel(
        canvas: canvas,
        rect: rect,
        encoding: encodings[i],
        hovered: hovered,
      );
    }

    // Crisp quadrant dividers.
    final divPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.75)
      ..strokeWidth = 1.0;
    canvas
      ..drawLine(Offset(halfW, 0), Offset(halfW, size.height), divPaint)
      ..drawLine(Offset(0, halfH), Offset(size.width, halfH), divPaint);
  }

  void _paintPanel({
    required Canvas canvas,
    required Rect rect,
    required _ComparisonEncoding encoding,
    required int? hovered,
  }) {
    final mL = compact ? 6.0 : 48.0;
    final mR = compact ? 6.0 : 16.0;
    final mT = compact ? 8.0 : 30.0;
    final mB = compact ? 6.0 : 28.0;

    final plotW = math.max<double>(16, rect.width - mL - mR);
    final plotH = math.max<double>(16, rect.height - mT - mB);

    final x = scaleUtc(
      domain: [_compareData.first.date, _compareData.last.date],
      range: [0, plotW],
    );

    canvas
      ..save()
      ..translate(rect.left, rect.top);

    if (!compact) {
      TextPainter(
          text: TextSpan(
            text: encoding.label,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(mL, 8));

      final xAxis = Axis.time(AxisOrientation.bottom, x)
        ..ticksCount(4)
        ..tickSizeOuter = 0
        ..tickFormat = _yrFmt.call;
      paintAxis(
        canvas,
        xAxis.layout(),
        origin: Offset(mL, mT + plotH),
        cache: axisCache,
        style: AxisStyle(
          domainColor: colorScheme.outlineVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      );
    }

    canvas
      ..save()
      ..translate(mL, mT);

    switch (encoding) {
      case _ComparisonEncoding.twoLines:
        final y = scaleLinear(domain: [60, 210], range: [plotH, 0]);
        _drawLinearYAxis(canvas, y, plotW, (v) => '${v.round()}');
        final lineA = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.a));
        final lineB = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.b));
        canvas
          ..drawPath(
            lineA.toUiPath(_compareData),
            Paint()
              ..color = _colorA
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.3 : 2.1,
          )
          ..drawPath(
            lineB.toUiPath(_compareData),
            Paint()
              ..color = _colorB
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.3 : 2.1,
          );
        if (hovered != null) {
          final pt = _compareData[hovered];
          _drawCrosshair(canvas, x(pt.date), plotH, [
            (y(pt.a), _colorA),
            (y(pt.b), _colorB),
          ]);
        }

      case _ComparisonEncoding.linearDiff:
        final y = scaleLinear(domain: [-55, 75], range: [plotH, 0]);
        _drawLinearYAxis(
          canvas,
          y,
          plotW,
          (v) => v == 0 ? '0' : (v > 0 ? '+${v.round()}' : '${v.round()}'),
        );
        final zeroY = y(0);
        // Diverging positive/negative areas around zero.
        final posArea = area<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y0 = ((_, _, _) => zeroY)
          ..y1 = ((d, _, _) => y(math.max(0.0, d.a - d.b)));
        final negArea = area<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y0 = ((_, _, _) => zeroY)
          ..y1 = ((d, _, _) => y(math.min(0.0, d.a - d.b)));
        final diffLine = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.a - d.b));
        canvas
          ..drawPath(
            posArea.toUiPath(_compareData),
            Paint()..color = _posColor.withValues(alpha: 0.22),
          )
          ..drawPath(
            negArea.toUiPath(_compareData),
            Paint()..color = _negColor.withValues(alpha: 0.22),
          )
          ..drawLine(
            Offset(0, zeroY),
            Offset(plotW, zeroY),
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.45)
              ..strokeWidth = 1.0,
          )
          ..drawPath(
            diffLine.toUiPath(_compareData),
            Paint()
              ..color = colorScheme.onSurface
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.2 : 1.9,
          );
        if (hovered != null) {
          final pt = _compareData[hovered];
          final d = pt.a - pt.b;
          _drawCrosshair(canvas, x(pt.date), plotH, [
            (y(d), d >= 0 ? _posColor : _negColor),
          ]);
        }

      case _ComparisonEncoding.logRatio:
        final y = scaleLog(domain: [0.5, 2.0], range: [plotH, 0]);
        if (!compact) {
          final yAxis = Axis.log(AxisOrientation.left, y)
            ..tickValues = const [0.5, 0.75, 1.0, 1.5, 2.0]
            ..tickSizeOuter = 0
            ..tickFormat = (v) => '$v×';
          paintAxis(
            canvas,
            yAxis.layout(),
            cache: axisCache,
            style: AxisStyle(
              showDomain: false,
              showTicks: false,
              gridColor: colorScheme.outlineVariant.withValues(alpha: 0.4),
              gridLength: plotW,
              labelStyle: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontFamily: 'monospace',
              ),
            ),
          );
        }
        final oneY = y(1.0);
        final ratioLine = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.a / d.b));
        canvas
          ..drawLine(
            Offset(0, oneY),
            Offset(plotW, oneY),
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.45)
              ..strokeWidth = 1.0,
          )
          ..drawPath(
            ratioLine.toUiPath(_compareData),
            Paint()
              ..color = colorScheme.tertiary
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.3 : 2.1,
          );
        if (hovered != null) {
          final pt = _compareData[hovered];
          _drawCrosshair(canvas, x(pt.date), plotH, [
            (y(pt.a / pt.b), colorScheme.tertiary),
          ]);
        }

      case _ComparisonEncoding.indexedPct:
        final base = _compareData[baselineIndex];
        var lo = -0.35;
        var hi = 0.65;
        for (final d in _compareData) {
          final pa = d.a / base.a - 1;
          final pb = d.b / base.b - 1;
          if (pa < lo) lo = pa;
          if (pb < lo) lo = pb;
          if (pa > hi) hi = pa;
          if (pb > hi) hi = pb;
        }
        final y = scaleLinear(
          domain: [lo - 0.08, hi + 0.08],
          range: [plotH, 0],
        );
        _drawLinearYAxis(
          canvas,
          y,
          plotW,
          (v) => '${v >= 0 ? '+' : ''}${(v * 100).round()}%',
        );
        final zeroY = y(0);
        final baseX = x(base.date);
        final lineA = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.a / base.a - 1));
        final lineB = line<_ComparePoint>()
          ..x = ((d, _, _) => x(d.date))
          ..y = ((d, _, _) => y(d.b / base.b - 1));
        canvas
          ..drawLine(
            Offset(0, zeroY),
            Offset(plotW, zeroY),
            Paint()
              ..color = colorScheme.onSurface.withValues(alpha: 0.4)
              ..strokeWidth = 1.0,
          )
          ..drawLine(
            Offset(baseX, 0),
            Offset(baseX, plotH),
            Paint()
              ..color = colorScheme.primary.withValues(alpha: 0.55)
              ..strokeWidth = 1.2,
          )
          ..drawPath(
            lineA.toUiPath(_compareData),
            Paint()
              ..color = _colorA
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.3 : 2.1,
          )
          ..drawPath(
            lineB.toUiPath(_compareData),
            Paint()
              ..color = _colorB
              ..style = PaintingStyle.stroke
              ..strokeWidth = compact ? 1.3 : 2.1,
          );
        if (hovered != null) {
          final pt = _compareData[hovered];
          _drawCrosshair(canvas, x(pt.date), plotH, [
            (y(pt.a / base.a - 1), _colorA),
            (y(pt.b / base.b - 1), _colorB),
          ]);
        }
    }

    canvas
      ..restore()
      ..restore();
  }

  void _drawLinearYAxis(
    Canvas canvas,
    ScaleLinear<double> y,
    double plotW,
    String Function(num) fmt,
  ) {
    if (compact) return;
    final yAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(4)
      ..tickSizeOuter = 0
      ..tickFormat = fmt;
    paintAxis(
      canvas,
      yAxis.layout(),
      cache: axisCache,
      style: AxisStyle(
        showDomain: false,
        showTicks: false,
        gridColor: colorScheme.outlineVariant.withValues(alpha: 0.4),
        gridLength: plotW,
        labelStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 10,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  void _drawCrosshair(
    Canvas canvas,
    double cx,
    double plotH,
    List<(double, Color)> dots,
  ) {
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, plotH),
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: 0.32)
        ..strokeWidth = 1.0,
    );
    for (final (cy, c) in dots) {
      canvas
        ..drawCircle(
          Offset(cx, cy),
          4.5,
          Paint()..color = colorScheme.surfaceContainerLowest,
        )
        ..drawCircle(Offset(cx, cy), 3.1, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(covariant _ComparisonGridPainter oldDelegate) =>
      mode != oldDelegate.mode ||
      focusedEncoding != oldDelegate.focusedEncoding ||
      baselineIndex != oldDelegate.baselineIndex ||
      colorScheme != oldDelegate.colorScheme;
}
