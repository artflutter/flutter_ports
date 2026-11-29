// Ported from d3-dsv v3.0.1 test/csv-test.js (ISC, Mike Bostock).
// Upstream case names remain unchanged.
// ignore_for_file: lines_longer_than_80_chars
// DIVERGES(d3-dsv): harness-dsv-typed-tests, native forms.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

import 'port/spectrum.dart';
import 'port/support.dart';

void main() {
  final codec = dsvFormat(',');
  test('csvParse(string) returns the expected objects', () {
    check(
      codec.parse('a,b,c\n1,2,3\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('Hello,World\n42,"""fish"""\n'),
      table(
        [
          {'Hello': '42', 'World': '"fish"'},
        ],
        ['Hello', 'World'],
      ),
    );
  });
  test('csvParse(string) does not strip whitespace', () {
    check(
      codec.parse('a,b,c\n 1, 2 ,3 '),
      table(
        [
          {'a': ' 1', 'b': ' 2 ', 'c': '3 '},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) treats empty fields as the empty string', () {
    check(
      codec.parse('a,b,c\n1,,3'),
      table(
        [
          {'a': '1', 'b': '', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test(
    'csvParse(string) treats a trailing empty field as the empty string',
    () {
      check(
        codec.parse('a,b,c\n1,2,\n1,2,\n'),
        table(
          [
            {'a': '1', 'b': '2', 'c': ''},
            {'a': '1', 'b': '2', 'c': ''},
          ],
          ['a', 'b', 'c'],
        ),
      );
    },
  );
  test('csvParse(string) treats a trailing empty field on the last line as the empty string', () {
    check(
      codec.parse('a,b,c\n1,2,\n1,2,'),
      table(
        [
          {'a': '1', 'b': '2', 'c': ''},
          {'a': '1', 'b': '2', 'c': ''},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) treats quoted empty strings as the empty string', () {
    check(
      codec.parse('a,b,c\n1,"",3'),
      table(
        [
          {'a': '1', 'b': '', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test(
    'csvParse(string) allows the last field to have unterminated quotes',
    () {
      check(
        codec.parse('a,b,c\n1,2,"3'),
        table(
          [
            {'a': '1', 'b': '2', 'c': '3'},
          ],
          ['a', 'b', 'c'],
        ),
      );
      check(
        codec.parse('a,b,c\n1,2,"'),
        table(
          [
            {'a': '1', 'b': '2', 'c': ''},
          ],
          ['a', 'b', 'c'],
        ),
      );
    },
  );
  test('csvParse(string) ignores a blank last line', () {
    check(
      codec.parse('a,b,c\n1,2,3\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) treats a blank non-last line as a single-column empty string', () {
    check(
      codec.parse('a,b,c\n1,2,3\n\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
          {'a': '', 'b': '', 'c': ''},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) returns empty strings for missing columns', () {
    check(
      codec.parse('a,b,c\n1\n1,2'),
      table(
        [
          {'a': '1', 'b': '', 'c': ''},
          {'a': '1', 'b': '2', 'c': ''},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) does not ignore a whitespace-only last line', () {
    check(
      codec.parse('a,b,c\n1,2,3\n '),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
          {'a': ' ', 'b': '', 'c': ''},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) parses quoted values', () {
    check(
      codec.parse('a,b,c\n"1",2,3'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
    check(
      codec.parse('a,b,c\n"1",2,3\n'),
      table(
        [
          {'a': '1', 'b': '2', 'c': '3'},
        ],
        ['a', 'b', 'c'],
      ),
    );
  });
  test('csvParse(string) parses quoted values with quotes', () {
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
  test('csvParse(string) parses quoted values with newlines', () {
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
  test('csvParse(string) observes Unix, Mac and DOS newlines', () {
    check(
      codec.parse('a,b,c\n1,2,3\n4,5,"6"\n7,8,9'),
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
      codec.parse('a,b,c\r1,2,3\r4,5,"6"\r7,8,9'),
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
      codec.parse('a,b,c\r\n1,2,3\r\n4,5,"6"\r\n7,8,9'),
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
  test('csvParse(string) returns columns in the input order', () {
    check(codec.parse('a,b,c\n').columns, ['a', 'b', 'c']);
    check(codec.parse('a,c,b\n').columns, ['a', 'c', 'b']);
    check(codec.parse('a,0,1\n').columns, ['a', '0', '1']);
    check(codec.parse('1,0,a\n').columns, ['1', '0', 'a']);
  });
  test('csvParse(string) passes the csv-spectrum test suite', () {
    for (final sample in spectrumSamples) {
      check(codec.parse(sample.$1), sample.$2);
    }
  });
  test('csvParse(string, row) returns the expected converted objects', () {
    final result = codec.parseAs(
      'Hello,World\n42,"""fish"""\n',
      (row, i, columns) => (-int.parse(row['Hello']!), row['World']!),
    );
    check(result, [(-42, '"fish"')]);
    check(result.columns, ['Hello', 'World']);
    check(
      codec.parseAs('a,b,c\n1,2,3\n2,3,4', (row, i, columns) => row),
      codec.parse('a,b,c\n1,2,3\n2,3,4'),
    );
  });
  test('csvParse(string, row) skips rows if row returns null or undefined', () {
    check(
      codec.parseAs<bool>(
        'field\n42\n\n\n\n',
        (row, i, columns) => i == 1 || i == 2 ? null : false,
      ),
      [false, false],
    );
    check(
      codec.parseAs(
        'a,b,c\n1,2,3\n2,3,4',
        (row, i, columns) => int.parse(row['a']!).isOdd ? null : row,
      ),
      [
        {'a': '2', 'b': '3', 'c': '4'},
      ],
    );
  });
  test('csvParse(string, row) calls row(d, i) for each row d, in order', () {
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
    'csvParseRows(string) returns the expected array of array of string',
    () {
      check(codec.parseRows('a,b,c'), [
        ['a', 'b', 'c'],
      ]);
      check(codec.parseRows('a,b,c\n1,2,3'), [
        ['a', 'b', 'c'],
        ['1', '2', '3'],
      ]);
    },
  );
  test('csvParseRows(string) does not strip whitespace', () {
    check(codec.parseRows(' 1, 2 ,3 '), [
      [' 1', ' 2 ', '3 '],
    ]);
  });
  test('csvParseRows(string) treats empty fields as the empty string', () {
    check(codec.parseRows('1,,3'), [
      ['1', '', '3'],
    ]);
  });
  test(
    'csvParseRows(string) treats a trailing empty field as the empty string',
    () {
      check(codec.parseRows('1,2,\n1,2,3'), [
        ['1', '2', ''],
        ['1', '2', '3'],
      ]);
    },
  );
  test('csvParseRows(string) treats a trailing empty field on the last line as the empty string', () {
    check(codec.parseRows('1,2,\n'), [
      ['1', '2', ''],
    ]);
    check(codec.parseRows('1,2,'), [
      ['1', '2', ''],
    ]);
  });
  test(
    'csvParseRows(string) treats quoted empty strings as the empty string',
    () {
      check(codec.parseRows('"",2,3'), [
        ['', '2', '3'],
      ]);
      check(codec.parseRows('1,"",3'), [
        ['1', '', '3'],
      ]);
      check(codec.parseRows('1,2,""'), [
        ['1', '2', ''],
      ]);
    },
  );
  test(
    'csvParseRows(string) allows the last field to have unterminated quotes',
    () {
      check(codec.parseRows('1,2,"3'), [
        ['1', '2', '3'],
      ]);
      check(codec.parseRows('1,2,"'), [
        ['1', '2', ''],
      ]);
    },
  );
  test('csvParseRows(string) ignores a blank last line', () {
    check(codec.parseRows('1,2,3\n'), [
      ['1', '2', '3'],
    ]);
  });
  test('csvParseRows(string) treats a blank non-last line as a single-column empty string', () {
    check(codec.parseRows('1,2,3\n\n'), [
      ['1', '2', '3'],
      [''],
    ]);
    check(codec.parseRows('1,2,3\n""\n'), [
      ['1', '2', '3'],
      [''],
    ]);
  });
  test('csvParseRows(string) can return rows of varying length', () {
    check(codec.parseRows('1\n1,2\n1,2,3'), [
      ['1'],
      ['1', '2'],
      ['1', '2', '3'],
    ]);
  });
  test('csvParseRows(string) does not ignore a whitespace-only last line', () {
    check(codec.parseRows('1,2,3\n '), [
      ['1', '2', '3'],
      [' '],
    ]);
  });
  test('csvParseRows(string) parses quoted values', () {
    check(codec.parseRows('"1",2,3\n'), [
      ['1', '2', '3'],
    ]);
    check(codec.parseRows('"hello"'), [
      ['hello'],
    ]);
  });
  test('csvParseRows(string) parses quoted values with quotes', () {
    check(codec.parseRows('"""hello"""'), [
      ['"hello"'],
    ]);
  });
  test('csvParseRows(string) parses quoted values with newlines', () {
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
  test('csvParseRows(string) parses Unix, Mac and DOS newlines', () {
    check(codec.parseRows('a,b,c\n1,2,3\n4,5,"6"\n7,8,9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
    check(codec.parseRows('a,b,c\r1,2,3\r4,5,"6"\r7,8,9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
    check(codec.parseRows('a,b,c\r\n1,2,3\r\n4,5,"6"\r\n7,8,9'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ]);
  });
  test('csvParseRows("") returns the empty array', () {
    check(codec.parseRows(''), <List<String>>[]);
  });
  test('csvParseRows("\n") returns an array of one empty string', () {
    check(codec.parseRows('\n'), [
      [''],
    ]);
    check(codec.parseRows('\r'), [
      [''],
    ]);
    check(codec.parseRows('\r\n'), [
      [''],
    ]);
  });
  test('csvParseRows("\n\n") returns an array of two empty strings', () {
    check(codec.parseRows('\n\n'), [
      [''],
      [''],
    ]);
  });
  test('csvParseRows(string, row) returns the expected converted array of array of string', () {
    check(
      codec.parseRowsAs(
        'Hello,World\n42,"""fish"""\n',
        (row, i) => i == 0 ? row : ['${-int.parse(row[0])}', row[1]],
      ),
      [
        ['Hello', 'World'],
        ['-42', '"fish"'],
      ],
    );
    check(
      codec.parseRowsAs('a,b,c\n1,2,3\n2,3,4', (row, i) => row),
      codec.parseRows('a,b,c\n1,2,3\n2,3,4'),
    );
  });
  test(
    'csvParseRows(string, row) skips rows if row returns null or undefined',
    () {
      check(
        codec.parseRowsAs<bool>(
          'field\n42\n\n\n',
          (row, i) => i == 1 || i == 2 ? null : false,
        ),
        [false, false],
      );
      check(
        codec.parseRowsAs(
          'a,b,c\n1,2,3\n2,3,4',
          (row, i) => i.isOdd ? null : row,
        ),
        [
          ['a', 'b', 'c'],
          ['2', '3', '4'],
        ],
      );
    },
  );
  test(
    'csvParseRows(string, row) invokes row(d, i) for each row d, in order',
    () {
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
    },
  );
  test('csvFormat(array) takes an array of objects as input', () {
    check(
      codec.format([
        {'a': 1, 'b': 2, 'c': 3},
      ]),
      'a,b,c\n1,2,3',
    );
  });
  test('csvFormat(array) converts dates to ISO 8601', () {
    check(
      codec.format([
        {'date': DateTime.utc(2018)},
      ]),
      'date\n2018-01-01',
    );
    check(
      codec.format([
        {'date': DateTime.utc(2018, 1, 1, 8).toLocal()},
      ]),
      'date\n2018-01-01T08:00Z',
    );
  });
  test(
    'csvFormat(array) escapes field names and values containing delimiters',
    () {
      check(
        codec.format([
          {'foo,bar': true},
        ]),
        '"foo,bar"\ntrue',
      );
      check(
        codec.format([
          {'field': 'foo,bar'},
        ]),
        'field\n"foo,bar"',
      );
    },
  );
  test('csvFormat(array) computes the union of all fields', () {
    check(
      codec.format([
        {'a': 1},
        {'a': 1, 'b': 2},
        {'a': 1, 'b': 2, 'c': 3},
        {'b': 1, 'c': 2},
        {'c': 1},
      ]),
      'a,b,c\n1,,\n1,2,\n1,2,3\n,1,2\n,,1',
    );
  });
  test('csvFormat(array) orders fields by first-seen', () {
    check(
      codec.format([
        {'a': 1, 'b': 2},
        {'c': 3, 'b': 4},
        {'c': 5, 'a': 1, 'b': 2},
      ]),
      'a,b,c\n1,2,\n,4,3\n1,2,5',
    );
  });
  test(
    'csvFormat(array, columns) observes the specified array of column names',
    () {
      check(
        codec.format(
          [
            {'a': 1, 'b': 2, 'c': 3},
          ],
          ['c', 'b', 'a'],
        ),
        'c,b,a\n3,2,1',
      );
      check(
        codec.format(
          [
            {'a': 1, 'b': 2, 'c': 3},
          ],
          ['c', 'a'],
        ),
        'c,a\n3,1',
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
    },
  );
  test('csvFormat(array, columns) coerces column names to strings', () {
    check(
      codec.format(
        [
          {'a': 1, 'b': 2, '"fish"': 3},
        ],
        ['"fish"'],
      ),
      '"""fish"""\n3',
    );
    check(
      codec.format(
        [
          {'a': 1, 'b': 2, 'c': 3},
        ],
        ['a', '', 'b', '', 'c'],
      ),
      'a,,b,,c\n1,,2,,3',
    );
  });
  test('csvFormat(array, columns) coerces field values to strings', () {
    check(
      codec.format([
        {'a': const Fish()},
      ]),
      'a\n"""fish"""',
    );
    check(
      codec.format([
        {'a': null, 'b': null, 'c': 3},
      ]),
      'a,b,c\n,,3',
    );
  });
  test('csvFormatBody(array) omits the header row', () {
    check(
      codec.formatBody([
        {'a': 1, 'b': 2},
        {'c': 3, 'b': 4},
        {'c': 5, 'a': 1, 'b': 2},
      ]),
      '1,2,\n,4,3\n1,2,5',
    );
  });
  test('csvFormatBody(array, columns) omits the header row', () {
    check(
      codec.formatBody(
        [
          {'a': 1, 'b': 2},
          {'c': 3, 'b': 4},
          {'c': 5, 'a': 1, 'b': 2},
        ],
        ['a', 'b'],
      ),
      '1,2\n,4\n1,2',
    );
  });
  test('csvFormatRows(array) takes an array of array of string as input', () {
    check(
      codec.formatRows([
        ['a', 'b', 'c'],
        ['1', '2', '3'],
      ]),
      'a,b,c\n1,2,3',
    );
  });
  test('csvFormatRows(array) separates lines using Unix newline', () {
    check(codec.formatRows([[], []]), '\n');
  });
  test('csvFormatRows(array) converts dates to ISO 8601', () {
    check(
      codec.formatRows([
        [DateTime.utc(2018)],
      ]),
      '2018-01-01',
    );
    check(
      codec.formatRows([
        [DateTime.utc(2018, 1, 1, 8).toLocal()],
      ]),
      '2018-01-01T08:00Z',
    );
  });
  test('csvFormatRows(array) does not strip whitespace', () {
    check(
      codec.formatRows([
        ['a ', ' b', 'c'],
        ['1', '2', '3 '],
      ]),
      'a , b,c\n1,2,3 ',
    );
  });
  test('csvFormatRows(array) does not quote simple values', () {
    check(
      codec.formatRows([
        ['a'],
        [1],
      ]),
      'a\n1',
    );
  });
  test('csvFormatRows(array) escapes double quotes', () {
    check(
      codec.formatRows([
        ['"fish"'],
      ]),
      '"""fish"""',
    );
  });
  test('csvFormatRows(array) escapes Unix newlines', () {
    check(
      codec.formatRows([
        ['new\nline'],
      ]),
      '"new\nline"',
    );
  });
  test('csvFormatRows(array) escapes Windows newlines', () {
    check(
      codec.formatRows([
        ['new\rline'],
      ]),
      '"new\rline"',
    );
  });
  test('csvFormatRows(array) escapes values containing delimiters', () {
    check(
      codec.formatRows([
        ['oxford,comma'],
      ]),
      '"oxford,comma"',
    );
  });
  test('csvFormatRow(array) takes a single array of string as input', () {
    check(codec.formatRow(['a', 'b', 'c']), 'a,b,c');
  });
}
