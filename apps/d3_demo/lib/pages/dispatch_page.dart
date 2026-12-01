// Original code, not ported from D3: typed dispatch event bus visualizer.

import 'package:flutter/scheduler.dart';
import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:material_ui/material_ui.dart';

/// Bounded, repaint-driven event model shared by the demo and its tests.
final class DispatchDemoController() extends ChangeNotifier {
  /// Creates the three initial subscriptions.
  this {
    for (var i = 0; i < names.length; i++) {
      _subscribe(i);
    }
  }

  /// Maximum retained listener deliveries, independent of burst size.
  static const capacity = 128;

  /// Editable listener names.
  final names = ['tick.sim', 'tick.ui', 'end.logger'];

  /// Whether each listener is subscribed on the selected bus.
  final enabled = [true, true, true];

  /// The original typed event bus.
  final Dispatch<int> original = dispatch<int>(['tick', 'end']);
  Dispatch<int>? _copy;
  List<String>? _originalNames;

  /// Whether controls currently mutate an isolated copy.
  bool get isolated => _copy != null;

  /// Selected bus.
  Dispatch<int> get bus => _copy ?? original;

  /// Readout event sequence, sampled at most ten times per second.
  final readout = ValueNotifier<int>(0);

  /// Static-canvas invalidation, independent of animated pulse frames.
  final configuration = ValueNotifier<int>(0);
  double _nextReadout = 0;
  int _captureFromEvent = 0;

  /// Total dispatched events.
  int events = 0;

  /// Total delivered callbacks.
  int deliveries = 0;

  /// Current animation time in milliseconds.
  double time = 0;

  /// Last event timestamp, including events without any listeners.
  double lastEvent = -1000;

  /// Revision of labels, changed only by control edits.
  int revision = 0;
  final _rows = List<int>.filled(capacity, 0);
  final _events = List<int>.filled(capacity, 0);
  final _times = List<double>.filled(capacity, 0);

  /// Number of retained deliveries.
  int get length => deliveries < capacity ? deliveries : capacity;

  int _slot(int index) => (deliveries - length + index) % capacity;

  /// Listener row at chronological [index].
  int rowAt(int index) => _rows[_slot(index)];

  /// Event sequence at chronological [index].
  int eventAt(int index) => _events[_slot(index)];

  /// Delivery timestamp at chronological [index].
  double timeAt(int index) => _times[_slot(index)];

  void _subscribe(int row) {
    bus.on(names[row], (event) {
      final delivery = deliveries++;
      // Earlier events in this synchronous burst cannot survive the ring.
      // Still invoke and count every callback; avoid writes immediately lost.
      if (event < _captureFromEvent) return;
      final slot = delivery % capacity;
      _rows[slot] = row;
      _events[slot] = event;
      _times[slot] = time;
    });
  }

  /// Changes a validated typename without dropping its prior listener on error.
  void rename(int row, String name) {
    final pieces = name.split('.');
    if (pieces.length != 2 ||
        !['tick', 'end'].contains(pieces[0]) ||
        pieces[1].isEmpty ||
        name.trim() != name ||
        names.indexed.any((e) => e.$1 != row && e.$2 == name)) {
      throw ArgumentError('Use a unique tick.name or end.name');
    }
    // Validate whitespace and unknown types using the actual library parser.
    bus.onGet(name);
    bus.onRemove(names[row]);
    names[row] = name;
    if (enabled[row]) _subscribe(row);
    revision++;
    configuration.value++;
    notifyListeners();
  }

  /// Subscribes or unsubscribes a row on the selected bus.
  void toggle(int row, bool value) {
    enabled[row] = value;
    if (value) {
      _subscribe(row);
    } else {
      bus.onRemove(names[row]);
    }
    configuration.value++;
    notifyListeners();
  }

  /// Takes or discards an isolated copy; controls reflect the selected bus.
  void isolate(bool value) {
    if (value == isolated) return;
    if (value) {
      _originalNames = List.of(names);
    } else {
      names.setAll(0, _originalNames!);
      _originalNames = null;
      revision++;
    }
    _copy = value ? original.copy() : null;
    for (var i = 0; i < names.length; i++) {
      enabled[i] = bus.onGet(names[i]) != null;
    }
    configuration.value++;
    notifyListeners();
  }

