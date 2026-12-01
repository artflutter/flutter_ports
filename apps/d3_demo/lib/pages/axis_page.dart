// Original code, not ported from D3: interactive 4-orientation d3-axis studio.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

/// Available primary X-axis scale types in the `d3-axis` studio.
enum AxisScaleKind(
  /// Display label for the scale selector chip.
  final String label,
) {
  /// Linear continuous scale (`scaleLinear`).
  linear('Linear'),

  /// Base-10 logarithmic scale (`scaleLog`).
  log('Log'),

  /// Square-root power scale (`scaleSqrt`).
  sqrt('Sqrt'),

  /// UTC calendar time scale (`scaleUtc`).
  time('Time'),

  /// Band scale with automatic tick centering (`scaleBand`).
  band('Band'),

  /// Point scale with zero bandwidth (`scalePoint`).
  point('Point'),
}

/// Focused state controller for [AxisDemoPage].
///
/// Each parameter lives in its own [ValueNotifier], and every update bumps
/// [revision] so [CustomPainter] repaints inside a [RepaintBoundary] without
/// calling `setState` on the page.
final class AxisDemoController() {
  /// Creates an [AxisDemoController] with default linear studio settings.
  this;

  /// Active scale type for the chart axes.
  final ValueNotifier<AxisScaleKind> scaleKind = ValueNotifier<AxisScaleKind>(
    AxisScaleKind.linear,
  );

  /// Target tick count for continuous/time scales (`2..16`).
  final ValueNotifier<double> tickCount = ValueNotifier<double>(6);

  /// Inner tick mark length (`0..16`).
  final ValueNotifier<double> tickSizeInner = ValueNotifier<double>(6);

  /// Outer domain end-cap length (`0..16`).
  final ValueNotifier<double> tickSizeOuter = ValueNotifier<double>(6);

  /// Gap between inner ticks and tick labels (`0..16`).
  final ValueNotifier<double> tickPadding = ValueNotifier<double>(4);

  /// Domain zoom multiplier (`0.25..4.0`).
  final ValueNotifier<double> domainZoom = ValueNotifier<double>(1);

  /// Horizontal domain pan offset adjusted by dragging directly on the chart
  /// canvas (`-1.0..1.0` normalized fraction of domain span).
  final ValueNotifier<double> domainPan = ValueNotifier<double>(0);

  /// Whether inward gridlines are drawn across the plot frame.
  final ValueNotifier<bool> showGridlines = ValueNotifier<bool>(true);

  /// Monotonic repaint counter listened to by [_AxisStudioPainter].
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Live summary of the active bottom/left axis tick counts and SVG domain
  /// path string, updated on paint and scoped to a narrow readout builder.
  final ValueNotifier<String> summary = ValueNotifier<String>(
    'Bottom ticks: — · Left ticks: —',
  );

  /// Shared [AxisPaintCache] reused across every frame so `TextPainter`,
  /// `Paint`, and `Path` objects are never reallocated on steady-state frames.
  final AxisPaintCache paintCache = AxisPaintCache();

  /// Selects a new [kind] and repaints the canvas.
  void selectScale(AxisScaleKind kind) {
    if (scaleKind.value == kind) return;
    scaleKind.value = kind;
    domainPan.value = 0;
    revision.value++;
  }

  /// Sets target tick count and repaints the canvas.
  void setTickCount(double value) {
    final v = value.clamp(2.0, 16.0);
    if (tickCount.value == v) return;
    tickCount.value = v;
    revision.value++;
  }

  /// Sets inner tick mark length and repaints the canvas.
  void setTickSizeInner(double value) {
    final v = value.clamp(0.0, 16.0);
    if (tickSizeInner.value == v) return;
    tickSizeInner.value = v;
    revision.value++;
  }

  /// Sets outer tick end-cap length and repaints the canvas.
  void setTickSizeOuter(double value) {
    final v = value.clamp(0.0, 16.0);
    if (tickSizeOuter.value == v) return;
    tickSizeOuter.value = v;
    revision.value++;
  }

