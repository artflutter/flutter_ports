// Original code, not ported from D3: repaint-driven brush exploration.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:material_ui/material_ui.dart';

/// The number of batch filter passes over the points of a plot. The tests
/// read it: brush events that move a selection run at most one pass per frame
/// over the points of that plot, and an event that leaves it in place runs
/// none.
@visibleForTesting
int debugBrushFilterPasses = 0;

/// The hit band of a brush edge for a mouse, in screen pixels (the upstream
/// `handleSize` at scale 1).
const double _mouseBand = 6;

/// The hit band of a brush edge for a finger or a stylus, in screen pixels.
const double _touchBand = 24;

const BrushStyle _style = BrushStyle(
  fill: Color(0x224F46E5),
  border: Color(0xFF4F46E5),
  // Translucent: the touch band is 24 screen pixels wide.
  handle: Color(0x334F46E5),
);

/// Brushable scatter plot (2D, x or y brush) and a time-series overview with
/// its own x brush.
class const BrushDemoPage({super.key}) extends StatefulWidget {
  /// Creates the brush demonstration.
  this;

  @override
  State<BrushDemoPage> createState() => _BrushDemoPageState();
}

class _BrushDemoPageState() extends State<BrushDemoPage> {
  static const _count = 2400;
  static const _scatterHeight = 300.0;
  static const _overviewHeight = 140.0;
  final Float64List _points = Float64List(_count * 2);
  final Float64List _series = Float64List(_count * 2);
  late D3BrushController _controller = _makeController(BrushMode.xy);
  final D3BrushController _overview = D3BrushController(
    behavior: BrushBehavior(
      mode: BrushMode.x,
      extent: const BrushExtent(0, 0, 600, _overviewHeight),
    ),
  );
  late final _BrushedPoints _scatter;
  late final _BrushedPoints _line;

  D3BrushController _makeController(BrushMode mode) => D3BrushController(
    behavior: BrushBehavior(
      mode: mode,
      extent: const BrushExtent(0, 0, 600, _scatterHeight),
    ),
  );

  @override
  void initState() {
    super.initState();
    final random = math.Random(42);
    for (var i = 0; i < _count; i++) {
      _points[i * 2] = 8 + random.nextDouble() * 584;
      _points[i * 2 + 1] = 8 + random.nextDouble() * 284;
      _series[i * 2] = 8 + i * 584 / (_count - 1);
      _series[i * 2 + 1] =
          _overviewHeight / 2 +
          (85 * math.sin(i / 90) + 35 * math.cos(i / 31)) *
              _overviewHeight /
              _scatterHeight;
    }
    _scatter = _BrushedPoints(_points);
    _line = _BrushedPoints(_series);
    _controller.addListener(_scatterChanged);
    _overview.addListener(_overviewChanged);
  }

  void _scatterChanged() => _scatter.markDirty(_controller.behavior);

  void _overviewChanged() => _line.markDirty(_overview.behavior);

  @override
  void dispose() {
    _controller
      ..removeListener(_scatterChanged)
      ..dispose();
    _overview
      ..removeListener(_overviewChanged)
      ..dispose();
    _scatter.dispose();
    _line.dispose();
    super.dispose();
  }

  void _mode(BrushMode mode) {
    if (mode == _controller.behavior.mode) return;
    final old = _controller..removeListener(_scatterChanged);
    setState(() => _controller = _makeController(mode));
    _controller.addListener(_scatterChanged);
    _scatterChanged();
    // Let existing views detach from their old controller before disposing it.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _clear() {
    _controller.clear();
    _overview.clear();
  }

