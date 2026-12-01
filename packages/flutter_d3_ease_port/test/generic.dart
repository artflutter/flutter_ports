// Ported from d3-ease v3.0.1 test/generic.js (BSD-3-Clause, Mike Bostock).

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// generic.js:1 `out`: the reverse of [easeIn].
EaseFunction out(EaseFunction easeIn) =>
    (t) => 1 - easeIn(1 - t);

/// generic.js:5 `inOut`: [easeIn] on `[0, 0.5]` and its reverse on
/// `[0.5, 1]`.
EaseFunction inOut(EaseFunction easeIn) =>
    (t) => (t < 0.5 ? easeIn(t * 2) : (2 - easeIn((1 - t) * 2))) / 2;
