// Original code, not ported from d3-brush: value equality of the snapshots.

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

/// A double made at run time, so two objects are not one const instance.
double _n(String text) => double.parse(text);

void main() {
  test('BrushSelection2D and BrushSelection1D', () {
    final a = BrushSelection2D(_n('20'), _n('30'), _n('80.5'), _n('90'));
    final b = BrushSelection2D(_n('20'), _n('30'), _n('80.5'), _n('90'));
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(BrushSelection2D(_n('20'), _n('30'), _n('80'), _n('90'))));
    expect(a.toString(), 'BrushSelection2D(20, 30, 80.5, 90)');
    expect(
      BrushSelection1D(_n('20'), _n('80')),
      const BrushSelection1D(20, 80),
    );
    expect(
      const BrushSelection1D(20, 80),
      isNot(const BrushSelection1D(20, 81)),
    );
    expect(
      const BrushSelection1D(20, 80).hashCode,
      BrushSelection1D(_n('20'), _n('80')).hashCode,
    );
    expect(
      BrushSelection1D(_n('-0'), _n('1')).toString(),
      'BrushSelection1D(0, 1)',
    );
    // An interval is not a rectangle.
    expect(
      const BrushSelection1D(20, 80),
      isNot(const BrushSelection2D(20, 0, 80, 0)),
    );
  });

  test('a selection of the behavior equals the value that moved it', () {
    final values = <BrushSelection?>[];
    final b = brushX()
      ..extent = const BrushExtent(0, 0, 100, 100)
      ..on('brush', (event) => values.add(event.selection))
      ..move(BrushSelection1D(_n('20'), _n('60')));
    expect(b.selection, const BrushSelection1D(20, 60));
    expect(values, [const BrushSelection1D(20, 60)]);
    b.dispose();
  });

  test('BrushExtent', () {
    final a = BrushExtent(_n('0'), _n('0'), _n('600'), _n('300'));
    expect(a, const BrushExtent(0, 0, 600, 300));
    expect(a.hashCode, const BrushExtent(0, 0, 600, 300).hashCode);
    expect(a, isNot(const BrushExtent(0, 0, 600, 301)));
    expect(a.toString(), 'BrushExtent(0, 0, 600, 300)');
  });

  test('BrushInput', () {
    final a = BrushInput(x: _n('10'), y: _n('20.25'), shift: true);
    final b = BrushInput(x: _n('10'), y: _n('20.25'), shift: true);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(BrushInput(x: _n('10'), y: _n('20.25'))));
    expect(
      a,
      isNot(
        BrushInput(
          x: _n('10'),
          y: _n('20.25'),
          shift: true,
          kind: BrushPointerKind.touch,
        ),
      ),
    );
    expect(
      a.toString(),
      'BrushInput(x: 10, y: 20.25, button: 0, kind: mouse, ctrl: false, '
      'meta: false, alt: false, shift: true, space: false)',
    );
  });

  test('BrushEvent: equal fields and the same target', () {
    final target = brush();
    final other = brush();
    BrushEvent event(BrushBehavior behavior, double x1) => BrushEvent(
      BrushEventType.brush,
      selection: BrushSelection2D(0, 0, x1, 10),
      mode: BrushMode.xy,
      target: behavior,
      sourceEvent: BrushInput(x: x1, y: 10),
      gestureMode: BrushGestureMode.handle,
    );
    expect(event(target, 5), event(target, 5));
    expect(event(target, 5).hashCode, event(target, 5).hashCode);
    expect(event(target, 5), isNot(event(target, 6)));
    expect(event(target, 5), isNot(event(other, 5)));
    expect(
      event(target, 5).toString(),
      'BrushEvent(brush, selection: BrushSelection2D(0, 0, 5, 10), mode: xy, '
      'gestureMode: handle, sourceEvent: BrushInput(x: 5, y: 10, button: 0, '
      'kind: mouse, ctrl: false, meta: false, alt: false, shift: false, '
      'space: false))',
    );
    expect(
      BrushEvent(
        BrushEventType.end,
        selection: null,
        mode: BrushMode.x,
        target: target,
      ).toString(),
      'BrushEvent(end, selection: null, mode: x, gestureMode: null, '
      'sourceEvent: null)',
    );
    target.dispose();
    other.dispose();
  });
}
