// Original code, not ported from d3-dsv: typed spec assertions.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

void check<T>(T actual, T expected) {
  expect(actual, expected);
  if (actual is DsvParsedTable<DsvRow> && expected is DsvParsedTable<DsvRow>) {
    expect(actual.columns, expected.columns);
  }
}

DsvParsedTable<T> table<T>(List<T> rows, List<String> columns) =>
    DsvParsedTable(rows, columns);

class const Fish() {
  @override
  String toString() => '"fish"';
}
