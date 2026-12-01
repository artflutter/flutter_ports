// Ported from d3-ease v3.0.1 test/asserts.js (BSD-3-Clause, Mike Bostock).

import 'package:test/test.dart';

/// asserts.js:3 `assertInDelta`: [actual] is strictly within 1e-6 of
/// [expected].
void assertInDelta(double actual, double expected) {
  expect(actual, inExclusiveRange(expected - 1e-6, expected + 1e-6));
}
