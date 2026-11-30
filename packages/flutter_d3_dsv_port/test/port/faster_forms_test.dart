// Original code, not ported from d3-dsv: test support.
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

import 'baseline.dart' as baseline;
import 'd3_dsv_reference.dart';

void main() {
  test('UTF-16 scanner and buffered formatter match baseline', () {
    for (final (delimiter, input, _) in parseVectors) {
      final fast = dsvFormat(delimiter);
      final slow = baseline.dsvFormat(delimiter);
      expect(fast.parseRows(input), slow.parseRows(input), reason: input);
      final rows = fast.parseRows(input);
      expect(fast.formatRows(rows), slow.formatRows(rows));
      final records = fast.parse(input);
      expect(fast.format(records), slow.format(records));
      expect(fast.formatBody(records), slow.formatBody(records));
    }
  });
  test('ISO classifier matches baseline on valid inputs', () {
    for (final input in [
      '',
      'true',
      'false',
      '42',
      '1e4',
      '2018-01',
      '2018T00:00Z',
      'text',
    ]) {
      expect(
        csvFormatValue(autoType({'v': input})['v']),
        baseline
            .dsvFormat(',')
            .formatValue(baseline.autoType({'v': input})['v']),
      );
    }
  });
}
