// Original code, not ported from d3-ease: the pure library of the package.
/// d3-ease 3.0.1 in native Dart, with no Flutter import (ADR 0011).
///
/// The library exports each file of the port that does not import Flutter:
/// the 31 names of `src/index.js`, the module easings, `EaseFunction`,
/// `Ease` and the version. Each public API is statically typed:
///
/// ```dart
/// easeCubicInOut(0.25); // 0.0625
/// easePolyInOut.exponent(4)(0.25);
/// easeBackOut.overshoot(2.5)(0.5);
/// easeElasticOut.amplitude(1.2).period(0.4)(0.5);
/// ```
///
/// The library compiles for the VM, for JavaScript and for WebAssembly with
/// no Flutter engine.
library;

export 'package:flutter_d3_ease_port/src/back.dart';
export 'package:flutter_d3_ease_port/src/bounce.dart';
export 'package:flutter_d3_ease_port/src/circle.dart';
export 'package:flutter_d3_ease_port/src/cubic.dart';
export 'package:flutter_d3_ease_port/src/ease.dart';
export 'package:flutter_d3_ease_port/src/elastic.dart';
export 'package:flutter_d3_ease_port/src/exp.dart';
export 'package:flutter_d3_ease_port/src/index.dart';
export 'package:flutter_d3_ease_port/src/linear.dart';
export 'package:flutter_d3_ease_port/src/math.dart';
export 'package:flutter_d3_ease_port/src/poly.dart';
export 'package:flutter_d3_ease_port/src/quad.dart';
export 'package:flutter_d3_ease_port/src/sin.dart';
export 'package:flutter_d3_ease_port/src/upstream.dart';