  void _center() {
    _controller.move(switch (_controller.behavior.mode) {
      BrushMode.xy => const BrushSelection2D(150, 75, 450, 225),
      BrushMode.x => const BrushSelection1D(150, 450),
      BrushMode.y => const BrushSelection1D(75, 225),
    });
    _overview.move(const BrushSelection1D(150, 450));
  }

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
              onPressed: _clear,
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
        _BrushPlot(
          brushKey: const ValueKey('brush.scatter'),
          controller: _controller,
          points: _scatter,
          height: _scatterHeight,
          semanticLabel: 'Brushable scatter plot',
        ),
        _Readout(
          textKey: const ValueKey('brush.readout'),
          points: _scatter,
          noun: 'selected',
        ),
        const Text('Time-series overview · January–December · brushX'),
        _BrushPlot(
          brushKey: const ValueKey('brush.series'),
          controller: _overview,
          points: _line,
          height: _overviewHeight,
          semanticLabel: 'Brushable time series overview',
        ),
        _Readout(
          textKey: const ValueKey('brush.series.readout'),
          points: _line,
          noun: 'samples selected',
        ),
      ],
    ),
  );
}

/// The points of one plot, split by its brush into the unselected and the
/// selected points.
///
/// A brush event that moves the selection marks the plot dirty and notifies
/// its point layer and readout once; additional moves before the frame builds
/// only record the latest behavior. The first reader in the frame (readout or
/// painter) runs one batch filter ([BrushBehavior.filterInto]) into a retained
/// mask and one loop that compacts the unselected and selected points into two
/// retained [Float32List]s. An event that leaves the selection in place (the
/// start or the end of a gesture, or a selection that returns to its last
/// filtered bounds before the frame) runs no filter pass.
class _BrushedPoints(final Float64List points) extends ChangeNotifier {
  late final Float32List _all = Float32List.fromList(points);
  late final Uint8List _mask = Uint8List(points.length ~/ 2);
  late final Float32List _selectedBuffer = Float32List(points.length);
  late final Float32List _unselectedBuffer = Float32List(points.length);

  late Float32List _unselected = _all;
  Float32List _selected = Float32List(0);
  int _count = 0;
  double _sumY = 0;
  BrushSelection? _selection;

  BrushBehavior? _behavior;
  bool _present = false;
  double _x0 = 0;
  double _y0 = 0;
  double _x1 = 0;
  double _y1 = 0;

  BrushBehavior? _pending;
  bool _dirty = false;

  /// The points outside the selection: every point while there is none.
  Float32List get unselected {
    if (_dirty) _sync();
    return _unselected;
  }

  /// The selected points: a view of the front of a retained buffer.
  Float32List get selected {
    if (_dirty) _sync();
    return _selected;
  }

  /// The number of selected points.
  int get count {
    if (_dirty) _sync();
    return _count;
  }

  /// The sum of the y coordinates of the selected points.
  double get sumY {
    if (_dirty) _sync();
    return _sumY;
  }

  /// The selection that [selected] was filtered with.
  BrushSelection? get selection {
    if (_dirty) _sync();
    return _selection;
  }

  bool _matchesSynced(BrushBehavior brush) {
    final present = brush.hasSelection;
    return identical(brush, _behavior) &&
        present == _present &&
        (!present ||
            brush.x0 == _x0 &&
                brush.y0 == _y0 &&
                brush.x1 == _x1 &&
                brush.y1 == _y1);
  }

  void markDirty(BrushBehavior brush) {
    if (_dirty) {
      _pending = brush;
      return;
    }
    if (_matchesSynced(brush)) return;
    _pending = brush;
    _dirty = true;
    notifyListeners();
  }