  /// Sets padding between ticks and labels and repaints the canvas.
  void setTickPadding(double value) {
    final v = value.clamp(0.0, 16.0);
    if (tickPadding.value == v) return;
    tickPadding.value = v;
    revision.value++;
  }

  /// Sets domain zoom factor and repaints the canvas.
  void setDomainZoom(double value) {
    final v = value.clamp(0.25, 4.0);
    if (domainZoom.value == v) return;
    domainZoom.value = v;
    revision.value++;
  }

  /// Sets normalized domain pan offset and repaints the canvas (rebuilds zero
  /// chips and zero sliders).
  void setDomainPan(double value) {
    final v = value.clamp(-1.0, 1.0);
    if (domainPan.value == v) return;
    domainPan.value = v;
    revision.value++;
  }

  /// Toggles inward chart gridlines and repaints the canvas.
  void setShowGridlines({required bool value}) {
    if (showGridlines.value == value) return;
    showGridlines.value = value;
    revision.value++;
  }

  /// Disposes all internal [ValueNotifier]s.
  void dispose() {
    scaleKind.dispose();
    tickCount.dispose();
    tickSizeInner.dispose();
    tickSizeOuter.dispose();
    tickPadding.dispose();
    domainZoom.dispose();
    domainPan.dispose();
    showGridlines.dispose();
    revision.dispose();
    summary.dispose();
    paintCache.clear();
  }
}

/// Interactive 4-orientation `d3-axis` studio page for `apps/d3_demo`.
class const AxisDemoPage({
  /// Optional external controller (used by widget tests and benchmarks).
  final AxisDemoController? controller,
  super.key,
}) extends StatefulWidget {
  /// Creates the `d3-axis` interactive demo page.
  this;

  @override
  State<AxisDemoPage> createState() => _AxisDemoPageState();
}

