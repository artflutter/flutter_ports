// Original code, not ported from d3-dsv: native API contracts.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

void main() {
  test('generic records, filtering and mutable tables', () {
    final rows = csvParseAs(
      'name,age\nAda,36\nGrace,85',
      (row, i, columns) =>
          i == 0 ? (row['name']!, int.parse(row['age']!)) : null,
    );
    expect(rows.single, ('Ada', 36));
    expect(rows.columns, ['name', 'age']);
    rows
      ..add(('Alan', 41))
      ..addAll([('Katherine', 101)]);
    // The index setter is exercised separately from the list mutators.
    rows[0] = ('Ada', 37);
    rows.removeLast();
    expect(rows, [('Ada', 37), ('Alan', 41)]);
    rows
      ..insert(1, ('Grace', 85))
      ..insertAll(2, [('Katherine', 101)])
      ..replaceRange(0, 1, [('Ada', 36), ('Ada', 37)]);
    expect(rows, [
      ('Ada', 36),
      ('Ada', 37),
      ('Grace', 85),
      ('Katherine', 101),
      ('Alan', 41),
    ]);
  });
  test('BOM, duplicate and special headers', () {
    expect(csvParse('\uFEFFa,b\n1,2').columns, ['\uFEFFa', 'b']);
    expect(csvParse('a,a,__proto__,0\n1,2,safe,last').single, {
      'a': '2',
      '__proto__': 'safe',
      '0': 'last',
    });
    expect(csvParse('2,1,a\nx,y,z').single.keys, ['2', '1', 'a']);
    expect(csvParse('').columns, isEmpty);
    expect(csvParse('a,b').columns, ['a', 'b']);
  });
  test('column metadata shares callback identity with a stable row schema', () {
    List<String>? seen;
    final rows = csvParseAs('a,b\n1,2\n3,4', (row, index, columns) {
      seen = columns;
      columns[0] = 'changed';
      return row;
    });
    expect(identical(rows.columns, seen), isTrue);
    expect(rows.last, {'a': '3', 'b': '4'});
  });
  test('large radix values and invalid extended years', () {
    expect(
      autoType({'v': '0xffffffffffffffffffff'})['v']!.asDouble,
      BigInt.parse('ffffffffffffffffffff', radix: 16).toDouble(),
    );
    expect(autoType({'v': '-000000-01-01'})['v'], isA<DsvDate>());
    expect(autoType({'v': '-000000-01-01'})['v']!.asDateTime, isNull);
  });
  test('all CSV and TSV shortcuts', () {
    expect(csvFormatValue('a,b'), '"a,b"');
    expect(csvFormatRow([true, null, 1.0]), 'true,,1');
    expect(
      csvFormatBody([
        {'a': 1},
      ]),
      '1',
    );
    expect(csvParseRowsAs('1\n2', (row, i) => int.parse(row[0])), [1, 2]);
    expect(tsvParse('a\tb\n1\t2').columns, ['a', 'b']);
    expect(tsvParseAs('a\n1', (row, i, c) => int.parse(row['a']!)), [1]);
    expect(tsvParseRows('1\t2'), [
      ['1', '2'],
    ]);
    expect(tsvParseRowsAs('1\n2', (row, i) => int.parse(row[0])), [1, 2]);
    expect(
      tsvFormat([
        {'a': 1},
      ]),
      'a\n1',
    );
    expect(
      tsvFormatBody([
        {'a': 1},
      ]),
      '1',
    );
    expect(
      tsvFormatRows([
        ['a', 'b'],
      ]),
      'a\tb',
    );
    expect(tsvFormatRow(['a', 'b']), 'a\tb');
    expect(tsvFormatValue('a\tb'), '"a\tb"');
  });
  test('typed cell helpers and date precision', () {
    const value = DsvNumber(42);
    expect(value.asDouble, 42);
    expect(value.asBool, isNull);
    expect(value.asString, isNull);
    expect(value.asDateTime, isNull);
    expect(
      csvFormatValue(DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7)),
      '2026-01-02T03:04:05.006Z',
    );
    expect(csvFormatValue(const DsvDate(null)), 'Invalid Date');
    expect(csvFormatValue(-0.0), '0');
    expect(csvFormat(autoTypeRows()), 'a\ntrue');
  });
  test('delimiter validation and arbitrary safe punctuation', () {
    for (final delimiter in ['', '||', '"', '\n', '\r', '😀']) {
      expect(() => dsvFormat(delimiter), throwsArgumentError);
    }
    for (final delimiter in ['[', ']', '-', r'\', ';', '|']) {
      final codec = dsvFormat(delimiter);
      expect(
        codec.parseRows(
          codec.formatRows([
            ['a${delimiter}b', 'c'],
          ]),
        ),
        [
          ['a${delimiter}b', 'c'],
        ],
      );
    }
  });
}

Iterable<Map<String, DsvValue>> autoTypeRows() sync* {
  yield autoType({'a': 'true'});
}
