// Ported from d3-transition v3.0.1 test/transition/styleTween-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: file_names, lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the CSS style: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.styleTween(name, value) defines a style tween using the interpolator returned by the specified function',
    'transition.styleTween(name, value, priority) defines a style tween using the interpolator returned by the specified function',
    'transition.styleTween(name, value) invokes the value function with the expected context and arguments',
    'transition.styleTween(name, value) passes the eased time to the interpolator',
    'transition.styleTween(name, value) allows the specified function to return null for a noop',
    'transition.styleTween(name, value) coerces the specified name to a string',
    'transition.styleTween(name, value) throws an error if value is not null and not a function',
    'transition.styleTween(name, null) removes the specified style tween',
    'transition.styleTween(name) returns the style tween with the specified name',
    'transition.styleTween(name) coerces the specified name to a string',
  ]) {
    test(label, () {}, skip: reason);
  }
}
