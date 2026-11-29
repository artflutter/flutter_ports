// Original code, not ported from d3-dsv: pinned Node.js parity.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

import 'd3_dsv_reference.dart';

void main() {
  test('reference engine is pinned', () {
    expect(referenceEngine, 'v24.22.1 darwin-arm64');
  });
  test('Node.js scanner vectors', () {
    for (final (delimiter, input, rows) in parseVectors) {
      expect(
        dsvFormat(delimiter).parseRows(input),
        rows,
        reason: '$delimiter: $input',
      );
    }
  });
  test('Node.js inferred values', () {
    for (final (input, kind, text) in autoVectors) {
      final value = autoType({'v': input})['v']!;
      final actualKind = switch (value) {
        DsvNull() => 'null',
        DsvBool() => 'boolean',
        DsvNumber() => 'number',
        DsvDate() => 'date',
        DsvString() => 'string',
      };
      expect(actualKind, kind, reason: input);
      final actualText = switch (value) {
        DsvNull() => 'null',
        DsvString(:final value) => value,
        _ => csvFormatValue(value),
      };
      expect(actualText, text, reason: input);
    }
  });
}
