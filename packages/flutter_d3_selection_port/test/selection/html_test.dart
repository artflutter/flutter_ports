// Ported from d3-selection v3.0.0 test/selection/html-test.js (ISC, Mike Bostock).

import 'package:test/test.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, no browser innerHTML.

void main() {
  test(
    'selection.html() returns the inner HTML on the first selected element',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.html(value) sets inner HTML on the selected elements',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.html(null) clears the inner HTML on the selected elements',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.html(function) sets the value of the inner HTML on the selected '
    'elements',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'selection.html(function) passes the value function data, index and group',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
