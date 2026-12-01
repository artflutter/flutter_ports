// Ported from d3-selection v3.0.0 test/window-test.js (ISC, Mike Bostock).

import 'package:test/test.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, no browser Window.

void main() {
  test(
    'window(node) returns node.ownerDocument.defaultView',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'window(document) returns document.defaultView',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'window(window) returns window',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
