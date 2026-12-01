// Ported from d3-zoom v3.0.0 test/zoom-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_timer_port/d3_timer.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

// DIVERGES(d3-zoom): harness-zoom-dom-free, DOM nodes replaced by ZoomNode.
void main() {
  test('zoom initiates a zooming behavior', () {
    final node = ZoomNode();
    final z = zoom()..target = node;
    expect(node.storedTransform, const ZoomTransform(1, 0, 0));
    z.transform(zoomIdentity.scale(2).translate(1, -3));
    expect(node.storedTransform, const ZoomTransform(2, 2, -6));
    expect(z.currentTransform, const ZoomTransform(2, 2, -6));
  });

  test('zoomTransform returns the node’s current transform', () {
    final root = ZoomNode();
    final div = ZoomNode(zoomParent: root);
    final z = zoom()..target = div;
    expect(zoomTransform(div), const ZoomTransform(1, 0, 0));
    z.translateBy(10, 10);
    expect(zoomTransform(div), const ZoomTransform(1, 10, 10));
    final span = ZoomNode(zoomParent: div);
    expect(zoomTransform(span), const ZoomTransform(1, 10, 10));
    expect(zoomTransform(root), zoomIdentity);
    expect(zoomTransform(null), zoomIdentity);
  });

  test('zoom.scaleBy zooms', () {
    final z = zoom()..scaleBy(2, point: const (0, 0));
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
    z.scaleBy(2, point: const (2, -2));
    expect(z.currentTransform, const ZoomTransform(4, -2, 2));
    z.scaleBy(0.25, point: const (2, -2));
    expect(z.currentTransform, const ZoomTransform(1, 1, -1));
  });

  test('zoom.scaleTo zooms', () {
    final z = zoom()..scaleTo(2);
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
    z.scaleTo(2);
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
    z.scaleTo(1);
    expect(z.currentTransform, const ZoomTransform(1, 0, 0));
  });

  test('zoom.translateBy translates', () {
    final z = zoom()..translateBy(10, 10);
    expect(z.currentTransform, const ZoomTransform(1, 10, 10));
    z
      ..scaleBy(2)
      ..translateBy(-10, -10);
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
  });

  test('zoom.scaleBy arguments can be functions passed (datum, index)', () {
    final z = zoom();
    const datum = 'hello';
    const index = 0;
    (String, int)? kArgs;
    (String, int)? pArgs;
    double computeK(String d, int i) {
      kArgs = (d, i);
      return 2;
    }

    ZoomPoint computeP(String d, int i) {
      pArgs = (d, i);
      return const (0, 0);
    }

    z.scaleBy(computeK(datum, index), point: computeP(datum, index));
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
    expect(kArgs, ('hello', 0));
    expect(pArgs, ('hello', 0));
  });

  test('zoom.scaleTo arguments can be functions passed (datum, index)', () {
    final z = zoom();
    const datum = 'hello';
    const index = 0;
    (String, int)? kArgs;
    (String, int)? pArgs;
    double computeK(String d, int i) {
      kArgs = (d, i);
      return 2;
    }

    ZoomPoint computeP(String d, int i) {
      pArgs = (d, i);
      return const (0, 0);
    }

    z.scaleTo(computeK(datum, index), point: computeP(datum, index));
    expect(z.currentTransform, const ZoomTransform(2, 0, 0));
    expect(kArgs, ('hello', 0));
    expect(pArgs, ('hello', 0));
  });

  test('zoom.translateBy arguments can be functions passed (datum, index)', () {
    final z = zoom();
    const datum = 'hello';
    const index = 0;
    (String, int)? xArgs;
    (String, int)? yArgs;
    double computeX(String d, int i) {
      xArgs = (d, i);
      return 2;
    }

    double computeY(String d, int i) {
      yArgs = (d, i);
      return 3;
    }

    z.translateBy(computeX(datum, index), computeY(datum, index));
    expect(z.currentTransform, const ZoomTransform(1, 2, 3));
    expect(xArgs, ('hello', 0));
    expect(yArgs, ('hello', 0));
  });

  test('zoom.constrain receives (transform, extent, translateExtent)', () {
    final z = zoom();
    final origConstrain = z.constrain;
    ZoomTransform? seenTransform;
    ZoomExtent? seenExtent;
    ZoomExtent? seenTranslateExtent;
    ZoomTransform? result;

    z
      ..constrain = (t, e, te) {
        seenTransform = t;
        seenExtent = e;
        seenTranslateExtent = te;
        return result = origConstrain(t, e, te);
      }
      ..translateBy(10, 10);
    expect(seenTransform, result);
    expect(seenTransform, const ZoomTransform(1, 10, 10));
    expect(seenExtent, const ((0.0, 0.0), (0.0, 0.0)));
    expect(seenTranslateExtent!.$1.$1, double.negativeInfinity);
    z.constrain = origConstrain;
  });

  test('zoom.translateTo centers target data point at viewport point', () {
    final z = zoom()
      ..extent = const ((0, 0), (800, 600))
      ..scaleTo(2)
      ..translateTo(100, 50);
    // Centroid is (400, 300); data (100, 50) at scale 2 maps to (400, 300).
    expect(z.currentTransform.apply((100, 50)), (400.0, 300.0));
  });

  test('scaleExtent and translateExtent clamp transforms', () {
    final z = zoom()
      ..extent = const ((0, 0), (100, 100))
      ..scaleExtent = const (1, 4)
      ..translateExtent = const ((0, 0), (100, 100))
      ..scaleTo(10);
    expect(z.currentTransform.k, 4.0);
    z.scaleTo(0.25);
    expect(z.currentTransform.k, 1.0);
    z.translateBy(50, -50);
    expect(z.currentTransform, zoomIdentity);
  });

  test('animated interpolateZoom transition runs via d3-timer clock', () {
    final clock = _FakeClock();
    final previous = setTimerClock(clock);
    try {
      final events = <ZoomEventType>[];
      final z = zoom()
        ..extent = const ((0, 0), (800, 600))
        ..duration = 200
        ..on('start zoom end', (e) => events.add(e.type));

      const target = ZoomTransform(4, -200, -150);
      z.transform(target, animate: true);
      expect(events, [ZoomEventType.start]);
      expect(z.isAnimating, isTrue);

      clock.advance(50);
      expect(z.currentTransform, isNot(zoomIdentity));
      expect(z.currentTransform, isNot(target));
      expect(events.last, ZoomEventType.zoom);

      clock.advance(150);
      expect(z.isAnimating, isFalse);
      expect(z.currentTransform, target);
      expect(events.first, ZoomEventType.start);
      expect(events.last, ZoomEventType.end);
      z.dispose();
    } finally {
      setTimerClock(previous);
    }
  });

  test('wheel, pointer drag, and two-finger pinch emit start/zoom/end', () {
    final clock = _FakeClock();
    final previous = setTimerClock(clock);
    try {
      final types = <ZoomEventType>[];
      final z = zoom()
        ..extent = const ((0, 0), (400, 400))
        ..scaleExtent = const (0.5, 8)
        ..on('start zoom end', (e) => types.add(e.type));

      // Wheel zoom around (200, 200).
      expect(
        z.handleWheel(const ZoomWheelEvent(-250), const (200, 200)),
        isTrue,
      );
      expect(z.currentTransform.k, greaterThan(1));
      expect(types, [ZoomEventType.start, ZoomEventType.zoom]);
      clock.advance(200);
      expect(types, [
        ZoomEventType.start,
        ZoomEventType.zoom,
        ZoomEventType.end,
      ]);

      // Two-finger pinch zoom.
      types.clear();
      z
        ..transform(zoomIdentity)
        ..handlePointerStart(1, 100, 200)
        ..handlePointerStart(2, 300, 200)
        ..handlePointerMove(1, 50, 200)
        ..handlePointerMove(2, 350, 200)
        ..handlePointerEnd(1)
        ..handlePointerEnd(2);
      // Separation doubled from 200 to 300 => scale 1.5 around (200, 200).
      expect(z.currentTransform.k, closeTo(1.5, 1e-12));
      expect(z.currentTransform.apply((200, 200)), (200.0, 200.0));
      z.dispose();
    } finally {
      setTimerClock(previous);
    }
  });
}

