// Original code, not ported from d3-transition: the Flutter scene helpers.

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart';
import 'package:flutter_d3_transition_port/d3_transition.dart';

/// A repaint signal of the transitions that it watches.
///
/// Give it to a `CustomPainter` as its `repaint`: while a watched target
/// runs, the notifier notifies once in each d3-timer frame, after the
/// frames of the tweens that started before it. When the last watched
/// target ends, is interrupted or is cancelled, it notifies once more and
/// stops its timer. A frame makes no allocation.
final class TransitionFrameNotifier() extends ChangeNotifier {
  /// Creates a notifier with no watched target.
  this;

  static int _names = 0;
  final String _namespace = 'frame${++_names}';
  D3Timer? _timer;
  int _live = 0;
  bool _disposed = false;

  /// The count of the d3-timer frames that notified.
  int frames = 0;

  /// The count of the watched targets that did not end.
  int get live => _live;

  /// Whether the notifier has a running timer.
  bool get isRunning => _timer != null;

  /// Watches each target of [transition] and returns [transition].
  ///
  /// Call it before the targets run: it adds the listeners `end`,
  /// `interrupt` and `cancel` with a namespace of this notifier.
  D3Transition<T> watch<T>(D3Transition<T> transition) {
    final size = transition.size();
    if (size == 0) return transition;
    _live += size;
    transition.on(
      'end.$_namespace interrupt.$_namespace cancel.$_namespace',
      _release,
    );
    // `setTimerClock` stops each timer: restart the timer at each watch.
    (_timer ??= D3Timer()).restart(_frame);
    return transition;
  }

  void _release(TransitionEvent<Object?> event) {
    if (_live > 0) --_live;
  }

  void _frame(double elapsed) {
    if (_disposed) return;
    ++frames;
    notifyListeners();
    if (_live == 0) {
      _timer?.stop();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.stop();
    _timer = null;
    super.dispose();
  }
}

/// The d3-timer clock of one Flutter page: frames of a [FlutterTimerClock]
/// on the vsync of the page while it is active, installed with
/// `setTimerClock`.
///
/// `setTimerClock` cancels each queued timer, also the timers of the
/// transitions: interrupt the transitions of the page before [deactivate].
/// The times of [clock] start at [epoch], a range of its own, so
/// [isInstalled] can tell whether another page replaced it. When the page is
/// not active, [clock] takes its frames from its time source, so it still
/// runs when another page installs it again.
final class TransitionVsync(
  TickerProvider vsync, {

  /// The time source of the clock; a monotonic clock by default. Its times
  /// start near 0 and stay below 9e10 ms, as the times of a stopwatch.
  TimerClock? timeSource,
}) {
  /// Creates the clock of [vsync]. Call [activate] to install it.
  this;

  static int _instances = 0;

  /// The first time of [clock], in milliseconds.
  final double epoch = 2e12 + 1e11 * _instances++;

  final TimerClock _source = timeSource ?? AsyncTimerClock();
  final FlutterTimerClock _ticks = FlutterTimerClock(vsync);
  TimerClock? _previous;
  bool _active = false;
  bool _disposed = false;

  /// The clock that [activate] installs.
  late final TimerClock clock = _VsyncClock(this);

  /// Whether [activate] installed [clock] and [deactivate] did not run.
  bool get isActive => _active;

  /// Whether [clock] is the installed clock of d3-timer.
  bool get isInstalled {
    final time = now() - epoch;
    return time >= -1e10 && time < 1e11 - 1e10;
  }

  /// Installs [clock] and keeps the clock that it replaces.
  void activate() {
    if (_active || _disposed) return;
    _active = true;
    final previous = setTimerClock(clock);
    if (!identical(previous, clock)) _previous = previous;
  }

  /// Ends the vsync frames. While [clock] is installed, it installs the
  /// clock that [activate] replaced; else it leaves the installed clock.
  void deactivate() {
    if (!_active) return;
    if (isInstalled) setTimerClock(_previous ?? AsyncTimerClock());
    _active = false;
    _previous = null;
  }

  /// Deactivates and releases the ticker.
  void dispose() {
    deactivate();
    _disposed = true;
    _ticks.dispose();
  }
}

final class _VsyncClock(final TransitionVsync _owner) implements TimerClock {
  @override
  double now() => _owner.epoch + _owner._source.now();

  @override
  TimerHandle requestFrame(void Function() callback) =>
      _owner._active && !_owner._disposed
      ? _owner._ticks.requestFrame(callback)
      : _owner._source.requestFrame(callback);

  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      _owner._source.schedule(delay, callback);

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _owner._source.repeat(delay, callback);
}
