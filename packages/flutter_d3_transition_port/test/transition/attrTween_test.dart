// Ported from d3-transition v3.0.1 test/transition/attrTween-test.js (ISC, Mike Bostock).
// The names of the upstream cases stay whole.
// ignore_for_file: file_names, lines_longer_than_80_chars

import 'package:test/test.dart';

void main() {
  // Each case reads or writes the DOM attribute: D3 ADR 0039 gives the typed
  // tweens of a Dart object in their place.
  const reason = 'n/a: no DOM: the typed tweens of D3 ADR 0039';
  for (final label in [
    'transition.attrTween(name, value) defines an attribute tween using the interpolator returned by the specified function',
    'transition.attrTween(name, value) invokes the value function with the expected context and arguments',
    'transition.attrTween(name, value) passes the eased time to the interpolator',
    'transition.attrTween(name, value) allows the specified function to return null for a noop',
    'transition.attrTween(name, value) defines a namespaced attribute tween using the interpolator returned by the specified function',
    'transition.attrTween(name, value) coerces the specified name to a string',
    'transition.attrTween(name, value) throws an error if value is not null and not a function',
    'transition.attrTween(name, null) removes the specified attribute tween',
    'transition.attrTween(name) returns the attribute tween with the specified name',
    'transition.attrTween(name) coerces the specified name to a string',
  ]) {
    test(label, () {}, skip: reason);
  }
}