  /// Fires [count] events synchronously without notifying widgets per event.
  void fire(String type, [int count = 1]) {
    final previous = _captureFromEvent;
    _captureFromEvent = events + (count > capacity ? count - capacity : 0);
    final target = bus;
    try {
      for (var i = 0; i < count; i++) {
        target.call(type, ++events);
      }
    } finally {
      _captureFromEvent = previous;
    }
    lastEvent = time;
  }

  /// Publishes a pulse frame, sampling the readout at most every 100 ms.
  void frame(double milliseconds) {
    time = milliseconds;
    if (milliseconds >= _nextReadout) {
      readout.value = events;
      _nextReadout = milliseconds + 100;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    readout.dispose();
    configuration.dispose();
    super.dispose();
  }
}

/// A live event bus with isolated controls and bounded history.
class const DispatchDemoPage({
  /// An externally owned model, useful for embedding and profiling.
  final DispatchDemoController? controller,
  super.key,
}) extends StatefulWidget {
  /// Creates the dispatch demo, optionally with an externally owned controller.
  this;

  @override
  State<DispatchDemoPage> createState() => _DispatchDemoPageState();
}

class _DispatchDemoPageState()
    extends State<DispatchDemoPage>
    with SingleTickerProviderStateMixin {
  late final DispatchDemoController model =
      widget.controller ?? DispatchDemoController();
  late final Ticker _ticker = createTicker(_tick);
  late final _painter = _FlowPainter(model);
  late final _pulses = _PulsePainter(model);
  double _origin = 0;

  void _tick(Duration elapsed) {
    model.frame(_origin + elapsed.inMicroseconds / 1000);
    if (model.time - model.lastEvent > 800) _ticker.stop();
  }

  void _fire(String type, [int count = 1]) {
    model.fire(type, count);
    if (!_ticker.isActive) {
      _origin = model.time;
      _ticker.start();
    }
  }

  String _order() => [
    for (
      var i = (model.length - 6).clamp(0, model.length);
      i < model.length;
      i++
    )
      '#${model.eventAt(i)} → ${model.names[model.rowAt(i)]}',
  ].join('  ·  ');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _painter.dispose();
    if (widget.controller == null) model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dispatch · a typed event bus',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Follow tick and end events through namespaced listeners. '
          'Replacement moves a listener to the end of dispatch order.',
        ),
        const SizedBox(height: 16),
        _DispatchControls(
          key: const ValueKey('dispatch.controls'),
          model: model,
          fire: _fire,
        ),
        const SizedBox(height: 16),
        RepaintBoundary(
          child: SizedBox(
            height: 260,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('dispatch.flow'),
                    painter: _painter,
                  ),
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('dispatch.pulses'),
                    painter: _pulses,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          child: SizedBox(
            width: double.infinity,
            height: 120,
            child: ValueListenableBuilder<int>(
              valueListenable: model.readout,
              builder: (context, _, _) => Text(
                '${model.deliveries} deliveries · ${model.events} events\n'
                'Dispatch order (latest 6): ${_order()}',
                key: const ValueKey('dispatch.order'),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'History keeps the latest 128 deliveries. In copy mode, subscription '
          'changes affect only the snapshot; turn it off to return '
          'to the original bus.',
        ),
      ],
    ),
  );
}

class const _DispatchControls({
  required final DispatchDemoController model,
  required final void Function(String, [int]) fire,
  super.key,
}) extends StatefulWidget {
  @override
  State<_DispatchControls> createState() => _DispatchControlsState();
}