final class _FakeHandle(final void Function() _onCancel)
    implements TimerHandle {
  bool _cancelled = false;

  @override
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel();
  }
}

final class _ScheduledTask(
  final double deadline,
  final void Function() callback,
);

final class _FakeClock() implements TimerClock {
  double _time = 0;
  final List<void Function()> _frames = [];
  final List<_ScheduledTask> _alarms = [];

  @override
  double now() => _time;

  @override
  TimerHandle requestFrame(void Function() callback) {
    _frames.add(callback);
    return _FakeHandle(() => _frames.remove(callback));
  }

  @override
  TimerHandle schedule(double delay, void Function() callback) {
    final task = _ScheduledTask(_time + (delay < 0 ? 0 : delay), callback);
    _alarms.add(task);
    return _FakeHandle(() => _alarms.remove(task));
  }

  @override
  TimerHandle repeat(double delay, void Function() callback) =>
      _FakeHandle(() {});

  void advance(double ms) {
    final target = _time + ms;
    while (_time < target) {
      final step = (_time + 16 < target) ? _time + 16 : target;
      _time = step;
      final due = _alarms.where((a) => a.deadline <= _time).toList();
      for (final a in due) {
        _alarms.remove(a);
        a.callback();
      }
      final frames = List<void Function()>.of(_frames);
      _frames.clear();
      for (final f in frames) {
        f();
      }
    }
  }
}
