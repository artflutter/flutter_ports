// Ported from d3-transition v3.0.1 test/transition/select-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM tree: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.select(selector) selects the descendants matching the specified selector, then derives a transition',
    'transition.select(function) selects the descendants returned by the specified function, then derives a transition',
  ]) {
    test(label, () {}, skip: reason);
  }
}
