// Ported from d3-force v3.0.0 test/asserts.js (ISC, Mike Bostock).

import 'package:flutter_d3_force_port/d3_force.dart';
import 'package:test/test.dart';

/// The expected values of a node: a missing `fx` or `fy` is not compared, as
/// upstream compares `NaN` as equal.
typedef ExpectedNode = ({
  int index,
  double x,
  double y,
  double vx,
  double vy,
  double? fx,
  double? fy,
});

/// Asserts that [actual] has the values of [expected] within [delta].
void assertNodeEqual(
  SimulationNode actual,
  ExpectedNode expected, [
  double delta = 1e-6,
]) {
  expect(
    _nodeEqual(actual, expected, delta),
    isTrue,
    reason: '${_describe(actual)} and $expected should be similar',
  );
}

bool _nodeEqual(SimulationNode actual, ExpectedNode expected, double delta) =>
    actual.index == expected.index &&
    (actual.x - expected.x).abs() < delta &&
    (actual.vx - expected.vx).abs() < delta &&
    (actual.y - expected.y).abs() < delta &&
    (actual.vy - expected.vy).abs() < delta &&
    !_differs(actual.fx, expected.fx, delta) &&
    !_differs(actual.fy, expected.fy, delta);

// Upstream: `!(Math.abs(actual.fx - expected.fx) > delta)`, where a missing
// value is NaN and the comparison is false.
bool _differs(double? actual, double? expected, double delta) =>
    actual != null && expected != null && (actual - expected).abs() > delta;

String _describe(SimulationNode node) =>
    '{index: ${node.index}, x: ${node.x}, y: ${node.y}, vx: ${node.vx}, '
    'vy: ${node.vy}, fx: ${node.fx}, fy: ${node.fy}}';

/// Creates a node with the given start values, as the object literals of the
/// upstream tests.
SimulationNode node({double? x, double? y, double? fx, double? fy}) {
  final node = SimulationNode()
    ..fx = fx
    ..fy = fy;
  if (x != null) node.x = x;
  if (y != null) node.y = y;
  return node;
}
