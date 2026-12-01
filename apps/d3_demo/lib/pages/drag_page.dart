// Original code, not ported from D3: draggable Bezier playground.

import 'dart:typed_data';

import 'package:flutter_d3_drag_port/flutter_d3_drag_port.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive control points, click threshold and simultaneous native drags.
class const DragDemoPage({super.key}) extends StatefulWidget {
  /// Creates the drag playground.
  this;

  @override
  State<DragDemoPage> createState() => _DragDemoPageState();
}

class _DragDemoPageState() extends State<DragDemoPage> {
  final _DragScene _scene = _DragScene();
  late final D3DragController<int> _controller = D3DragController(
    _scene.behavior,
  );
  late final _DragPainter _painter = _DragPainter(_scene);

  @override
  void dispose() {
    _controller.dispose();
    _painter.release();
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Drag & Shape', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Move the colored control points. Use several fingers to shape '
          'the curve together. The ring marks the click-suppression threshold; '
          'dragging starts immediately.',
        ),
        const SizedBox(height: 16),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          children: [
            Text('clickDistance: ${_scene.behavior.clickDistance.round()} px'),
            SizedBox(
              width: 240,
              child: Slider(
                key: const ValueKey('drag.threshold'),
                value: _scene.behavior.clickDistance,
                max: 40,
                onChanged: (value) => setState(() {
                  _scene.behavior.clickDistance = value;
                  _scene.refresh();
                }),
              ),
            ),
            FilterChip(
              key: const ValueKey('drag.snap'),
              label: const Text('Snap to Grid'),
              selected: _scene.snap,
              onSelected: (value) => setState(() => _scene.snap = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            _scene.scale = constraints.maxWidth / 640;
            return RepaintBoundary(
              child: D3DragGestureDetector(
                key: const ValueKey('drag.canvas'),
                controller: _controller,
                child: CustomPaint(
                  painter: _painter,
                  size: Size(
                    constraints.maxWidth,
                    constraints.maxWidth * 0.625,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<DragEvent<int>?>(
          valueListenable: _controller,
          builder: (context, event, child) => Text(
            'active ${_scene.behavior.active}  ·  start ${_scene.starts}  ·  '
            'drag ${_scene.moves}  ·  end ${_scene.ends}\n'
            'x ${(event?.x ?? 0).toStringAsFixed(1)}  '
            'y ${(event?.y ?? 0).toStringAsFixed(1)}  '
            'dx ${(event?.dx ?? 0).toStringAsFixed(1)}  '
            'dy ${(event?.dy ?? 0).toStringAsFixed(1)}',
            key: const ValueKey('drag.readout'),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Vectors show the last 64 movement deltas (dx, dy), amplified ×4. '
          'Release a point to end its gesture; other fingers keep dragging.',
        ),
      ],
    ),
  );
}

final class _DragScene() extends ChangeNotifier {
  this {
    behavior
      ..clickDistance = 12
      ..container = ((x, y) => (x / scale, y / scale))
      ..on('start drag end.scene', _event);
  }
  final Float64List positions = Float64List.fromList([
    80,
    280,
    220,
    80,
    420,
    80,
    560,
    280,
  ]);
  final Float64List down = Float64List(8);
  final Int32List occupied = Int32List(4);
  final Float64List trail = Float64List(64 * 4);
  int trailCount = 0;
  int trailNext = 0;
  int starts = 0;
  int moves = 0;
  int ends = 0;
  double scale = 1;
  bool snap = false;
  bool _disposed = false;
  late final DragBehavior<int> behavior = drag<int>(
    subjectPosition: (i) => (positions[i * 2], positions[i * 2 + 1]),
    subject: (event, _) {
      for (var i = 3; i >= 0; i--) {
        final dx = event.x - positions[i * 2];
        final dy = event.y - positions[i * 2 + 1];
        if (occupied[i] == 0 && dx * dx + dy * dy <= 24 * 24) {
          down[i * 2] = event.x;
          down[i * 2 + 1] = event.y;
          return i;
        }
      }
      return null;
    },
  );

  void _event(DragEvent<int> event) {
    if (_disposed) return;
    final i = event.subject;
    switch (event.type) {
      case DragEventType.start:
        starts++;
        occupied[i] = 1;
      case DragEventType.drag:
        moves++;
        positions[i * 2] = snap ? (event.x / 20).round() * 20.0 : event.x;
        positions[i * 2 + 1] = snap ? (event.y / 20).round() * 20.0 : event.y;
        final t = trailNext * 4;
        trail[t] = event.x;
        trail[t + 1] = event.y;
        trail[t + 2] = event.dx;
        trail[t + 3] = event.dy;
        trailNext = (trailNext + 1) & 63;
        if (trailCount < 64) trailCount++;
      case DragEventType.end:
        ends++;
        occupied[i] = 0;
    }
    notifyListeners();
  }

  void refresh() => notifyListeners();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final class _DragPainter(final _DragScene scene) extends CustomPainter {
  this : super(repaint: scene) {
    for (final label in labels) {
      label.layout();
    }
    for (var x = 0.0; x <= 640; x += 20) {
      grid
        ..moveTo(x, 0)
        ..lineTo(x, 400);
    }
    for (var y = 0.0; y <= 400; y += 20) {
      grid
        ..moveTo(0, y)
        ..lineTo(640, y);
    }
  }
  static const colors = [
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
    Color(0xFFEA580C),
    Color(0xFFDB2777),
  ];
  final Paint fill = Paint();
  final Paint line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Path curve = Path();
  final Path grid = Path();
  final Path vectors = Path();
  final List<TextPainter> labels = [
    for (var i = 0; i < 4; i++)
      TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(scene.scale);
    fill.color = const Color(0xFFF4F3FA);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 640, 400), fill);
    line
      ..color = const Color(0xFFE2DFED)
      ..strokeWidth = 0.5;
    canvas.drawPath(grid, line);
    final p = scene.positions;
    curve
      ..reset()
      ..moveTo(p[0], p[1])
      ..lineTo(p[2], p[3])
      ..moveTo(p[4], p[5])
      ..lineTo(p[6], p[7]);
    line
      ..color = const Color(0xFFAAA2BC)
      ..strokeWidth = 1.5;
    canvas.drawPath(curve, line);
    curve
      ..reset()
      ..moveTo(p[0], p[1])
      ..cubicTo(p[2], p[3], p[4], p[5], p[6], p[7]);
    line
      ..color = const Color(0xFF5B21B6)
      ..strokeWidth = 4;
    canvas.drawPath(curve, line);
    vectors.reset();
    for (var i = 0; i < scene.trailCount; i++) {
      final t = i * 4;
      final x = scene.trail[t];
      final y = scene.trail[t + 1];
      vectors
        ..moveTo(x, y)
        ..lineTo(x + scene.trail[t + 2] * 4, y + scene.trail[t + 3] * 4);
    }
    line
      ..color = const Color(0x887C3AED)
      ..strokeWidth = 1.5;
    canvas.drawPath(vectors, line);
    for (var i = 0; i < 4; i++) {
      if (scene.occupied[i] != 0) {
        line
          ..color = colors[i]
          ..strokeWidth = 2;
        canvas.drawCircle(
          Offset(scene.down[i * 2], scene.down[i * 2 + 1]),
          scene.behavior.clickDistance / scene.scale,
          line,
        );
      }
      fill.color = colors[i];
      canvas.drawCircle(Offset(p[i * 2], p[i * 2 + 1]), 18, fill);
      labels[i].paint(
        canvas,
        Offset(
          p[i * 2] - labels[i].width / 2,
          p[i * 2 + 1] - labels[i].height / 2,
        ),
      );
    }
    canvas.restore();
  }

  void release() {
    for (final label in labels) {
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_DragPainter oldDelegate) => oldDelegate.scene != scene;
}
