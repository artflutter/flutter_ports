// Original code, not ported from D3: interactive polygon geometry laboratory.

import 'dart:math' as math;

import 'package:flutter_d3_polygon_port/d3_polygon.dart';
import 'package:material_ui/material_ui.dart';

/// The narrow readout state, independent of canvas repaint notifications.
typedef PolygonReadout = ({
  double area,
  double perimeter,
  bool inside,
  int count,
});

/// Cached geometry and repaint signal for the polygon canvas.
class PolygonDemoController() extends ChangeNotifier {
  /// Starts with the concave polygon.
  this {
    selectPreset('Concave');
  }

  /// Vertices in the 600 by 400 logical geometry plane.
  final List<PolygonPoint> vertices = [];

  /// Polygon path, rebuilt only when vertices change.
  final Path polygonPath = Path();

  /// Hull path, rebuilt only when vertices change.
  final Path hullPath = Path();

  /// Narrow readout notification channel.
  final ValueNotifier<PolygonReadout> readout = ValueNotifier((
    area: 0,
    perimeter: 0,
    inside: false,
    count: 0,
  ));

  /// Controls have their own notification channel.
  final ValueNotifier<bool> showHull = ValueNotifier(true);

  /// Most recently computed convex hull.
  List<PolygonPoint>? hull;

  /// Most recently computed area-weighted centroid.
  PolygonPoint centroid = (double.nan, double.nan);

  /// Pointer location in geometry coordinates.
  PolygonPoint pointer = (300, 200);

  /// Interpolated inside highlight, set by the repaint-only animation.
  double highlight = 0;

  /// Geometry computation count for profiling and regression tests.
  int geometryComputations = 0;

  /// Replaces the vertices with a reproducible preset.
  void selectPreset(String name) {
    vertices.clear();
    switch (name) {
      case 'Cloud':
        final random = math.Random(301);
        vertices.addAll([
          for (var i = 0; i < 80; i++)
            (40 + random.nextDouble() * 520, 40 + random.nextDouble() * 320),
        ]);
      case 'Ring':
        vertices.addAll([
          for (var i = 0; i < 24; i++)
            (
              300 + 220 * math.cos(i * math.pi / 12),
              200 + 150 * math.sin(i * math.pi / 12),
            ),
        ]);
      default:
        vertices.addAll(const [
          (80, 60),
          (80, 340),
          (270, 340),
          (270, 190),
          (520, 190),
          (520, 60),
        ]);
    }
    _geometryChanged();
  }

  /// Finds a nearby vertex, or appends a vertex and returns its index.
  int beginDrag(PolygonPoint point) {
    for (var i = 0; i < vertices.length; i++) {
      final dx = vertices[i].$1 - point.$1;
      final dy = vertices[i].$2 - point.$2;
      if (dx * dx + dy * dy <= 144) return i;
    }
    vertices.add(point);
    _geometryChanged();
    return vertices.length - 1;
  }

  /// Moves one vertex and refreshes the geometry exactly once.
  void drag(int index, PolygonPoint point) {
    vertices[index] = point;
    pointer = point;
    _geometryChanged();
  }

  /// Hover changes containment alone; it never computes geometry or paths.
  void hover(PolygonPoint point) {
    pointer = point;
    _containmentChanged();
    notifyListeners();
  }

  /// Updates the animated fill without rebuilding widgets.
  void animateHighlight(double value) {
    highlight = value;
    notifyListeners();
  }

  /// Toggles the hull overlay independently of geometry.
  void toggleHull() {
    showHull.value = !showHull.value;
    notifyListeners();
  }

  void _containmentChanged() {
    final old = readout.value;
    readout.value = (
      area: old.area,
      perimeter: old.perimeter,
      inside: polygonContains(vertices, pointer),
      count: vertices.length,
    );
  }

  void _geometryChanged() {
    geometryComputations++;
    hull = polygonHull(vertices);
    centroid = polygonCentroid(vertices);
    _path(polygonPath, vertices);
    _path(hullPath, hull ?? const []);
    readout.value = (
      area: polygonArea(vertices),
      perimeter: polygonLength(vertices),
      inside: polygonContains(vertices, pointer),
      count: vertices.length,
    );
    notifyListeners();
  }

  static void _path(Path path, List<PolygonPoint> points) {
    path
      ..reset()
      ..fillType = PathFillType.evenOdd;
    if (points.isEmpty) return;
    path.moveTo(points.first.$1, points.first.$2);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].$1, points[i].$2);
    }
    path.close();
  }

  @override
  void dispose() {
    readout.dispose();
    showHull.dispose();
    super.dispose();
  }
}

/// Live geometry canvas with cached metrics and repaint-only pointer updates.
class const PolygonDemoPage({
  /// Optional externally owned controller for tests and profiling.
  final PolygonDemoController? controller,
  super.key,
}) extends StatefulWidget {
  /// Creates the geometry playground.
  this;

  @override
  State<PolygonDemoPage> createState() => _PolygonDemoPageState();
}

