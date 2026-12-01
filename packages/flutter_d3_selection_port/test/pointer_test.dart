// Ported from d3-selection v3.0.0 test/pointer-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'support/scene_harness.dart';

D3PointerEvent _mousemove(double x, double y, D3Node target) => D3PointerEvent(
  pageX: x,
  pageY: y,
  clientX: x,
  clientY: y,
  type: 'mousemove',
  target: target,
  currentTarget: target,
);

D3PointerEvent _touch(double x, double y) =>
    D3PointerEvent(pageX: x, pageY: y, clientX: x, clientY: y, type: 'touch');

D3PointerEvent _touchmove(double x, double y, D3Node target) => D3PointerEvent(
  type: 'touchmove',
  target: target,
  currentTarget: target,
  touches: <D3PointerEvent>[_touch(x, y)],
);

void main() {
  test('pointer(mousemove) returns an array of coordinates', () {
    final doc = TestDocument.parse('<div></div>');
    final target = doc.querySelector('div')!;
    expect(pointer(_mousemove(10, 20, doc.body)), (10.0, 20.0));
    expect(pointer(_mousemove(10, 20, target), target), (10.0, 20.0));
  });

  test('pointer(touch, target) returns an array of coordinates', () {
    final doc = TestDocument.parse('<div></div>');
    final target = doc.querySelector('div')!;
    expect(pointer(_touch(10, 20), target), (10.0, 20.0));
  });

  test('pointers(mousemove) returns an array of arrays of coordinates', () {
    final doc = TestDocument.parse('<div></div>');
    final target = doc.querySelector('div')!;
    expect(pointers(_mousemove(10, 20, doc.body)), <(double, double)>[
      (10.0, 20.0),
    ]);
    expect(pointers(_mousemove(10, 20, target)), <(double, double)>[
      (10.0, 20.0),
    ]);
  });

  test('pointers(touchmove) returns an array of arrays of coordinates', () {
    final doc = TestDocument.parse('<div></div>');
    final target = doc.querySelector('div')!;
    expect(pointers(_touchmove(10, 20, doc.body)), <(double, double)>[
      (10.0, 20.0),
    ]);
    expect(pointers(_touchmove(10, 20, target)), <(double, double)>[
      (10.0, 20.0),
    ]);
  });

  test('pointers(touches) returns an array of arrays of coordinates', () {
    expect(
      pointersFromList(<D3PointerEvent>[_touch(10, 20)]),
      <(double, double)>[(10.0, 20.0)],
    );
  });
}
