// Original code, not ported from D3: repaint-driven synchronized timer demo.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3;
import 'package:material_ui/material_ui.dart';

/// Mutable animation model; notifies only the painter on animation frames.
final class TimerDemoController() extends ChangeNotifier {
  /// Creates a stopped model with reusable animation buffers.
  this;
  final d3.D3Timer _first = d3.D3Timer();
  final d3.D3Timer _second = d3.D3Timer();
  final d3.D3Timer _paint = d3.D3Timer();
  d3.D3Timer? _pulse;
  d3.D3Timer? _timeout;

  /// Preallocated elapsed values of the synchronized timers.
  final elapsed = Float64List(2);

  /// Isolated readout revision, updated at most ten times per second.
  final readout = ValueNotifier<int>(0);

  /// Adjustable interval period in milliseconds.
  double period = 500;

  /// Most recent coalesced clock value.
  double time = 0;

  /// Most recent pulse time relative to the animation start.
  double pulseTime = -1000;

  /// Countdown duration in milliseconds.
  static const countdown = 5000.0;

  /// Whether the timeout has completed.
  bool completed = false;

  /// Whether the timers are running.
  bool running = false;
  double _nextReadout = 0;
  double _origin = 0;

  /// Starts a fresh, synchronized set of timers.
  void restart() {
    stop();
    running = true;
    completed = false;
    elapsed.fillRange(0, 2, 0);
    pulseTime = -1000;
    _nextReadout = 0;
    _origin = d3.now();
    _first.restart(_tickFirst, 0, _origin);
    _second.restart(_tickSecond, 0, _origin);
    _pulse = d3.interval(_tickPulse, period, _origin);
    _timeout = d3.timeout(_finish, countdown, _origin);
    _paint.restart(_invalidate, 0, _origin);
    notifyListeners();
  }

  void _tickFirst(double value) => elapsed[0] = value;
  void _tickSecond(double value) => elapsed[1] = value;
  // Matches the elapsed-only callback signature of d3.interval.
  // ignore: use_setters_to_change_properties
  void _tickPulse(double value) => pulseTime = value;
  void _finish(double value) {
    completed = true;
  }

  void _invalidate(double value) {
    time = d3.now();
    if (value >= _nextReadout) {
      _nextReadout = value + 100;
      readout.value++;
    }
    notifyListeners();
  }

  /// Restarts only the rhythmic interval after a slider change.
  void changePeriod(double value) {
    period = value;
    if (running) {
      _pulse?.stop();
      _pulse = d3.interval(_tickPulse, period, _origin);
    }
  }

  /// Stops every timer, including the long-delay timeout.
  void stop() {
    running = false;
    _first.stop();
    _second.stop();
    _paint.stop();
    _pulse?.stop();
    _timeout?.stop();
  }

  @override
  void dispose() {
    stop();
    readout.dispose();
    super.dispose();
  }
}

/// Interactive d3-timer animation, interval and timeout playground.
class const TimerDemoPage({super.key}) extends StatefulWidget {
  /// Creates the timer playground.
  this;
  @override
  State<TimerDemoPage> createState() => _TimerDemoPageState();
}

class _TimerDemoPageState()
    extends State<TimerDemoPage>
    with SingleTickerProviderStateMixin {
  final _model = TimerDemoController();
  late final _clock = d3.FlutterTimerClock(this);
  late final _painter = _TimerPainter(_model);
  d3.TimerClock? _previous;
  bool _active = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    if (active) {
      _previous = d3.setTimerClock(_clock);
      _model.restart();
    } else {
      _model.stop();
      d3.setTimerClock(_previous!);
      _previous = null;
    }
  }

  @override
  void dispose() {
    _model.dispose();
    if (_previous case final previous?) d3.setTimerClock(previous);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time, together',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Two synchronized timers · rhythmic interval · one-shot timeout',
        ),
        const SizedBox(height: 24),
        RepaintBoundary(
          key: const ValueKey('timer.canvas'),
          child: CustomPaint(
            painter: _painter,
            size: const Size(double.infinity, 260),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<int>(
          valueListenable: _model.readout,
          builder: (context, _, child) => Text(
            'now ${_model.time.toStringAsFixed(1)} ms  ·  '
            'elapsed ${_model.elapsed[0].toStringAsFixed(1)} ms  ·  '
            '${_model.completed ? 'timeout complete' : 'counting down'}',
            key: const ValueKey('timer.readout'),
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Pulse every ${_model.period.round()} ms'),
        Slider(
          key: const ValueKey('timer.period'),
          value: _model.period,
          min: 100,
          max: 2000,
          divisions: 19,
          onChanged: (value) => setState(() => _model.changePeriod(value)),
        ),
        Wrap(
          spacing: 12,
          children: [
            FilledButton(
              key: const ValueKey('timer.pause'),
              onPressed: () => setState(() {
                if (_model.running) {
                  _model.stop();
                } else {
                  _model.restart();
                }
              }),
              child: Text(_model.running ? 'Pause' : 'Start'),
            ),
            OutlinedButton(
              key: const ValueKey('timer.restart'),
              onPressed: () => setState(_model.restart),
              child: const Text('Restart'),
            ),
            const OutlinedButton(
              key: ValueKey('timer.flush'),
              onPressed: d3.timerFlush,
              child: Text('Flush now'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Both dots share one clock. The pulse follows your interval; '
          'the bar empties over five seconds. Restart begins a new countdown.',
        ),
      ],
    ),
  );
}

final class _TimerPainter(final TimerDemoController model)
    extends CustomPainter {
  this : super(repaint: model);
  final Paint _line = Paint()
    ..color = const Color(0xFF8B5CF6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  final Paint _dot = Paint()
    ..color = const Color(0xFF06B6D4)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 18;
  final Paint _bar = Paint()..color = const Color(0xFF8B5CF6);
  final Path _path = Path();
  // Canvas.drawRawPoints requires Float32List. Elapsed buffers use Float64List.
  final Float32List _points = Float32List(4);

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - 40;
    _path.reset();
    for (var row = 0; row < 2; row++) {
      final y = 50.0 + row * 60;
      _path
        ..moveTo(20, y)
        ..lineTo(width + 20, y);
      _points[row * 2] =
          20 + width * (0.5 + 0.45 * math.sin(model.elapsed[row] / 700));
      _points[row * 2 + 1] = y;
    }
    canvas
      ..drawPath(_path, _line)
      ..drawRawPoints(PointMode.points, _points, _dot);
    final age = (model.elapsed[0] - model.pulseTime) / model.period;
    final pulse = (1 - age).clamp(0.0, 1.0);
    _path.reset();
    _rect(20, 160, width * pulse, 22);
    final remaining = model.completed
        ? 0.0
        : (1 - model.elapsed[0] / TimerDemoController.countdown).clamp(
            0.0,
            1.0,
          );
    _rect(20, 220, width * remaining, 10);
    canvas.drawPath(_path, _bar);
  }

  void _rect(double x, double y, double width, double height) {
    _path
      ..moveTo(x, y)
      ..lineTo(x + width, y)
      ..lineTo(x + width, y + height)
      ..lineTo(x, y + height)
      ..close();
  }

  @override
  bool shouldRepaint(_TimerPainter oldDelegate) => oldDelegate.model != model;
}
