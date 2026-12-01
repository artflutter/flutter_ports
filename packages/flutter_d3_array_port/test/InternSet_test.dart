// Ported from internmap v2.0.3 test/InternSet-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_array_port/d3_array.dart';
import 'package:test/test.dart';

final class _Value(final int _value) implements InternValue<int> {
  @override
  int valueOf() => _value;
}

sealed class const _TimestampOrDate() {
  int get ms;
}

final class _Timestamp(final int value) extends _TimestampOrDate {
  @override
  int get ms => value;
}

final class _DateKey(final DateTime value) extends _TimestampOrDate {
  @override
  int get ms => value.millisecondsSinceEpoch;
}

void main() {
  test('InternSet is an instanceof Set', () {
    expect(InternSet.identity<String>(), isA<Set<String>>());
  });

  test('InternSet(null) returns an empty set', () {
    expect(InternSet.identity<String>().length, 0);
  });

  void basicTest<T, I>(
    String name,
    I Function(T) keyOf,
    T a,
    T b,
    T c, {
    T? aAlias,
    T? bAlias,
  }) {
    test('InternSet($name)', () {
      final values = <T>[a, b];
      final set = InternSet<T, I>(key: keyOf, values: <T>[a, b, bAlias ?? b]);
      expect(set.toList(), values);
      expect(identical(set.first, a), isTrue);
      expect(identical(set.last, b), isTrue);
      expect(set.contains(a), isTrue);
      expect(set.contains(aAlias ?? a), isTrue);
      expect(set.contains(b), isTrue);
      expect(set.contains(bAlias ?? b), isTrue);
      expect(set.contains(c), isFalse);
      expect(identical(set.lookup(aAlias ?? a), a), isTrue);
      expect(identical(set.lookup(bAlias ?? b), b), isTrue);
      expect(set.lookup(c), isNull);
      expect(set.remove(bAlias ?? b), isTrue);
      expect(set.contains(b), isFalse);
      expect(set.remove(b), isFalse);
    });
  }

  basicTest<String, String>('strings', (v) => v, 'a', 'b', 'c');
  basicTest<int, int>('numbers', (v) => v, 1, 2, 3);
  basicTest<DateTime, int>(
    'dates',
    (d) => d.millisecondsSinceEpoch,
    DateTime.utc(2001),
    DateTime.utc(2002),
    DateTime.utc(2003),
    aAlias: DateTime.fromMillisecondsSinceEpoch(
      DateTime.utc(2001).millisecondsSinceEpoch,
    ),
    bAlias: DateTime.utc(2002),
  );
  basicTest<_Value, int>(
    'custom',
    (v) => v.valueOf(),
    _Value(1),
    _Value(2),
    _Value(3),
    aAlias: _Value(1),
    bAlias: _Value(2),
  );

  test('InternSet(values) returns the first of heterogeneous types', () {
    final x = _Timestamp(DateTime.utc(2001).millisecondsSinceEpoch);
    final d = _DateKey(DateTime.utc(2001));
    final set1 = InternSet<_TimestampOrDate, int>(
      key: (v) => v.ms,
      values: <_TimestampOrDate>[x, d],
    );
    expect(set1.contains(x), isTrue);
    expect(set1.contains(d), isTrue);
    expect(set1.toList(), <_TimestampOrDate>[x]);
    expect(identical(set1.single, x), isTrue);
    expect(set1.remove(x), isTrue);
    expect(set1.contains(x), isFalse);
    expect(set1.contains(d), isFalse);

    final set2 = InternSet<_TimestampOrDate, int>(
      key: (v) => v.ms,
      values: <_TimestampOrDate>[d, x],
    );
    expect(set2.contains(x), isTrue);
    expect(set2.contains(d), isTrue);
    expect(set2.toList(), <_TimestampOrDate>[d]);
    expect(identical(set2.single, d), isTrue);
    expect(set2.remove(d), isTrue);
    expect(set2.contains(x), isFalse);
    expect(set2.contains(d), isFalse);
  });

  test('InternSet.dates and InternSet.ofValues canonicalize values', () {
    final utc = DateTime.utc(2001);
    final local = DateTime.fromMillisecondsSinceEpoch(
      utc.millisecondsSinceEpoch,
    );
    final dates = InternSet.dates(values: <DateTime>[utc, local]);
    expect(dates.length, 1);
    expect(dates.contains(local), isTrue);
    expect(identical(dates.single, utc), isTrue);

    final v1a = _Value(10);
    final v1b = _Value(10);
    final values = InternSet.ofValues<_Value, int>(values: <_Value>[v1a, v1b]);
    expect(values.length, 1);
    expect(values.contains(_Value(10)), isTrue);
    expect(identical(values.single, v1a), isTrue);
  });

  test('InternSet avoids redundant key evaluations and handles nullables', () {
    var calls = 0;
    final set = InternSet<String?, String?>(
      key: (v) {
        calls++;
        return v?.toLowerCase();
      },
    );

    expect(set.add('Alpha'), isTrue);
    expect(calls, 1);
    expect(set.add('ALPHA'), isFalse);
    expect(calls, 2);
    expect(set.contains('alpha'), isTrue);
    expect(calls, 3);
    expect(set.contains('missing'), isFalse);
    expect(calls, 4);
    expect(set.lookup('ALPHA'), 'Alpha');
    expect(calls, 5);
    expect(set.add('Beta'), isTrue);
    expect(calls, 6);

    // Iteration, toSet, removeWhere, and retainWhere must not invoke _key.
    final copy = set.toSet();
    final seen = <String?>[];
    set.forEach(seen.add);
    expect(calls, 6);
    expect(seen, <String?>['Alpha', 'Beta']);
    expect(copy, isA<InternSet<String?, String?>>());
    expect(copy.toList(), <String?>['Alpha', 'Beta']);

    // Nullable element support (including remove returning true then false).
    expect(set.add(null), isTrue);
    expect(calls, 7);
    expect(set.add(null), isFalse);
    expect(calls, 8);
    expect(set.contains(null), isTrue);
    expect(set.remove(null), isTrue);
    expect(set.remove(null), isFalse);
    expect(set.contains(null), isFalse);

    set.removeWhere((v) => v == 'Alpha');
    expect(set.toList(), <String?>['Beta']);
    set.retainWhere((v) => v == 'Beta');
    expect(set.toList(), <String?>['Beta']);
  });
}
