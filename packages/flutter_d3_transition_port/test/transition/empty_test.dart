// Ported from d3-transition v3.0.1 test/transition/empty-test.js (ISC, Mike Bostock).

import 'package:test/test.dart';

void main() {
  test(
    'transition.empty is the same as selection.empty',
    () {},
    skip: 'n/a: no d3-selection: the method is a method of D3Transition',
  );
}
