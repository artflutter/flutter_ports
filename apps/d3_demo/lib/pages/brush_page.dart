// Original code, not ported from D3: repaint-driven brush exploration.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:material_ui/material_ui.dart';

/// Brushable scatter plot and a time-series overview with shared selection.
class const BrushDemoPage({super.key}) extends StatefulWidget {
  /// Creates the brush demonstration.
  this;

  @override
  State<BrushDemoPage> createState() => _BrushDemoPageState();
}

class _BrushDemoPageState() extends State<BrushDemoPage> {
  static const _count = 2400;
  final Float64List _points = Float64List(_count * 2);
  final Float64List _series = Float64List(_count * 2);
  late D3BrushController _controller = _makeController(BrushMode.xy);

  D3BrushController _makeController(BrushMode mode) => D3BrushController(
    behavior: BrushBehavior(
      mode: mode,
      extent: const BrushExtent(0, 0, 600, 300),
    ),
  );

  @override
  void initState() {
    super.initState();
    final random = math.Random(42);
    for (var i = 0; i < _count; i++) {
      _points[i * 2] = 8 + random.nextDouble() * 584;
      _points[i * 2 + 1] = 8 + random.nextDouble() * 284;
      _series[i * 2] = i * 600 / (_count - 1);
      _series[i * 2 + 1] = 150 + 85 * math.sin(i / 90) + 35 * math.cos(i / 31);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _mode(BrushMode mode) {
    if (mode == _controller.behavior.mode) return;
    final old = _controller;
    setState(() => _controller = _makeController(mode));
    // Let existing views detach from their old controller before disposing it.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _center() => _controller.move(switch (_controller.behavior.mode) {
    BrushMode.xy => const BrushSelection2D(150, 75, 450, 225),
    BrushMode.x => const BrushSelection1D(150, 450),
    BrushMode.y => const BrushSelection1D(75, 225),
  });

  Widget _plot(
    Float64List points,
    String key,
    double height, {
    bool series = false,
  }) => SizedBox(
    width: 600,
    height: height,
    child: FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: 600,
        height: 300,
        child: D3BrushView(
          key: ValueKey(key),
          controller: _controller,
          semanticLabel: series
              ? 'Brushable time series overview'
              : 'Brushable scatter plot',
          style: const BrushStyle(
            fill: Color(0x224F46E5),
            border: Color(0xFF4F46E5),
            handle: Color(0xFF4F46E5),
          ),
          child: RepaintBoundary(
            child: CustomPaint(
              size: const Size(600, 300),
              painter: _PointPainter(_controller, points, series: series),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Brush & Explore',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Drag to select, move the window, or resize its edges and corners. '
          'Alt: center resize · Shift: lock axis · '
          'Space: move · arrows: nudge.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in BrushMode.values)
              ChoiceChip(
                key: ValueKey('brush.mode.${mode.name}'),
                label: Text(switch (mode) {
                  BrushMode.xy => 'brush · 2D',
                  BrushMode.x => 'brushX · 1D',
                  BrushMode.y => 'brushY · 1D',
                }),
                selected: _controller.behavior.mode == mode,
                onSelected: (_) => _mode(mode),
              ),
            OutlinedButton(
              key: const ValueKey('brush.clear'),
              onPressed: _controller.clear,
              child: const Text('Clear'),
            ),
            FilledButton(
              key: const ValueKey('brush.center'),
              onPressed: _center,
              child: const Text('Select Center'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('2,400-point scatter plot'),
        _plot(_points, 'brush.scatter', 300),
        const Text('Time-series overview · January–December'),
        _plot(_series, 'brush.series', 140, series: true),
        ValueListenableBuilder<BrushSelection?>(
          valueListenable: _controller,
          builder: (context, selection, child) {
            var count = 0;
            var sum = 0.0;
            final b = _controller.behavior;
            for (var i = 0; i < _points.length; i += 2) {
              if (b.contains(_points[i], _points[i + 1])) {
                count++;
                sum += _points[i + 1];
              }
            }
            final bounds = switch (selection) {
              BrushSelection2D() =>
                'x ${selection.x0.toStringAsFixed(1)}–'
                    '${selection.x1.toStringAsFixed(1)}, '
                    'y ${selection.y0.toStringAsFixed(1)}–'
                    '${selection.y1.toStringAsFixed(1)}',
              BrushSelection1D() =>
                '${selection.v0.toStringAsFixed(1)}–'
                    '${selection.v1.toStringAsFixed(1)}',
              null => 'No selection',
            };
            return Text(
              '$count / $_count selected · mean y '
              '${count == 0 ? '—' : (sum / count).toStringAsFixed(2)}\n$bounds',
              key: const ValueKey('brush.readout'),
            );
          },
        ),
      ],
    ),
  );
}

class _PointPainter(
  final D3BrushController controller,
  final Float64List points, {
  required final bool series,
}) extends CustomPainter {
  this : super(repaint: controller);
  final Float32List _selected = Float32List(points.length);
  final Float32List _unselected = Float32List(points.length);
  final Paint _base = Paint()
    ..color = const Color(0x667B8794)
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;
  final Paint _highlight = Paint()
    ..color = const Color(0xFF4F46E5)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final b = controller.behavior;
    for (var i = 0; i < points.length; i += 2) {
      final selected = b.contains(points[i], points[i + 1]);
      // Fixed-length buffers keep drawRawPoints allocation-free. Excluded
      // points sit outside the clip, avoiding per-frame sublist views.
      _selected[i] = selected ? points[i] : -10000;
      _selected[i + 1] = selected ? points[i + 1] : -10000;
      _unselected[i] = selected ? -10000 : points[i];
      _unselected[i + 1] = selected ? -10000 : points[i + 1];
    }
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(0, 0, 600, 300))
      ..drawRawPoints(ui.PointMode.points, _unselected, _base)
      ..drawRawPoints(ui.PointMode.points, _selected, _highlight)
      ..restore();
  }

  @override
  bool shouldRepaint(_PointPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.points != points;
}
