// Ported from d3-transition v3.0.1 test/transition/text-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM text: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.text(value) creates a tween to set the text content to the specified value post-start',
    'transition.text(value) creates a tween to set the text content to the value returned by the specified function post-start',
    'transition.text(value) immediately evaluates the specified function with the expected context and arguments',
    'transition.text(value) creates a tween with the name "text"',
  ]) {
    test(label, () {}, skip: reason);
  }
}