class _PolygonDemoPageState()
    extends State<PolygonDemoPage>
    with SingleTickerProviderStateMixin {
  late final PolygonDemoController _model =
      widget.controller ?? PolygonDemoController();
  late final AnimationController _highlight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    value: _model.readout.value.inside ? 1 : 0,
  );
  late final _PolygonPainter _painter = _PolygonPainter(_model);
  int? _drag;

  @override
  void initState() {
    super.initState();
    _model.highlight = _highlight.value;
    _highlight.addListener(_animate);
    _model.readout.addListener(_target);
  }

  void _animate() => _model.animateHighlight(_highlight.value);
  void _target() {
    final target = _model.readout.value.inside ? 1.0 : 0.0;
    if (_highlight.value != target) {
      _highlight.animateTo(target, curve: Curves.easeOut);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled && _highlight.isAnimating) {
      _highlight.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _model.readout.removeListener(_target);
    _highlight.dispose();
    if (widget.controller == null) _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Polygon playground',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap to add a point. Drag a vertex to reshape. '
              'Move across the canvas to test containment.',
            ),
            const SizedBox(height: 16),
            Wrap(
              key: const ValueKey('polygon.controls'),
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in ['Concave', 'Cloud', 'Ring'])
                  OutlinedButton(
                    key: ValueKey('polygon.preset.$preset'),
                    onPressed: () => _model.selectPreset(preset),
                    child: Text(preset),
                  ),
                ValueListenableBuilder<bool>(
                  valueListenable: _model.showHull,
                  builder: (context, visible, _) => FilterChip(
                    key: const ValueKey('polygon.hull'),
                    label: const Text('Convex hull'),
                    selected: visible,
                    onSelected: (_) => _model.toggleHull(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  PolygonPoint point(Offset p) => (
                    (p.dx * 600 / constraints.maxWidth).clamp(0, 600),
                    (p.dy * 400 / constraints.maxHeight).clamp(0, 400),
                  );
                  return Listener(
                    onPointerDown: (e) =>
                        _drag = _model.beginDrag(point(e.localPosition)),
                    onPointerMove: (e) {
                      final index = _drag;
                      if (index != null) {
                        _model.drag(index, point(e.localPosition));
                      }
                    },
                    onPointerUp: (_) => _drag = null,
                    onPointerCancel: (_) => _drag = null,
                    child: MouseRegion(
                      onHover: (e) => _model.hover(point(e.localPosition)),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          key: const ValueKey('polygon.canvas'),
                          painter: _painter,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<PolygonReadout>(
              valueListenable: _model.readout,
              builder: (context, value, _) => Text(
                '${value.count} vertices  ·  '
                'Signed area ${value.area.toStringAsFixed(1)}  ·  '
                'Perimeter ${value.perimeter.toStringAsFixed(1)}  ·  '
                '${value.inside ? "Inside" : "Outside"}',
                key: const ValueKey('polygon.readout'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Purple: polygon · Amber: convex hull · '
              'Crosshair: area-weighted centroid. '
              'Coordinates use a 600 × 400 plane. '
              'Point clouds connect in insertion order; '
              'self-intersections can cancel signed area.',
            ),
          ],
        ),
      ),
    ),
  );
}

class _PolygonPainter(final PolygonDemoController model) extends CustomPainter {
  this : super(repaint: model);
  final Paint _background = Paint()..color = const Color(0xff141728);
  final Paint _fill = Paint();
  final Paint _outline = Paint()
    ..color = const Color(0xffb49aff)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _hull = Paint()
    ..color = const Color(0xffffc66d)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _vertex = Paint()..color = const Color(0xffeee8ff);
  final Paint _testPoint = Paint()..color = const Color(0xff78ead2);
  final Paint _crosshair = Paint()
    ..color = const Color(0xffffffff)
    ..strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 600, size.height / 400)
      ..drawRect(const Rect.fromLTWH(0, 0, 600, 400), _background);
    _fill.color = Color.lerp(
      const Color(0x447f5af0),
      const Color(0x6678ead2),
      model.highlight,
    )!;
    canvas
      ..drawPath(model.polygonPath, _fill)
      ..drawPath(model.polygonPath, _outline);
    if (model.showHull.value) canvas.drawPath(model.hullPath, _hull);
    for (final p in model.vertices) {
      canvas.drawCircle(Offset(p.$1, p.$2), 4, _vertex);
    }
    final (x, y) = model.centroid;
    if (x.isFinite && y.isFinite) {
      canvas
        ..drawLine(Offset(x - 9, y), Offset(x + 9, y), _crosshair)
        ..drawLine(Offset(x, y - 9), Offset(x, y + 9), _crosshair);
    }
    canvas
      ..drawCircle(Offset(model.pointer.$1, model.pointer.$2), 5, _testPoint)
      ..restore();
  }

  @override
  bool shouldRepaint(_PolygonPainter oldDelegate) => oldDelegate.model != model;
}