  void _sync() {
    _dirty = false;
    final brush = _pending;
    if (brush == null || _matchesSynced(brush)) return;
    final present = brush.hasSelection;
    _behavior = brush;
    _present = present;
    _x0 = brush.x0;
    _y0 = brush.y0;
    _x1 = brush.x1;
    _y1 = brush.y1;
    _selection = brush.selection;
    var n = 0;
    var sum = 0.0;
    if (present) {
      debugBrushFilterPasses++;
      n = brush.filterInto(points, _mask);
      var j = 0;
      var k = 0;
      for (var i = 0; i < points.length; i += 2) {
        final x = points[i];
        final y = points[i + 1];
        if (_mask[i >> 1] != 0) {
          _selectedBuffer[j++] = x;
          _selectedBuffer[j++] = y;
          sum += y;
        } else {
          _unselectedBuffer[k++] = x;
          _unselectedBuffer[k++] = y;
        }
      }
      _selected = Float32List.sublistView(_selectedBuffer, 0, j);
      _unselected = Float32List.sublistView(_unselectedBuffer, 0, k);
    } else {
      _selected = Float32List(0);
      _unselected = _all;
    }
    _count = n;
    _sumY = sum;
  }
}

/// Sets the hit band of the brush edges in screen pixels before the brush
/// view hit-tests the pointer: this listener is below the view, so it gets
/// the down event first. The band is in the local units of the brush, so it
/// divides by the scale of the plot.
void _fitHandles(BrushBehavior brush, PointerDownEvent event) {
  if (brush.isActive) return;
  final band = switch (event.kind) {
    ui.PointerDeviceKind.touch ||
    ui.PointerDeviceKind.stylus ||
    ui.PointerDeviceKind.invertedStylus => _touchBand,
    _ => _mouseBand,
  };
  final transform = event.transform;
  final unitsPerPixel = transform == null
      ? 1.0
      : (MatrixUtils.transformPoint(transform, const Offset(1, 0)) -
                MatrixUtils.transformPoint(transform, Offset.zero))
            .distance;
  brush.handleSize = band * unitsPerPixel;
}

/// One plot at a uniform scale of its brush extent (at most 1): the point
/// layer and the brush overlay, each behind its own repaint boundary.
class const _BrushPlot({
  required final Key brushKey,
  required final D3BrushController controller,
  required final _BrushedPoints points,
  required final double height,
  required final String semanticLabel,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: AspectRatio(
      aspectRatio: 600 / height,
      child: ClipRect(
        child: FittedBox(
          child: SizedBox(
            width: 600,
            height: height,
            child: D3BrushView(
              key: brushKey,
              controller: controller,
              semanticLabel: semanticLabel,
              style: _style,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) =>
                    _fitHandles(controller.behavior, event),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(600, height),
                    painter: _PointsPainter(points),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The two-line readout of a plot, behind a relayout and repaint boundary:
/// its fixed size keeps a new text from laying out or painting the page.
class const _Readout({
  required final Key textKey,
  required final _BrushedPoints points,
  required final String noun,
}) extends StatelessWidget {
  static const int _total = _BrushDemoPageState._count;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: double.infinity,
      height: 44 * MediaQuery.textScalerOf(context).scale(14) / 14,
      child: ListenableBuilder(
        listenable: points,
        builder: (context, _) {
          final count = points.count;
          final selection = points.selection;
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
            '$count / $_total $noun · mean y '
            '${count == 0 ? '—' : (points.sumY / count).toStringAsFixed(2)}'
            '\n$bounds',
            key: textKey,
            maxLines: 2,
          );
        },
      ),
    ),
  );
}

/// Draws each point once: the unselected points, then the selected points
/// over them.
///
/// A static layer of every point under a layer of the selected points would
/// spare the recording of the unselected points, but the web renderers raster
/// every layer in each frame, so each selected point would be rastered twice:
/// on CanvasKit that cost more than the recording saves.
class _PointsPainter(final _BrushedPoints points) extends CustomPainter {
  this : super(repaint: points);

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
    final unselected = points.unselected;
    final selected = points.selected;
    if (unselected.isNotEmpty) {
      canvas.drawRawPoints(ui.PointMode.points, unselected, _base);
    }
    if (selected.isNotEmpty) {
      canvas.drawRawPoints(ui.PointMode.points, selected, _highlight);
    }
  }

  @override
  bool shouldRepaint(_PointsPainter oldDelegate) =>
      !identical(oldDelegate.points, points);
}