class _AxisDemoPageState() extends State<AxisDemoPage> {
  late final AxisDemoController _controller =
      widget.controller ?? AxisDemoController();
  late final bool _ownsController = widget.controller == null;

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '4-Orientation Chart Axis Studio & Canvas Renderer',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Live axisTop, axisRight, axisBottom, and axisLeft painted '
                'directly onto Flutter Canvas with cached TextPainters and '
                'zero full-page rebuilds while scrubbing sliders.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Scale selector chips — rebuilds ONLY on scale change.
                      _ScaleChipBar(
                        key: const ValueKey('axis.scaleBar'),
                        controller: _controller,
                      ),
                      const SizedBox(height: 14),
                      // Isolated RepaintBoundary wrapping the 4-axis Canvas.
                      GestureDetector(
                        key: const ValueKey('axis.canvasGesture'),
                        onHorizontalDragUpdate: (details) {
                          final delta = details.delta.dx / 400.0;
                          _controller.setDomainPan(
                            _controller.domainPan.value - delta,
                          );
                        },
                        child: RepaintBoundary(
                          key: const ValueKey('axis.boundary'),
                          child: SizedBox(
                            height: 340,
                            width: double.infinity,
                            child: CustomPaint(
                              key: const ValueKey('axis.canvas'),
                              painter: _AxisStudioPainter(
                                controller: _controller,
                                colorScheme: scheme,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Scoped live readout for tick counts & SVG domainPath().
                      ValueListenableBuilder<String>(
                        valueListenable: _controller.summary,
                        builder: (context, text, _) => Text(
                          text,
                          key: const ValueKey('axis.readout'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                key: const ValueKey('axis.controls'),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            'Axis Controls',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: _controller.showGridlines,
                            builder: (context, enabled, _) => FilterChip(
                              key: const ValueKey('axis.gridlines'),
                              label: const Text('Gridlines'),
                              selected: enabled,
                              onSelected: (v) =>
                                  _controller.setShowGridlines(value: v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final twoCol = constraints.maxWidth >= 600;
                          final sliders = <Widget>[
                            _ScopedSlider(
                              sliderKey: const ValueKey('axis.slider.ticks'),
                              readoutKey: const ValueKey('axis.readout.ticks'),
                              label: 'Tick count',
                              listenable: _controller.tickCount,
                              min: 2,
                              max: 16,
                              divisions: 14,
                              format: (v) => '${v.round()}',
                              onChanged: _controller.setTickCount,
                            ),
                            _ScopedSlider(
                              sliderKey: const ValueKey('axis.slider.zoom'),
                              readoutKey: const ValueKey('axis.readout.zoom'),
                              label: 'Domain zoom',
                              listenable: _controller.domainZoom,
                              min: 0.25,
                              max: 4,
                              format: (v) => '${v.toStringAsFixed(2)}×',
                              onChanged: _controller.setDomainZoom,
                            ),
                            _ScopedSlider(
                              sliderKey: const ValueKey('axis.slider.inner'),
                              readoutKey: const ValueKey('axis.readout.inner'),
                              label: 'Inner tick size',
                              listenable: _controller.tickSizeInner,
                              min: 0,
                              max: 16,
                              divisions: 16,
                              format: (v) => '${v.toStringAsFixed(0)} px',
                              onChanged: _controller.setTickSizeInner,
                            ),
                            _ScopedSlider(
                              sliderKey: const ValueKey('axis.slider.outer'),
                              readoutKey: const ValueKey('axis.readout.outer'),
                              label: 'Outer tick size',
                              listenable: _controller.tickSizeOuter,
                              min: 0,
                              max: 16,
                              divisions: 16,
                              format: (v) => '${v.toStringAsFixed(0)} px',
                              onChanged: _controller.setTickSizeOuter,
                            ),
                            _ScopedSlider(
                              sliderKey: const ValueKey('axis.slider.padding'),
                              readoutKey: const ValueKey(
                                'axis.readout.padding',
                              ),
                              label: 'Tick padding',
                              listenable: _controller.tickPadding,
                              min: 0,
                              max: 16,
                              divisions: 16,
                              format: (v) => '${v.toStringAsFixed(0)} px',
                              onChanged: _controller.setTickPadding,
                            ),
                          ];
                          if (!twoCol) {
                            return Column(children: sliders);
                          }
                          return Wrap(
                            spacing: 24,
                            runSpacing: 4,
                            children: [
                              for (final s in sliders)
                                SizedBox(
                                  width: (constraints.maxWidth - 24) / 2,
                                  child: s,
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _ScaleChipBar({
  required final AxisDemoController controller,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AxisScaleKind>(
    valueListenable: controller.scaleKind,
    builder: (context, selected, _) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in AxisScaleKind.values)
          ChoiceChip(
            key: ValueKey('axis.scale.${kind.name}'),
            label: Text(kind.label),
            selected: selected == kind,
            onSelected: (_) => controller.selectScale(kind),
          ),
      ],
    ),
  );
}

class const _ScopedSlider({
  required final Key sliderKey,
  required final Key readoutKey,
  required final String label,
  required final ValueNotifier<double> listenable,
  required final double min,
  required final double max,
  required final String Function(double) format,
  required final ValueChanged<double> onChanged,
  final int? divisions,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final mono = style?.copyWith(fontFamily: 'monospace');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            ValueListenableBuilder<double>(
              valueListenable: listenable,
              builder: (context, value, _) =>
                  Text(format(value), key: readoutKey, style: mono),
            ),
          ],
        ),
        ValueListenableBuilder<double>(
          valueListenable: listenable,
          builder: (context, value, _) => Slider(
            key: sliderKey,
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

const List<String> _categories = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<double> _categoryValues = <double>[38, 64, 52, 86, 74, 92, 61];

/// High-frequency 4-orientation axis + plot canvas painter.
///
/// Pre-allocates all [Paint] and [ui.Path] objects and shares
/// [AxisDemoController.paintCache] so steady-state frames perform zero
/// redundant text layouts or path allocations.
final class _AxisStudioPainter({
  required final AxisDemoController controller,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: controller.revision);

  // Pre-allocated Paint & Path instances reused across frames.
  final Paint _frameBgPaint = Paint()..style = PaintingStyle.fill;
  final Paint _seriesStrokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _seriesFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _barPaint = Paint()..style = PaintingStyle.fill;
  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;
  final Paint _dotHaloPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  final ui.Path _seriesPath = ui.Path();
  final ui.Path _areaPath = ui.Path();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 56.0;
    const marginRight = 56.0;
    const marginTop = 44.0;
    const marginBottom = 46.0;

    final plotWidth = math.max<double>(
      40,
      size.width - marginLeft - marginRight,
    );
    final plotHeight = math.max<double>(
      40,
      size.height - marginTop - marginBottom,
    );
    final plotRect = Rect.fromLTWH(
      marginLeft,
      marginTop,
      plotWidth,
      plotHeight,
    );

    final kind = controller.scaleKind.value;
    final ticks = controller.tickCount.value.round();
    final inner = controller.tickSizeInner.value;
    final outer = controller.tickSizeOuter.value;
    final padding = controller.tickPadding.value;
    final zoom = controller.domainZoom.value;
    final pan = controller.domainPan.value;
    final grid = controller.showGridlines.value;

    // Subtle chart frame backdrop.
    _frameBgPaint.color = colorScheme.surfaceContainerLowest;
    canvas.drawRect(plotRect, _frameBgPaint);

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.72);
    final gridColor = grid
        ? colorScheme.outlineVariant.withValues(alpha: 0.55)
        : null;
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final bottomStyle = AxisStyle(
      domainColor: domainColor,
      labelStyle: labelStyle,
      gridColor: gridColor,
      gridLength: grid ? plotHeight : 0,
    );
    final topStyle = AxisStyle(
      domainColor: domainColor,
      labelStyle: labelStyle,
    );
    final leftStyle = AxisStyle(
      domainColor: domainColor,
      labelStyle: labelStyle,
      gridColor: gridColor,
      gridLength: grid ? plotWidth : 0,
    );
    final rightStyle = AxisStyle(
      domainColor: domainColor,
      labelStyle: labelStyle,
    );

    // Left (primary Y) & Right (secondary % Y) axes.
    final yMax = 100.0 / zoom;
    final yLeftScale = kind == AxisScaleKind.log
        ? scaleLog(
            domain: [1, math.max<double>(10, yMax * 10)],
            range: [plotHeight, 0],
          )
        : null;
    final yLinearScale = scaleLinear(domain: [0, yMax], range: [plotHeight, 0]);
    final yRightScale = scaleLinear(domain: [0, 100], range: [plotHeight, 0]);

    final AxisLayout<num> leftLayout;
    if (yLeftScale != null) {
      final leftAxis = Axis.log(AxisOrientation.left, yLeftScale)
        ..ticksCount(ticks)
        ..tickSizeInner = inner
        ..tickSizeOuter = outer
        ..tickPadding = padding;
      leftLayout = leftAxis.layout();
    } else {
      final leftAxis = Axis.linear(AxisOrientation.left, yLinearScale)
        ..ticksCount(ticks)
        ..tickSizeInner = inner
        ..tickSizeOuter = outer
        ..tickPadding = padding;
      leftLayout = leftAxis.layout();
    }

    final rightAxis = Axis.linear(AxisOrientation.right, yRightScale)
      ..ticksCount(math.max(2, ticks ~/ 2))
      ..tickSizeInner = inner
      ..tickSizeOuter = outer
      ..tickPadding = padding
      ..tickFormat = (v) => '${v.round()}%';
    final rightLayout = rightAxis.layout();

    final cache = controller.paintCache;
    String bottomDomainPath;
    int bottomTickCount;

    // Build Bottom + Top X axes and draw matching chart series inside plotRect.
    switch (kind) {
      case AxisScaleKind.linear:
        final span = 100.0 / zoom;
        final x0 = pan * span * 0.5;
        final x1 = x0 + span;
        final xScale = scaleLinear(domain: [x0, x1], range: [0, plotWidth]);
        final topScale = scaleLinear(domain: [0, 1], range: [0, plotWidth]);
        final bottomLayout =
            (Axis.linear(AxisOrientation.bottom, xScale)
                  ..ticksCount(ticks)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.linear(AxisOrientation.top, topScale)
                  ..ticksCount(math.max(2, ticks ~/ 2))
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding
                  ..tickFormat = (v) => '${(v * 100).round()}%')
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintContinuousCurve(
          canvas,
          plotRect,
          x0,
          x1,
          xScale.call,
          yLinearScale,
          yMax,
        );
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;

      case AxisScaleKind.log:
        final hi = math.pow(10, 1 + 3 / zoom).toDouble();
        final xScale = scaleLog(domain: [1, hi], range: [0, plotWidth]);
        final topScale = scaleLog(domain: [1, hi], range: [0, plotWidth]);
        final bottomLayout =
            (Axis.log(AxisOrientation.bottom, xScale)
                  ..ticksCount(ticks)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.log(AxisOrientation.top, topScale)
                  ..ticksCount(math.max(2, ticks ~/ 2), '.0e')
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintLogCurve(canvas, plotRect, hi, xScale, yLeftScale!);
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;

      case AxisScaleKind.sqrt:
        final span = 400.0 / zoom;
        final xScale = scaleSqrt(domain: [0, span], range: [0, plotWidth]);
        final topScale = scaleLinear(
          domain: [0, math.sqrt(span)],
          range: [0, plotWidth],
        );
        final bottomLayout =
            (Axis.pow(AxisOrientation.bottom, xScale)
                  ..ticksCount(ticks)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.linear(AxisOrientation.top, topScale)
                  ..ticksCount(math.max(2, ticks ~/ 2))
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintContinuousCurve(
          canvas,
          plotRect,
          0,
          span,
          xScale.call,
          yLinearScale,
          yMax,
        );
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;

      case AxisScaleKind.time:
        final totalDays = (365 / zoom).round().clamp(14, 1460);
        final panDays = (pan * totalDays * 0.5).round();
        final t0 = DateTime.utc(2025).add(Duration(days: panDays));
        final t1 = t0.add(Duration(days: totalDays));
        final xScale = scaleUtc(domain: [t0, t1], range: [0, plotWidth]);
        final bottomLayout =
            (Axis.time(AxisOrientation.bottom, xScale)
                  ..ticksCount(ticks)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.time(AxisOrientation.top, xScale)
                  ..ticksCount(math.max(2, ticks ~/ 2), '%b %d')
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintTimeCurve(canvas, plotRect, t0, t1, xScale, yLinearScale, yMax);
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;

      case AxisScaleKind.band:
        final count = (3 + (zoom * 1.5).round()).clamp(3, _categories.length);
        final cats = _categories.sublist(0, count);
        final xScale = scaleBand<String>(domain: cats, range: [0, plotWidth])
          ..padding = 0.22;
        final bottomLayout =
            (Axis.band<String>(AxisOrientation.bottom, xScale)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.band<String>(AxisOrientation.top, xScale)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintBars(canvas, plotRect, cats, xScale, yLinearScale);
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;

      case AxisScaleKind.point:
        final count = (3 + (zoom * 1.5).round()).clamp(3, _categories.length);
        final cats = _categories.sublist(0, count);
        final xScale = scalePoint<String>(domain: cats, range: [0, plotWidth])
          ..padding = 0.4;
        final bottomLayout =
            (Axis.point<String>(AxisOrientation.bottom, xScale)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        final topLayout =
            (Axis.point<String>(AxisOrientation.top, xScale)
                  ..tickSizeInner = inner
                  ..tickSizeOuter = outer
                  ..tickPadding = padding)
                .layout();
        _paintFourAxes(
          canvas,
          plotRect,
          topLayout,
          rightLayout,
          bottomLayout,
          leftLayout,
          topStyle,
          rightStyle,
          bottomStyle,
          leftStyle,
          cache,
        );
        _paintLollipops(canvas, plotRect, cats, xScale, yLinearScale);
        bottomDomainPath = bottomLayout.domainPath();
        bottomTickCount = bottomLayout.ticks.length;
    }

    final nextSummary =
        'Bottom ticks: $bottomTickCount · Left ticks: '
        '${leftLayout.ticks.length} · domainPath: $bottomDomainPath';
    if (controller.summary.value != nextSummary) {
      // Update readout without triggering synchronous re-entrant paint.
      unawaited(
        Future<void>.microtask(() {
          if (controller.summary.value != nextSummary) {
            controller.summary.value = nextSummary;
          }
        }),
      );
    }
  }

  void _paintFourAxes<X>(
    Canvas canvas,
    Rect plotRect,
    AxisLayout<Object> topLayout,
    AxisLayout<num> rightLayout,
    AxisLayout<X> bottomLayout,
    AxisLayout<num> leftLayout,
    AxisStyle topStyle,
    AxisStyle rightStyle,
    AxisStyle bottomStyle,
    AxisStyle leftStyle,
    AxisPaintCache cache,
  ) {
    paintAxis(
      canvas,
      bottomLayout,
      origin: Offset(plotRect.left, plotRect.bottom),
      style: bottomStyle,
      cache: cache,
    );
    paintAxis(
      canvas,
      topLayout,
      origin: Offset(plotRect.left, plotRect.top),
      style: topStyle,
      cache: cache,
    );
    paintAxis(
      canvas,
      leftLayout,
      origin: Offset(plotRect.left, plotRect.top),
      style: leftStyle,
      cache: cache,
    );
    paintAxis(
      canvas,
      rightLayout,
      origin: Offset(plotRect.right, plotRect.top),
      style: rightStyle,
      cache: cache,
    );
  }

  void _paintContinuousCurve(
    Canvas canvas,
    Rect plotRect,
    double x0,
    double x1,
    double Function(num) xScale,
    ScaleLinear<double> yScale,
    double yMax,
  ) {
    _seriesPath.reset();
    _areaPath.reset();
    const steps = 64;
    for (var i = 0; i <= steps; ++i) {
      final t = i / steps;
      final xv = x0 + (x1 - x0) * t;
      final yv =
          (0.5 + 0.32 * math.sin(t * math.pi * 2.5) + 0.14 * math.cos(t * 7)) *
          yMax;
      final px = plotRect.left + xScale(xv);
      final py = plotRect.top + yScale(yv);
      if (i == 0) {
        _seriesPath.moveTo(px, py);
        _areaPath
          ..moveTo(px, plotRect.bottom)
          ..lineTo(px, py);
      } else {
        _seriesPath.lineTo(px, py);
        _areaPath.lineTo(px, py);
      }
    }
    _areaPath
      ..lineTo(plotRect.right, plotRect.bottom)
      ..close();

    _seriesFillPaint.color = colorScheme.primary.withValues(alpha: 0.14);
    _seriesStrokePaint.color = colorScheme.primary;
    canvas
      ..save()
      ..clipRect(plotRect)
      ..drawPath(_areaPath, _seriesFillPaint)
      ..drawPath(_seriesPath, _seriesStrokePaint)
      ..restore();
  }

  void _paintLogCurve(
    Canvas canvas,
    Rect plotRect,
    double hi,
    ScaleLog<double> xScale,
    ScaleLog<double> yScale,
  ) {
    _seriesPath.reset();
    _areaPath.reset();
    final logHi = math.log(hi);
    final yHi = yScale.domain.last;
    final logYHi = math.log(yHi);
    const steps = 64;
    for (var i = 0; i <= steps; ++i) {
      final t = i / steps;
      final xv = math.exp(t * logHi);
      final yv = math.exp((0.2 + 0.65 * t + 0.1 * math.sin(t * 9)) * logYHi);
      final px = plotRect.left + xScale(xv);
      final py = plotRect.top + yScale(yv);
      if (i == 0) {
        _seriesPath.moveTo(px, py);
        _areaPath
          ..moveTo(px, plotRect.bottom)
          ..lineTo(px, py);
      } else {
        _seriesPath.lineTo(px, py);
        _areaPath.lineTo(px, py);
      }
    }
    _areaPath
      ..lineTo(plotRect.right, plotRect.bottom)
      ..close();

    _seriesFillPaint.color = colorScheme.tertiary.withValues(alpha: 0.16);
    _seriesStrokePaint.color = colorScheme.tertiary;
    canvas
      ..save()
      ..clipRect(plotRect)
      ..drawPath(_areaPath, _seriesFillPaint)
      ..drawPath(_seriesPath, _seriesStrokePaint)
      ..restore();
  }

  void _paintTimeCurve(
    Canvas canvas,
    Rect plotRect,
    DateTime t0,
    DateTime t1,
    ScaleTime<double> xScale,
    ScaleLinear<double> yScale,
    double yMax,
  ) {
    _seriesPath.reset();
    _areaPath.reset();
    final ms0 = t0.millisecondsSinceEpoch;
    final msSpan = t1.millisecondsSinceEpoch - ms0;
    const steps = 64;
    for (var i = 0; i <= steps; ++i) {
      final t = i / steps;
      final dt = DateTime.fromMillisecondsSinceEpoch(
        ms0 + (msSpan * t).round(),
        isUtc: true,
      );
      final yv =
          (0.45 + 0.3 * math.sin(t * math.pi * 3) + 0.15 * math.cos(t * 11)) *
          yMax;
      final px = plotRect.left + xScale(dt);
      final py = plotRect.top + yScale(yv);
      if (i == 0) {
        _seriesPath.moveTo(px, py);
        _areaPath
          ..moveTo(px, plotRect.bottom)
          ..lineTo(px, py);
      } else {
        _seriesPath.lineTo(px, py);
        _areaPath.lineTo(px, py);
      }
    }
    _areaPath
      ..lineTo(plotRect.right, plotRect.bottom)
      ..close();

    _seriesFillPaint.color = colorScheme.secondary.withValues(alpha: 0.16);
    _seriesStrokePaint.color = colorScheme.secondary;
    canvas
      ..save()
      ..clipRect(plotRect)
      ..drawPath(_areaPath, _seriesFillPaint)
      ..drawPath(_seriesPath, _seriesStrokePaint)
      ..restore();
  }

  void _paintBars(
    Canvas canvas,
    Rect plotRect,
    List<String> cats,
    ScaleBand<String> xScale,
    ScaleLinear<double> yScale,
  ) {
    final bw = xScale.bandwidth;
    _barPaint.color = colorScheme.primary.withValues(alpha: 0.78);
    canvas
      ..save()
      ..clipRect(plotRect);
    for (var i = 0; i < cats.length; ++i) {
      final x = xScale(cats[i]);
      if (x == null) continue;
      final y = yScale(_categoryValues[i % _categoryValues.length]);
      final rect = Rect.fromLTRB(
        plotRect.left + x,
        plotRect.top + y,
        plotRect.left + x + bw,
        plotRect.bottom,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        _barPaint,
      );
    }
    canvas.restore();
  }

  void _paintLollipops(
    Canvas canvas,
    Rect plotRect,
    List<String> cats,
    ScalePoint<String> xScale,
    ScaleLinear<double> yScale,
  ) {
    _seriesStrokePaint.color = colorScheme.primary.withValues(alpha: 0.6);
    _dotPaint.color = colorScheme.primary;
    _dotHaloPaint.color = colorScheme.surface;
    canvas
      ..save()
      ..clipRect(plotRect);
    for (var i = 0; i < cats.length; ++i) {
      final x = xScale(cats[i]);
      if (x == null) continue;
      final px = plotRect.left + x;
      final py =
          plotRect.top + yScale(_categoryValues[i % _categoryValues.length]);
      canvas
        ..drawLine(
          Offset(px, plotRect.bottom),
          Offset(px, py),
          _seriesStrokePaint,
        )
        ..drawCircle(Offset(px, py), 6, _dotPaint)
        ..drawCircle(Offset(px, py), 6, _dotHaloPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AxisStudioPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.colorScheme != colorScheme;
}
