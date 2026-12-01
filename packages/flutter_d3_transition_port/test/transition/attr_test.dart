// Ported from d3-transition v3.0.1 test/transition/attr-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM attribute: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.attr(name, value) creates an tween to the specified value',
    'transition.attr(name, value) creates a namespaced tween to the specified value',
    'transition.attr(name, value) creates an tween to the value returned by the specified function',
    'transition.attr(name, value) creates a namespaced tween to the value returned by the specified function',
    'transition.attr(name, constant) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.attr(ns:name, constant) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.attr(name, function) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.attr(ns:name, function) is a noop if the string-coerced value matches the current value on tween initialization',
    'transition.attr(name, constant) uses interpolateNumber if value is a number',
    'transition.attr(name, function) uses interpolateNumber if value is a number',
    'transition.attr(name, value) immediately evaluates the specified function with the expected context and arguments',
    'transition.attr(name, value) constructs an interpolator using the current value on start',
    'transition.attr(name, null) creates an tween which removes the specified attribute post-start',
    'transition.attr(name, null) creates an tween which removes the specified namespaced attribute post-start',
    'transition.attr(name, value) creates an tween which removes the specified attribute post-start if the specified function returns null',
    'transition.attr(name, value) creates an tween which removes the specified namespaced attribute post-start if the specified function returns null',
    'transition.attr(name, value) interpolates numbers',
    'transition.attr(name, value) interpolates strings',
    'transition.attr(name, value) interpolates colors',
    'transition.attr(name, value) creates an attrTween with the specified name',
    'transition.attr(name, value) creates a tween with the name "attr.name"',
  ]) {
    test(label, () {}, skip: reason);
  }
}
