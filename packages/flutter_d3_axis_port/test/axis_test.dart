// Ported from d3-axis v3.0.0 test/axis-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

void main() {
  test('axisLeft(scale) has the expected defaults', () {
    final s = scaleLinear().toAxisScale();
    final a = axisLeft(s);
    expect(a.scale, same(s));
    expect(a.ticksSpec, isNull);
    expect(a.tickValues, isNull);
    expect(a.tickFormat, isNull);
    expect(a.tickSize, 6);
    expect(a.tickSizeInner, 6);
    expect(a.tickSizeOuter, 6);
    expect(a.tickPadding, 3);
    expect(a.offset, 0.5);
  });

  test('axis.ticks(arguments...) sets the tick arguments', () {
    final a = axisLeft(scaleLinear().toAxisScale()).ticks(20);
    expect(a.ticksSpec, const AxisTickCount(20));
    a.ticks();
    expect(a.ticksSpec, isNull);
  });

  test(
    'axis.tickArguments(null) sets the tick arguments to the empty array',
    () {
      final a = axisLeft(scaleLinear().toAxisScale())..ticksSpec = null;
      expect(a.ticksSpec, isNull);
    },
  );

  test('axis.tickArguments() makes a defensive copy of the tick arguments', () {
    // DIVERGES(d3-axis): adapt-axis-typed-api, immutable AxisTickSpec replaces
    // mutable JS tickArguments array so callers cannot mutate internal state.
    final a = axisLeft(scaleLinear().toAxisScale()).ticksCount(20);
    final v = a.ticksSpec;
    expect(v, const AxisTickCount(20));
    expect(a.ticksSpec, const AxisTickCount(20));
  });

  test('axis.tickValues(null) clears any explicitly-set tick values', () {
    final a = axisLeft(scaleLinear().toAxisScale())..tickValues = [1, 2, 3];
    expect(a.tickValues, [1, 2, 3]);
    a.tickValues = [];
    expect(a.tickValues, isEmpty);
    a.tickValues = null;
    expect(a.tickValues, isNull);
  });

  test('axis.tickValues(values) sets the tick values explicitly', () {
    final a = axisLeft(scaleLinear().toAxisScale())..tickValues = [1, 2, 3];
    expect(a.tickValues, [1, 2, 3]);
  });

  test('axis.tickValues(values) makes a defensive copy of the specified tick '
      'values', () {
    final v = <num>[1, 2, 3];
    final a = axisLeft(scaleLinear().toAxisScale())..tickValues = v;
    v.add(4);
    expect(a.tickValues, [1, 2, 3]);
  });

  test('axis.tickValues() makes a defensive copy of the tick values', () {
    final a = axisLeft(scaleLinear().toAxisScale())..tickValues = [1, 2, 3];
    a.tickValues!.add(4);
    expect(a.tickValues, [1, 2, 3]);
  });

  test('axis.tickValues(values) accepts an iterable', () {
    final a = axisLeft(scaleLinear().toAxisScale())..tickValues = {1, 2, 3};
    expect(a.tickValues, [1, 2, 3]);
  });
}
