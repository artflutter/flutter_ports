// Ported from internmap v2.0.3 test/InternMap-test.js (ISC, Mike Bostock).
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
  test('InternMap is an instanceof Map', () {
    expect(InternMap.identity<String, int>(), isA<Map<String, int>>());
  });

  test('InternMap(null) returns an empty set', () {
    expect(InternMap.identity<String, int>().length, 0);
  });

  void basicTest<K, I>(
    String name,
    I Function(K) keyOf,
    K a,
    K b,
    K c, {
    K? aAlias,
    K? bAlias,
  }) {
    test('InternMap($name)', () {
      final entries = <(K, int)>[(a, 1), (b, 2)];
      final map = InternMap<K, int, I>(
        key: keyOf,
        entries: <(K, int)>[(a, 1), (b, 1), (bAlias ?? b, 2)],
      );
      expect(map.entries.map((e) => (e.key, e.value)).toList(), entries);
      expect(map.keys.toList(), <K>[a, b]);
      expect(map.values.toList(), <int>[1, 2]);
      expect(identical(map.keys.first, a), isTrue);
      expect(identical(map.keys.last, b), isTrue);
      expect(map.containsKey(a), isTrue);
      expect(map.containsKey(aAlias ?? a), isTrue);
      expect(map.containsKey(b), isTrue);
      expect(map.containsKey(bAlias ?? b), isTrue);
      expect(map.containsKey(c), isFalse);
      expect(map[a], 1);
      expect(map[aAlias ?? a], 1);
      expect(map[b], 2);
      expect(map[bAlias ?? b], 2);
      expect(map[c], isNull);
      expect(map.remove(bAlias ?? b), 2);
      expect(map.containsKey(b), isFalse);
      expect(map[b], isNull);
    });
  }

  basicTest<String, String>('strings', (k) => k, 'a', 'b', 'c');
  basicTest<int, int>('numbers', (k) => k, 1, 2, 3);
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

  test('InternMap(entries) returns the first of heterogeneous types', () {
    final x = _Timestamp(DateTime.utc(2001).millisecondsSinceEpoch);
    final d = _DateKey(DateTime.utc(2001));
    final map1 = InternMap<_TimestampOrDate, String, int>(
      key: (k) => k.ms,
      entries: <(_TimestampOrDate, String)>[(x, 'number'), (d, 'date')],
    );
    expect(map1[x], 'date');
    expect(map1[d], 'date');
    expect(
      map1.entries.map((e) => (e.key, e.value)).toList(),
      <(_TimestampOrDate, String)>[(x, 'date')],
    );
    expect(identical(map1.keys.single, x), isTrue);
    expect(map1.remove(x), 'date');
    expect(map1.containsKey(x), isFalse);
    expect(map1.containsKey(d), isFalse);

    final map2 = InternMap<_TimestampOrDate, String, int>(
      key: (k) => k.ms,
      entries: <(_TimestampOrDate, String)>[(d, 'date'), (x, 'number')],
    );
    expect(map2[x], 'number');
    expect(map2[d], 'number');
    expect(
      map2.entries.map((e) => (e.key, e.value)).toList(),
      <(_TimestampOrDate, String)>[(d, 'number')],
    );
    expect(identical(map2.keys.single, d), isTrue);
    expect(map2.remove(x), 'number');
    expect(map2.containsKey(x), isFalse);
    expect(map2.containsKey(d), isFalse);
  });

  test('InternMap.dates and InternMap.ofValues canonicalize values', () {
    final utc = DateTime.utc(2001);
    final local = DateTime.fromMillisecondsSinceEpoch(
      utc.millisecondsSinceEpoch,
    );
    final dates = InternMap.dates<String>(
      entries: <(DateTime, String)>[(utc, 'first'), (local, 'second')],
    );
    expect(dates.length, 1);
    expect(dates[local], 'second');
    expect(identical(dates.keys.single, utc), isTrue);

    final v1a = _Value(10);
    final v1b = _Value(10);
    final values = InternMap.ofValues<_Value, String, int>(
      entries: <(_Value, String)>[(v1a, 'a'), (v1b, 'b')],
    );
    expect(values.length, 1);
    expect(values[_Value(10)], 'b');
    expect(identical(values.keys.single, v1a), isTrue);
  });

  test('InternMap avoids redundant key evaluations and handles nullables', () {
    var calls = 0;
    final map = InternMap<String?, int?, String?>(
      key: (k) {
        calls++;
        return k?.toLowerCase();
      },
    );

    map['Alpha'] = 1;
    expect(calls, 1);
    map['ALPHA'] = 2;
    expect(calls, 2);
    expect(map['alpha'], 2);
    expect(calls, 3);
    expect(map['missing'], isNull);
    expect(calls, 4);
    expect(map.containsKey('ALPHA'), isTrue);
    expect(calls, 5);
    expect(map.containsKey('missing'), isFalse);
    expect(calls, 6);
    expect(map.putIfAbsent('alpha', () => 99), 2);
    expect(calls, 7);
    expect(map.putIfAbsent('Beta', () => 3), 3);
    expect(calls, 8);
    expect(map.update('BETA', (v) => (v ?? 0) + 1), 4);
    expect(calls, 9);

    // Iteration and bulk value operations must not invoke _key.
    final seen = <(String?, int?)>[];
    map.forEach((k, v) => seen.add((k, v)));
    expect(seen, <(String?, int?)>[('Alpha', 2), ('Beta', 4)]);
    expect(map.keys.toList(), <String?>['Alpha', 'Beta']);
    expect(map.values.toList(), <int?>[2, 4]);
    expect(map.entries.length, 2);
    expect(map.containsValue(4), isTrue);
    map.updateAll((_, v) => (v ?? 0) * 10);
    expect(calls, 9);
    expect(map.values.toList(), <int?>[20, 40]);

    // Nullable key and nullable value support.
    map[null] = null;
    expect(calls, 10);
    expect(map.containsKey(null), isTrue);
    expect(map[null], isNull);
    expect(map.length, 3);
    expect(map.remove('ALPHA'), 20);
    expect(map.length, 2);
    map.removeWhere((k, _) => k == null);
    expect(map.keys.toList(), <String?>['Beta']);
    expect(map.keys.contains('beta'), isTrue);
  });
}
