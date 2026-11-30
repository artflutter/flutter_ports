// Ported from d3-dsv v3.0.1 test/dsv-test.js (ISC, Mike Bostock).
// Upstream case names remain unchanged.
// ignore_for_file: lines_longer_than_80_chars
// DIVERGES(d3-dsv): harness-dsv-typed-tests, native forms.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

import 'port/support.dart';

void main() {
  final codec = dsvFormat('|');
  test('dsv("|").parse(string) returns the expected objects', () {
    check(
      codec.parse('a|b|c\n1|2|3\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('Hello|World\n42|"""fish"""\n'),
      table(
        [
          {'Hello': '42', 'World': '"fish"'},
        ],
        ['Hello', 'World'],
      ),
    );
  });
  test('dsv("|").parse(string) does not strip whitespace', () {
    check(
      codec.parse('a|b|c\n 1| 2|3\n'),
      table(
        [
          {'a': ' 1', 'b': ' 2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('dsv("|").parse(string) parses quoted values', () {
    check(
      codec.parse('a|b|c\n"1"|2|3'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('a|b|c\n"1"|2|3\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('dsv("|").parse(string) parses quoted values with quotes', () {
    check(
      codec.parse('a\n"""hello"""'),
      table(
        [
          {'a': '"hello"'},
        ],
        ['a'],
      ),
    );
  });
  test('dsv("|").parse(string) parses quoted values with newlines', () {
    check(
      codec.parse('a\n"new\nline"'),
      table(
        [
          {'a': 'new\nline'},
        ],
        ['a'],
      ),
    );
    check(
      codec.parse('a\n"new\rline"'),
      table(
        [
          {'a': 'new\rline'},
        ],
        ['a'],
      ),
    );
    check(
      codec.parse('a\n"new\r\nline"'),
      table(
        [
          {'a': 'new\r\nline'},
        ],
        ['a'],
      ),
    );
  });
  test('dsv("|").parse(string) observes Unix, Mac and DOS newlines', () {
    check(
      codec.parse('a|b|c\n1|2|3\n4|5|"6"\n7|8|9'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
          {'a': '4', 'b': '5', 'c': '6'},
          {'a': '7', 'b': '8', 'c': '9'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('a|b|c\r1|2|3\r4|5|"6"\r7|8|9'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
          {'a': '4', 'b': '5', 'c': '6'},
          {'a': '7', 'b': '8', 'c': '9'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('a|b|c\r\n1|2|3\r\n4|5|"6"\r\n7|8|9'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
          {'a': '4', 'b': '5', 'c': '6'},
          {'a': '7', 'b': '8', 'c': '9'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test(
    'dsv("|").parse(string, row) returns the expected converted objects',
    () {
      final result = codec.parseAs(
        'Hello|World\n42|"""fish"""\n',
        (row, i, columns) => (-int.parse(row['Hello']!), row['World']!),
      );
      check(result, [(-42, '"fish"')]);
      check(result.columns, ['Hello', 'World']);
      check(
        codec.parseAs('a|b|c\n1|2|3\n2|3|4', (row, i, columns) => row),
        codec.parse('a|b|c\n1|2|3\n2|3|4'),
      );
    },
  );
  test(
    'dsv("|").parse(string, row) skips rows if row returns null or undefined',
    () {
      check(
        codec.parseAs<bool>(
          'field\n42\n\n\n\n',
          (row, i, columns) => i == 1 || i == 2 ? null : false,
        ),
        [false, false],
      );
      check(
        codec.parseAs(
          'a|b|c\n1|2|3\n2|3|4',
          (row, i, columns) => int.parse(row['a']!).isOdd ? null : row,
        ),
        [
          {'a': '2', 'b': '3', 'c': '4'},
        ],
      );
    },
  );
  test('dsv("|").parse(string, row) invokes row(d, i, columns) for each row d, in order', () {
    final seen = <(DsvRow, int, List<String>)>[];
    codec.parseAs<Never>('a\n1\n2\n3\n4', (row, i, columns) {
      seen.add((row, i, columns));
      return null;
    });
    expect(seen, hasLength(4));
    for (var i = 0; i < 4; i++) {
      expect(seen[i].$1, {'a': '${i + 1}'});
      expect(seen[i].$2, i);
      expect(seen[i].$3, ['a']);
    }
  });
  test(
    'dsv("|").parseRows(string) returns the expected array of array of string',
    () {
      check(codec.parseRows('a|b|c\n'), [
        ['a', 'b', 'c'],
      ]);
    },
  );
  test('dsv("|").parseRows(string) parses quoted values', () {
    check(codec.parseRows('"1"|2|3\n'), [
      ['1', '2', '3'],
    ]);
    check(codec.parseRows('"hello"'), [
      ['hello'],
    ]);
  });
  test('dsv("|").parseRows(string) parses quoted values with quotes', () {
    check(codec.parseRows('"""hello"""'), [
      ['"hello"'],
    ]);
  });
  test('dsv("|").parseRows(string) parses quoted values with newlines', () {
    check(codec.parseRows('"new\nline"'), [
      ['new\nline'],
    ]);
    check(codec.parseRows('"new\rline"'), [
      ['new\rline'],
    ]);
    check(codec.parseRows('"new\r\nline"'), [
      ['new\r\nline'],
    ]);
  });
  test('dsv("|").parseRows(string) parses Unix, Mac and DOS newlines', () {
    check(codec.parseRows('a|b|c\n1|2|3\n4|5|"6"\n7|8|9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
    check(codec.parseRows('a|b|c\r1|2|3\r4|5|"6"\r7|8|9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
    check(codec.parseRows('a|b|c\r\n1|2|3\r\n4|5|"6"\r\n7|8|9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
  });
  test('dsv("|").parseRows(string, row) returns the expected converted array of array of string', () {
    check(
      codec.parseRowsAs(
        'Hello|World\n42|"""fish"""\n',
        (row, i) => i == 0 ? row : ['${-int.parse(row[0])}', row[1]],
      ),
      [
        ['Hello', 'World'],
        ['-42', '"fish"'],
      ],
    );
    check(
      codec.parseRowsAs('a|b|c\n1|2|3\n2|3|4', (row, i) => row),
      codec.parseRows('a|b|c\n1|2|3\n2|3|4'),
    );
  });
  test('dsv("|").parseRows(string, row) skips rows if row returns null or undefined', () {
    check(
      codec.parseRowsAs<bool>(
        'field\n42\n\n\n',
        (row, i) => i == 1 || i == 2 ? null : false,
      ),
      [false, false],
    );
    check(
      codec.parseRowsAs(
        'a|b|c\n1|2|3\n2|3|4',
        (row, i) => i.isOdd ? null : row,
      ),
      [
        ['a', 'b', 'c'],
        ['2', '3', '4'],
      ],
    );
  });
  test('dsv("|").parseRows(string, row) invokes row(d, i) for each row d, in order', () {
    final seen = <(List<String>, int)>[];
    codec.parseRowsAs<Never>('a\n1\n2\n3\n4', (row, i) {
      seen.add((row, i));
      return null;
    });
    expect(seen, hasLength(5));
    for (var i = 0; i < 5; i++) {
      expect(seen[i].$1, [if (i == 0) 'a' else '$i']);
      expect(seen[i].$2, i);
    }
  });
  test('dsv("|").format(array) takes an array of objects as input', () {
    check(
      codec.format([
        {'a': 1, 'b': 2, 'c': 3},
      ]),
      'a|b|c\n1|2|3',
    );
  });
  test('dsv("|").format(array) escapes field names and values containing delimiters', () {
    check(
      codec.format([
        {'foo|bar': true},
      ]),
      '"foo|bar"\ntrue',
    );
    check(
      codec.format([
        {'field': 'foo|bar'},
      ]),
      'field\n"foo|bar"',
    );
  });
  test('dsv("|").format(array) computes the union of all fields', () {
    check(
      codec.format([
        {'a': 1},
        {'a': 1, 'b': 2},
        {'a': 1, 'b': 2, 'c': 3},
        {'b': 1, 'c': 2},
        {'c': 1},
      ]),
      'a|b|c\n1||\n1|2|\n1|2|3\n|1|2\n||1',
    );
  });
  test('dsv("|").format(array) orders fields by first-seen', () {
    check(
      codec.format([
        {'a': 1, 'b': 2},
        {'c': 3, 'b': 4},
        {'c': 5, 'a': 1, 'b': 2},
      ]),
      'a|b|c\n1|2|\n|4|3\n1|2|5',
    );
  });
  test('dsv("|").format(array, columns) observes the specified array of column names', () {
    check(
      codec.format(
        [
          {'a': 1, 'b': 2, 'c': 3},
        ],
        ['c', 'b', 'a'],
      ),
      'c|b|a\n3|2|1',
    );
    check(
      codec.format(
        [
          {'a': 1, 'b': 2, 'c': 3},
        ],
        ['c', 'a'],
      ),
      'c|a\n3|1',
    );
    check(
      codec.format([
        {'a': 1, 'b': 2, 'c': 3},
      ], []),
      '\n',
    );
    check(
      codec.format(
        [
          {'a': 1, 'b': 2, 'c': 3},
        ],
        ['d'],
      ),
      'd\n',
    );
  });
  test(
    'dsv("|").formatRows(array) takes an array of array of string as input',
    () {
      check(
        codec.formatRows([
          ['a', 'b', 'c'],
          ['1', '2', '3'],
        ]),
        'a|b|c\n1|2|3',
      );
    },
  );
  test('dsv("|").formatRows(array) separates lines using Unix newline', () {
    check(codec.formatRows([[], []]), '\n');
  });
  test('dsv("|").formatRows(array) does not strip whitespace', () {
    check(
      codec.formatRows([
        ['a ', ' b', 'c'],
        ['1', '2', '3 '],
      ]),
      'a | b|c\n1|2|3 ',
    );
  });
  test('dsv("|").formatRows(array) does not quote simple values', () {
    check(
      codec.formatRows([
        ['a'],
        [1],
      ]),
      'a\n1',
    );
  });
  test('dsv("|").formatRows(array) escapes double quotes', () {
    check(
      codec.formatRows([
        ['"fish"'],
      ]),
      '"""fish"""',
    );
  });
  test('dsv("|").formatRows(array) escapes Unix newlines', () {
    check(
      codec.formatRows([
        ['new\nline'],
      ]),
      '"new\nline"',
    );
  });
  test('dsv("|").formatRows(array) escapes Windows newlines', () {
    check(
      codec.formatRows([
        ['new\rline'],
      ]),
      '"new\rline"',
    );
  });
  test('dsv("|").formatRows(array) escapes values containing delimiters', () {
    check(
      codec.formatRows([
        ['oxford|tab'],
      ]),
      '"oxford|tab"',
    );
  });
  test('dsv("|").formatRow(array) takes a single array of string as input', () {
    check(codec.formatRow(['a', 'b', 'c']), 'a|b|c');
  });
}
