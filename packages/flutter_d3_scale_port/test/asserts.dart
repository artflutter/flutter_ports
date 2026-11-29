// Ported from d3-scale v4.0.2 test/asserts.js (ISC, Mike Bostock).

import 'package:test/test.dart';

/// asserts.js:3 `assertInDelta(actual, expected, delta)`: [actual] is within
/// [delta] of [expected], item by item for a list (with the same length).
void assertInDelta(Object? actual, Object? expected, [double delta = 1e-6]) {
  expect(
    _inDelta(actual, expected, delta),
    isTrue,
    reason: '$actual should be within $delta of $expected',
  );
}

bool _inDelta(Object? actual, Object? expected, double delta) {
  if (expected is List) {
    if (actual is! List || actual.length != expected.length) return false;
    for (var i = 0; i < expected.length; ++i) {
      if (!_inDelta(actual[i], expected[i], delta)) return false;
    }
    return true;
  }
  if (expected is num && actual is num) {
    return actual >= expected - delta && actual <= expected + delta;
  }
  return false;
}
