// Ported from d3-scale v4.0.2 test/point-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void main() {
  test('scalePoint() has the expected defaults', () {
    final s = scalePoint<String>();
    expect(s.domain, <String>[]);
    expect(s.range, [0, 1]);
    expect(s.bandwidth, 0);
    expect(s.step, 1);
    expect(s.round, false);
    expect(s.padding, 0);
    expect(s.align, 0.5);
  });

  test('scalePoint() does not expose paddingInner and paddingOuter', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the members are static: a
    // point scale is not a band scale, the class of paddingInner and
    // paddingOuter, so it has neither.
    final Object s = scalePoint<String>();
    expect(s, isNot(isA<ScaleBand<String>>()));
  });

  test('scalePoint() is similar to scaleBand().paddingInner(1)', () {
    final p = scalePoint<String>()
      ..domain = ['foo', 'bar']
      ..range = [0, 960];
    final b = scaleBand<String>()
      ..domain = ['foo', 'bar']
      ..range = [0, 960]
      ..paddingInner = 1;
    expect(p.domain.map(p.call).toList(), b.domain.map(b.call).toList());
    expect(p.bandwidth, b.bandwidth);
    expect(p.step, b.step);
  });

  test('point.padding(p) sets the band outer padding to p', () {
    final p = scalePoint<String>()
      ..domain = ['foo', 'bar']
      ..range = [0, 960]
      ..padding = 0.5;
    final b = scaleBand<String>()
      ..domain = ['foo', 'bar']
      ..range = [0, 960]
      ..paddingInner = 1
      ..paddingOuter = 0.5;
    expect(p.domain.map(p.call).toList(), b.domain.map(b.call).toList());
    expect(p.bandwidth, b.bandwidth);
    expect(p.step, b.step);
  });

  test('point.copy() returns a copy', () {
    final s = scalePoint<String>();
    expect(s.domain, <String>[]);
    expect(s.range, [0, 1]);
    expect(s.bandwidth, 0);
    expect(s.step, 1);
    expect(s.round, false);
    expect(s.padding, 0);
    expect(s.align, 0.5);
  });
}
