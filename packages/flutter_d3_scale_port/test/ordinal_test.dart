// Ported from d3-scale v4.0.2 test/ordinal-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'date.dart';

void main() {
  test('scaleOrdinal() has the expected defaults', () {
    final s = scaleOrdinal<int, String>();
    expect(s.domain, <int>[]);
    expect(s.range, <String>[]);
    expect(s(0), null);
    expect(s.unknown, same(scaleImplicit));
    expect(s.domain, [0]);
  });

  test('ordinal(x) maps a unique name x in the domain to the corresponding '
      'value y in the range', () {
    final s = scaleOrdinal<Object, String>()
      ..domain = [0, 1]
      ..range = ['foo', 'bar']
      ..unknown = const OrdinalUnknownValue<String>(null);
    expect(s(0), 'foo');
    expect(s(1), 'bar');
    s.range = ['a', 'b', 'c'];
    expect(s(0), 'a');
    expect(s('0'), null);
    expect(s([0]), null);
    expect(s(1), 'b');
    // DIVERGES(d3-scale): adapt-scale-typed-api, Dart has no boxed Number;
    // the double 1.0 equals the domain value 1, as new Number(1) does.
    expect(s(1.0), 'b');
    expect(s(2), null);
  });

  test('ordinal(x) implicitly extends the domain when a range is explicitly '
      'specified', () {
    final s = scaleOrdinal<int, String>()..range = ['foo', 'bar'];
    expect(s.domain, <int>[]);
    expect(s(0), 'foo');
    expect(s.domain, [0]);
    expect(s(1), 'bar');
    expect(s.domain, [0, 1]);
    expect(s(0), 'foo');
    expect(s.domain, [0, 1]);
  });

  test('ordinal.domain(x) makes a copy of the domain', () {
    final domain = ['red', 'green'];
    final s = scaleOrdinal<String, Object>()..domain = domain;
    domain.add('blue');
    expect(s.domain, ['red', 'green']);
  });

  test('ordinal.domain() returns a copy of the domain', () {
    final s = scaleOrdinal<String, Object>()..domain = ['red', 'green'];
    final domain = s.domain;
    s('blue');
    expect(domain, ['red', 'green']);
  });

  test('ordinal.domain() accepts an iterable', () {
    final s = scaleOrdinal<String, Object>()..domain = {'red', 'green'};
    expect(s.domain, ['red', 'green']);
  });

  test('ordinal.domain() replaces previous domain values', () {
    final s = scaleOrdinal<Object, String>()..range = ['foo', 'bar'];
    expect(s(1), 'foo');
    expect(s(0), 'bar');
    expect(s.domain, [1, 0]);
    s.domain = ['0', '1'];
    expect(s('0'), 'foo'); // it changed!
    expect(s('1'), 'bar');
    expect(s.domain, ['0', '1']);
  });

  test('ordinal.domain() uniqueness is based on primitive coercion', () {
    final s = scaleOrdinal<String, int>()
      ..domain = ['foo']
      ..range = [42, 43, 44];
    // DIVERGES(d3-scale): adapt-scale-typed-api, Dart has no boxed String or
    // valueOf; a distinct string instance of equal value stands for each.
    expect(s(String.fromCharCodes('foo'.codeUnits)), 42);
    expect(s(String.fromCharCodes('foo'.codeUnits)), 42);
    expect(s(String.fromCharCodes('bar'.codeUnits)), 43);
  });

  test('ordinal.domain() does not coerce domain values to strings', () {
    final s = scaleOrdinal<Object, Object>()..domain = [0, 1];
    expect(s.domain, [0, 1]);
    expect(s.domain[0], isA<int>());
    expect(s.domain[1], isA<int>());
  });

  test('ordinal.domain() does not barf on object built-ins', () {
    final s = scaleOrdinal<String, int>()
      ..domain = ['__proto__', 'hasOwnProperty']
      ..range = [42, 43];
    expect(s('__proto__'), 42);
    expect(s('hasOwnProperty'), 43);
    expect(s.domain, ['__proto__', 'hasOwnProperty']);
  });

  test('ordinal() accepts dates', () {
    final s = scaleOrdinal<DateTime, Object>();
    s(local(1970, 2));
    s(local(2001, 4, 13));
    s(local(1970, 2));
    s(local(2001, 4, 13));
    expect(s.domain, [local(1970, 2), local(2001, 4, 13)]);
  });

  test('ordinal.domain() accepts dates', () {
    final s = scaleOrdinal<DateTime, Object>()
      ..domain = [
        local(1970, 2),
        local(2001, 4, 13),
        local(1970, 2),
        local(2001, 4, 13),
      ];
    s(local(1970, 2));
    s(local(1999, 11, 31));
    expect(s.domain, [local(1970, 2), local(2001, 4, 13), local(1999, 11, 31)]);
  });

  test('ordinal.domain() does not barf on object built-ins', () {
    final s = scaleOrdinal<String, int>()
      ..domain = ['__proto__', 'hasOwnProperty']
      ..range = [42, 43];
    expect(s('__proto__'), 42);
    expect(s('hasOwnProperty'), 43);
    expect(s.domain, ['__proto__', 'hasOwnProperty']);
  });

  test('ordinal.domain() is ordered by appearance', () {
    final s = scaleOrdinal<String, Object>();
    s('foo');
    s('bar');
    s('baz');
    expect(s.domain, ['foo', 'bar', 'baz']);
    s.domain = ['baz', 'bar'];
    s('foo');
    expect(s.domain, ['baz', 'bar', 'foo']);
    s.domain = ['baz', 'foo'];
    expect(s.domain, ['baz', 'foo']);
    s.domain = [];
    s('foo');
    s('bar');
    expect(s.domain, ['foo', 'bar']);
  });

  test('ordinal.range(x) makes a copy of the range', () {
    final range = ['red', 'green'];
    final s = scaleOrdinal<Object, String>()..range = range;
    range.add('blue');
    expect(s.range, ['red', 'green']);
  });

  test('ordinal.range() accepts an iterable', () {
    final s = scaleOrdinal<Object, String>()..range = {'red', 'green'};
    expect(s.range, ['red', 'green']);
  });

  test('ordinal.range() returns a copy of the range', () {
    final s = scaleOrdinal<Object, String>()..range = ['red', 'green'];
    final range = s.range;
    expect(range, ['red', 'green']);
    range.add('blue');
    expect(s.range, ['red', 'green']);
  });

  test(
    'ordinal.range(values) does not discard implicit domain associations',
    () {
      final s = scaleOrdinal<int, String>();
      expect(s(0), null);
      expect(s(1), null);
      s.range = ['foo', 'bar'];
      expect(s(1), 'bar');
      expect(s(0), 'foo');
    },
  );

  test('ordinal(value) recycles values when exhausted', () {
    final s = scaleOrdinal<int, String>()..range = ['a', 'b', 'c'];
    expect(s(0), 'a');
    expect(s(1), 'b');
    expect(s(2), 'c');
    expect(s(3), 'a');
    expect(s(4), 'b');
    expect(s(5), 'c');
    expect(s(2), 'c');
    expect(s(1), 'b');
    expect(s(0), 'a');
  });

  test('ordinal.unknown(x) sets the output value for unknown inputs', () {
    final s = scaleOrdinal<String, String>()
      ..domain = ['foo', 'bar']
      ..unknown = const OrdinalUnknownValue<String>('gray')
      ..range = ['red', 'blue'];
    expect(s('foo'), 'red');
    expect(s('bar'), 'blue');
    expect(s('baz'), 'gray');
    expect(s('quux'), 'gray');
  });

  test('ordinal.unknown(x) prevents implicit domain extension if x is not '
      'implicit', () {
    final s = scaleOrdinal<String, String>()
      ..domain = ['foo', 'bar']
      ..unknown = const OrdinalUnknownValue<String>(null)
      ..range = ['red', 'blue'];
    expect(s('baz'), null);
    expect(s.domain, ['foo', 'bar']);
  });

  test('ordinal.copy() copies all fields', () {
    final s1 = scaleOrdinal<int, String>()
      ..domain = [1, 2]
      ..range = ['red', 'green']
      ..unknown = const OrdinalUnknownValue<String>('gray');
    final s2 = s1.copy();
    expect(s2.domain, s1.domain);
    expect(s2.range, s1.range);
    expect(s2.unknown, s1.unknown);
  });

  test('ordinal.copy() changes to the domain are isolated', () {
    final s1 = scaleOrdinal<int, String>()..range = ['foo', 'bar'];
    final s2 = s1.copy();
    s1.domain = [1, 2];
    expect(s2.domain, <int>[]);
    expect(s1(1), 'foo');
    expect(s2(1), 'foo');
    s2.domain = [2, 3];
    expect(s1(2), 'bar');
    expect(s2(2), 'foo');
    expect(s1.domain, [1, 2]);
    expect(s2.domain, [2, 3]);
  });

  test('ordinal.copy() changes to the range are isolated', () {
    final s1 = scaleOrdinal<int, String>()..range = ['foo', 'bar'];
    final s2 = s1.copy();
    s1.range = ['bar', 'foo'];
    expect(s1(1), 'bar');
    expect(s2(1), 'foo');
    expect(s2.range, ['foo', 'bar']);
    s2.range = ['foo', 'baz'];
    expect(s1(2), 'foo');
    expect(s2(2), 'baz');
    expect(s1.range, ['bar', 'foo']);
    expect(s2.range, ['foo', 'baz']);
  });
}
