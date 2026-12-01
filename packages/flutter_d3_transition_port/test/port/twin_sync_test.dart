// Original code, not ported from d3-transition: the twin files stay equal.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('scenario_baseline.dart is scenario.dart with the baseline import', () {
    final port = File('test/port/twin/scenario.dart').readAsStringSync();
    final baseline = File('test/port/twin/scenario_baseline.dart')
        .readAsStringSync();
    expect(
      baseline,
      port.replaceFirst(
        "import 'package:flutter_d3_transition_port/d3_transition.dart';",
        // The formatter puts a blank line before a relative import.
        "\nimport '../../support/baseline/baseline_transition.dart';",
      ),
    );
  });
}
