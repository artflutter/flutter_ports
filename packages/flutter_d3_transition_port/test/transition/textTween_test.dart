// Ported from d3-transition v3.0.1 test/transition/textTween-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: file_names, lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM text: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.textTween(value) defines a text tween using the interpolator returned by the specified function',
    'transition.textTween() returns the existing text tween',
    'transition.textTween(null) removes an existing text tween',
  ]) {
    test(label, () {}, skip: reason);
  }
}
