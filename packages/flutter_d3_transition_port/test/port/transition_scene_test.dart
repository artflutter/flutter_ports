// Original code, not ported from d3-transition: the Flutter scene helpers.

import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart';
import 'package:flutter_d3_transition_port/flutter_d3_transition_port.dart';
import 'package:flutter_test/flutter_test.dart';

/// The time of the fake clock of the widget test, in milliseconds.
final class _TestTime(final WidgetTester tester) implements TimerClock {
  final AsyncTimerClock _async = AsyncTimerClock();

  late final double _start = _millis;

  double get _millis =>
      tester.binding.clock.now().microsecondsSinceEpoch / 1000;

  @override
  double now() => _millis - _start;

  @override
  TimerHandle requestFrame(void Function() callback) =>
      _async.requestFrame(callback);

  @override
  TimerHandle schedule(double delay, void Function() callback) =>
      _async.schedule(delay, callback);

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _async.repeat(delay, callback);
}

final class const _Scene() extends StatefulWidget {
  @override
  State<_Scene> createState() => _SceneState();
}

final class _SceneState()
    extends State<_Scene>
    with SingleTickerProviderStateMixin {
  late final TransitionVsync vsync = TransitionVsync(
    this,
    timeSource: _TestTime(_tester),
  );
  final TransitionFrameNotifier frames = TransitionFrameNotifier();
  final Float64List xs = Float64List(3);
  int paints = 0;
  int builds = 0;

  @override
  void initState() {
    super.initState();
    vsync.activate();
    _scene = this;
  }

  @override
  void dispose() {
    vsync.dispose();
    frames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ++builds;
    return CustomPaint(painter: _Painter(this));
  }
}

late WidgetTester _tester;
late _SceneState _scene;

final class _Painter(final _SceneState state) extends CustomPainter {
  this : super(repaint: state.frames);

  @override
  void paint(Canvas canvas, Size size) => ++state.paints;

  @override
  bool shouldRepaint(_Painter oldDelegate) => false;
}

void main() {
  testWidgets('the frame notifier repaints each vsync frame of the watched '
      'transitions and stops at their end', (tester) async {
    _tester = tester;
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: _Scene()),
    );
    final state = _scene;
    expect(state.vsync.isActive, isTrue);
    expect(state.vsync.isInstalled, isTrue);
    final targets = [Object(), Object(), Object()];
    state.frames.watch(
      transition(targets)
          .duration(200)
          .delayBy((_, i, _) => i * 20)
          .tweenBuffer(
            'x',
            state.xs,
            slot: (_, i, _) => i,
            to: (_, i, _) => i + 1.0,
          ),
    );
    expect(state.frames.live, 3);
    final paints = state.paints;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(state.xs, [1, 2, 3]);
    expect(state.frames.live, 0);
    expect(state.frames.isRunning, isFalse);
    expect(state.paints - paints, greaterThan(10));
    expect(state.builds, 1);
    final frames = state.frames.frames;
    await tester.pump(const Duration(milliseconds: 100));
    expect(state.frames.frames, frames);

    // An interrupt releases the watched targets too.
    state.frames.watch(
      transition(targets).duration(500).tween('t', (_, _, _) => (_) {}),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(state.frames.isRunning, isTrue);
    interruptAll(targets);
    expect(state.frames.live, 0);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(state.frames.isRunning, isFalse);

    await tester.pumpWidget(const SizedBox());
    expect(state.vsync.isActive, isFalse);
  });

  testWidgets('the frame notifier runs again after a change of the clock', (
    tester,
  ) async {
    _tester = tester;
    final frames = TransitionFrameNotifier();
    addTearDown(frames.dispose);
    // A watch on the clock of the test, which the page clock replaces.
    final target = Object();
    frames.watch(transition([target]).duration(100));
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: _Scene()),
    );
    final state = _scene;
    final xs = Float64List(1);
    frames.watch(
      transition([target])
          .duration(100)
          .tweenBuffer('x', xs, slot: (_, _, _) => 0, to: (_, _, _) => 1),
    );
    final before = frames.frames;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(xs[0], 1);
    expect(frames.frames - before, greaterThan(5));
    expect(state.vsync.isInstalled, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('deactivate leaves the clock that another page installed', (
    tester,
  ) async {
    _tester = tester;
    await tester.pumpWidget(
      const Directionality(textDirection: TextDirection.ltr, child: _Scene()),
    );
    final state = _scene;
    final other = AsyncTimerClock();
    final previous = setTimerClock(other);
    expect(previous, same(state.vsync.clock));
    expect(state.vsync.isInstalled, isFalse);
    state.vsync.deactivate();
    expect(setTimerClock(AsyncTimerClock()), same(other));
    await tester.pumpWidget(const SizedBox());
  });
}
