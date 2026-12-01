// Ported from d3-transition v3.0.1 test/transition/style-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the CSS style: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.style(name, value) creates an tween to the specified value',
    'transition.style(name, value) creates an tween to the value returned by the specified function',
    'transition.style(name, value) immediately evaluates the specified function with the expected context and arguments',
    'transition.style(name, value) recycles tweens ',
    'transition.style(name, value) constructs an interpolator using the current value on start',
    'transition.style(name, null) creates an tween which removes the specified style post-start',
    'transition.style(name, null) creates an tween which removes the specified style post-start',
    'transition.style(name, value) creates an tween which removes the specified style post-start if the specified function returns null',
    'transition.style(name, constant) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.style(name, function) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.style(name, value) interpolates numbers',
    'transition.style(name, constant) uses interpolateNumber if value is a number',
    'transition.style(name, function) uses interpolateNumber if value is a number',
    'transition.style(name, value) interpolates strings',
    'transition.style(name, value) interpolates colors',
    'transition.style(name, value) creates an styleTween with the specified name',
    'transition.style(name, value) creates a tween with the name "style.name"',
  ]) {
    test(label, () {}, skip: reason);
  }
}