class _DispatchControlsState() extends State<_DispatchControls> {
  String? _error;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < widget.model.names.length; i++)
        Row(
          children: [
            Switch(
              value: widget.model.enabled[i],
              key: ValueKey('dispatch.subscribe.$i'),
              onChanged: (value) =>
                  setState(() => widget.model.toggle(i, value)),
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(widget.model.names[i]),
                child: TextFormField(
                  initialValue: widget.model.names[i],
                  key: ValueKey('dispatch.name.$i'),
                  decoration: InputDecoration(
                    labelText: 'Listener ${i + 1} · type.namespace',
                  ),
                  onFieldSubmitted: (value) => setState(() {
                    try {
                      widget.model.rename(i, value);
                      _error = null;
                      // Report invalid editable input beside the controls.
                      // ignore: avoid_catching_errors
                    } on ArgumentError {
                      _error = 'Use a unique tick.name or end.name.';
                    }
                  }),
                ),
              ),
            ),
          ],
        ),
      if (_error != null)
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      SwitchListTile(
        title: const Text('copy() isolation'),
        value: widget.model.isolated,
        key: const ValueKey('dispatch.copy'),
        onChanged: (value) => setState(() => widget.model.isolate(value)),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: () => widget.fire('tick'),
            child: const Text('Fire tick'),
          ),
          OutlinedButton(
            onPressed: () => widget.fire('end'),
            child: const Text('Fire end'),
          ),
          FilledButton.tonal(
            key: const ValueKey('dispatch.burst'),
            onPressed: () => widget.fire('tick', 1000),
            child: const Text('Burst × 1,000'),
          ),
        ],
      ),
    ],
  );
}

class _FlowPainter(final DispatchDemoController model) extends CustomPainter {
  this : super(repaint: model.configuration);
  final _line = Paint()
    ..color = const Color(0xff9ca3af)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;
  final _node = Paint()..color = const Color(0xffede9fe);
  final List<Path> _paths = List.generate(3, (_) => Path());
  final List<TextPainter> _labels = List.generate(
    5,
    (_) => TextPainter(textDirection: TextDirection.ltr),
  );
  Size? _size;
  int _revision = -1;

  void _cache(Size size) {
    if (_revision != model.revision) {
      final labels = ['tick', 'end', ...model.names];
      for (var i = 0; i < labels.length; i++) {
        _labels[i].text = TextSpan(
          text: labels[i],
          style: const TextStyle(color: Color(0xff312e81), fontSize: 14),
        );
        _labels[i].layout(maxWidth: 200);
      }
      _revision = model.revision;
      _size = null;
    }
    if (_size == size) return;
    _size = size;
    for (var i = 0; i < 3; i++) {
      final y = model.names[i].startsWith('tick.') ? 65.0 : 195.0;
      _paths[i]
        ..reset()
        ..moveTo(75, y)
        ..lineTo(size.width - 130, 45 + i * 80);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _cache(size);
    for (var i = 0; i < 3; i++) {
      canvas
        ..drawPath(_paths[i], _line)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width - 140, 25 + i * 80, 140, 40),
            const Radius.circular(10),
          ),
          _node,
        );
      _labels[i + 2].paint(canvas, Offset(size.width - 130, 35 + i * 80));
    }
    for (var i = 0; i < 2; i++) {
      canvas.drawCircle(Offset(40, 65 + i * 130), 32, _node);
      _labels[i].paint(canvas, Offset(24, 55 + i * 130));
    }
  }

  void dispose() {
    for (final label in _labels) {
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_FlowPainter oldDelegate) => oldDelegate.model != model;
}

class _PulsePainter(final DispatchDemoController model) extends CustomPainter {
  this : super(repaint: model);
  final _pulse = Paint()..color = const Color(0xff7c3aed);
  final _lastTimes = List<double>.filled(36, double.nan);

  @override
  void paint(Canvas canvas, Size size) {
    // Opaque coincident pulses need drawing only once, without temporary sets.
    _lastTimes.fillRange(0, _lastTimes.length, double.nan);
    for (var i = 0; i < model.length; i++) {
      final stamp = model.timeAt(i);
      final t = (model.time - stamp) / 800;
      if (t < 0 || t > 1) continue;
      final row = model.rowAt(i);
      final slot = row * 12 + i % 12;
      if (_lastTimes[slot] == stamp) continue;
      _lastTimes[slot] = stamp;
      final y = model.names[row].startsWith('tick.') ? 65.0 : 195.0;
      // Spread simultaneous deliveries along a short train without extra state.
      final progress = (t + (i % 12) * 0.015).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(
          75 + (size.width - 205) * progress,
          y + (45 + row * 80 - y) * progress,
        ),
        4,
        _pulse,
      );
    }
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) => oldDelegate.model != model;
}
