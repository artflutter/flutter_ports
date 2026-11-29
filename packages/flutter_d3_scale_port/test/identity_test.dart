// Ported from d3-scale v4.0.2 test/identity-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'date.dart';

void main() {
  test('scaleIdentity() has the expected defaults', () {
    final s = scaleIdentity();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
  });

  test('scaleIdentity(range) sets the domain and range', () {
    final s = scaleIdentity([1, 2]);
    expect(s.domain, [1, 2]);
    expect(s.range, [1, 2]);
  });

  test('identity(x) is the identity function', () {
    final s = scaleIdentity()..domain = [1, 2];
    expect(s(0.5), 0.5);
    expect(s(1), 1);
    expect(s(1.5), 1.5);
    expect(s(2), 2);
    expect(s(2.5), 2.5);
  });

  test('identity(x) coerces input to a number', () {
    final s = scaleIdentity()..domain = [1, 2];
    // DIVERGES(d3-scale): adapt-scale-typed-api, no text input; an int
    // input converts to a double.
    expect(s(2), isA<double>());
    expect(s(2), 2);
  });

  test('identity(undefined) returns unknown', () {
    final s = scaleIdentity()..unknown = -1;
    // DIVERGES(d3-scale): adapt-scale-typed-api, no undefined, null or text
    // input; NaN stands for them.
    expect(s(double.nan), -1);
    expect(s(0.4), 0.4);
  });

  test('identity.invert(y) is the identity function', () {
    final s = scaleIdentity()..domain = [1, 2];
    expect(s.invert(0.5), 0.5);
    expect(s.invert(1), 1);
    expect(s.invert(1.5), 1.5);
    expect(s.invert(2), 2);
    expect(s.invert(2.5), 2.5);
  });

  test('identity.invert(y) coerces range value to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the range takes numbers
    // (dates as their times, no texts); the input "#999" is NaN.
    final s = scaleIdentity()..range = [0, 2];
    expect(s.invert(1), 1);
    s.range = [
      local(1990).millisecondsSinceEpoch,
      local(1991).millisecondsSinceEpoch,
    ];
    final t = local(1990, 6, 2, 13).millisecondsSinceEpoch;
    expect(s.invert(t), t);
    expect(s.invert(double.nan).isNaN, true);
  });

  test('identity.invert(y) coerces input to a number', () {
    final s = scaleIdentity()..domain = [1, 2];
    // DIVERGES(d3-scale): adapt-scale-typed-api, no text input; an int
    // input converts to a double.
    expect(s.invert(2), isA<double>());
    expect(s.invert(2), 2);
  });

  test('identity.domain() is an alias for range()', () {
    final s = scaleIdentity();
    // DIVERGES(d3-scale): adapt-scale-typed-api, getters, not one shared
    // function: the two give equal lists.
    expect(s.domain, s.range);
    s.domain = [-10, 0, 100];
    expect(s.range, [-10, 0, 100]);
    s.range = [-10, 0, 100];
    expect(s.domain, [-10, 0, 100]);
  });

  test('identity.domain() defaults to [0, 1]', () {
    final s = scaleIdentity();
    expect(s.domain, [0, 1]);
    expect(s.range, [0, 1]);
    expect(s(0.5), 0.5);
  });

  test('identity.domain() coerces values to numbers', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, the domain and the range
    // take numbers: dates as their times, no texts or Number objects; each
    // value is a double.
    final d0 = local(1990).millisecondsSinceEpoch;
    final d1 = local(1991).millisecondsSinceEpoch;
    final d = local(1989, 9, 20).millisecondsSinceEpoch;
    final s = scaleIdentity()..domain = [d0, d1];
    expect(s.domain[0], isA<double>());
    expect(s.domain[1], isA<double>());
    expect(s.domain[0], d0);
    expect(s.domain[1], d1);
    expect(s(d), isA<double>());
    expect(s(d), d);
    s.domain = [0, 1];
    expect(s.domain[0], isA<double>());
    expect(s.domain[1], isA<double>());
    expect(s(0.5), 0.5);
    s.range = [d0, d1];
    expect(s.range[0], isA<double>());
    expect(s.range[1], isA<double>());
    expect(s.range[0], d0);
    expect(s.range[1], d1);
    expect(s(d), isA<double>());
    expect(s(d), d);
    s.range = [0, 1];
    expect(s.range[0], isA<double>());
    expect(s.range[1], isA<double>());
    expect(s(0.5), 0.5);
  });

  test('identity.domain() accepts an iterable', () {
    final s = scaleIdentity()..domain = {1, 2};
    expect(s.domain, [1, 2]);
    expect(s.range, [1, 2]);
  });

  test('identity.domain() can specify a polyidentity domain and range', () {
    final s = scaleIdentity()..domain = [-10, 0, 100];
    expect(s.domain, [-10, 0, 100]);
    expect(s(-5), -5);
    expect(s(50), 50);
    expect(s(75), 75);
    s.range = [-10, 0, 100];
    expect(s.range, [-10, 0, 100]);
    expect(s(-5), -5);
    expect(s(50), 50);
    expect(s(75), 75);
  });

  test('identity.domain() does not affect the identity function', () {
    final s = scaleIdentity()..domain = [double.infinity, double.nan];
    expect(s(42), 42);
    expect(s.invert(-42), -42);
  });

  test('identity.ticks(count) generates ticks of varying degree', () {
    final s = scaleIdentity();
    List<String> f(int count) =>
        s.ticks(count).map(s.tickFormat(count)).toList();
    expect(f(1), ['0', '1']);
    expect(f(2), ['0.0', '0.5', '1.0']);
    expect(f(5), ['0.0', '0.2', '0.4', '0.6', '0.8', '1.0']);
    expect(f(10), [
      '0.0',
      '0.1',
      '0.2',
      '0.3',
      '0.4',
      '0.5',
      '0.6',
      '0.7',
      '0.8',
      '0.9',
      '1.0',
    ]);
    s.domain = [1, 0];
    expect(f(1), ['0', '1'].reversed.toList());
    expect(f(2), ['0.0', '0.5', '1.0'].reversed.toList());
    expect(f(5), ['0.0', '0.2', '0.4', '0.6', '0.8', '1.0'].reversed.toList());
    expect(
      f(10),
      [
        '0.0',
        '0.1',
        '0.2',
        '0.3',
        '0.4',
        '0.5',
        '0.6',
        '0.7',
        '0.8',
        '0.9',
        '1.0',
      ].reversed.toList(),
    );
  });

  test('identity.tickFormat(count) formats ticks with the appropriate '
      'precision', () {
    final s = scaleIdentity()..domain = [0.123456789, 1.23456789];
    expect(s.tickFormat(1)(s.ticks(1)[0]), '1');
    expect(s.tickFormat(2)(s.ticks(2)[0]), '0.5');
    expect(s.tickFormat(4)(s.ticks(4)[0]), '0.2');
    expect(s.tickFormat(8)(s.ticks(8)[0]), '0.2');
    expect(s.tickFormat(16)(s.ticks(16)[0]), '0.15');
    expect(s.tickFormat(32)(s.ticks(32)[0]), '0.15');
    expect(s.tickFormat(64)(s.ticks(64)[0]), '0.14');
    expect(s.tickFormat(128)(s.ticks(128)[0]), '0.13');
    expect(s.tickFormat(256)(s.ticks(256)[0]), '0.125');
  });

  test('identity.copy() isolates changes to the domain or range', () {
    final s1 = scaleIdentity();
    final s2 = s1.copy();
    final s3 = s1.copy();
    s1.domain = [1, 2];
    expect(s2.domain, [0, 1]);
    s2.domain = [2, 3];
    expect(s1.domain, [1, 2]);
    expect(s2.domain, [2, 3]);
    final s4 = s3.copy();
    s3.range = [1, 2];
    expect(s4.range, [0, 1]);
    s4.range = [2, 3];
    expect(s3.range, [1, 2]);
    expect(s4.range, [2, 3]);
  });
}
