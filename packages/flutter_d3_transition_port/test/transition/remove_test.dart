// Ported from d3-transition v3.0.1 test/transition/remove-test.js (ISC, Mike Bostock).

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM tree: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.remove() creates an end listener to remove the element',
    'transition.remove() creates an end listener named end.remove',
  ]) {
    test(label, () {}, skip: reason);
  }
}
