// Original code, not ported from d3-ease: the benchmark of the port.
// The cases of ease_bench.mjs on the optimized port.
// ignore_for_file: avoid_print

import 'dart:typed_data';

import 'package:flutter_d3_ease_port/d3_ease.dart';

import 'bench_runner.dart';

/// Runs the cases of ease_bench.mjs on the port.
List<String> runBenchmarks() {
  final polyIn25 = easePolyIn.exponent(2.5);
  final polyOut4 = easePolyOut.exponent(4);
  return runCases({
    'linear': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeLinear(ts[i]);
      }
      return s;
    },
    'quad.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeQuadInOut(ts[i]);
      }
      return s;
    },
    'cubic.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeCubicInOut(ts[i]);
      }
      return s;
    },
    'poly.in.3': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easePolyIn(ts[i]);
      }
      return s;
    },
    'poly.inOut.3': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easePolyInOut(ts[i]);
      }
      return s;
    },
    'poly.in.2.5': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += polyIn25(ts[i]);
      }
      return s;
    },
    'poly.out.4': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += polyOut4(ts[i]);
      }
      return s;
    },
    'sin.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeSinInOut(ts[i]);
      }
      return s;
    },
    'exp.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeExpInOut(ts[i]);
      }
      return s;
    },
    'circle.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeCircleInOut(ts[i]);
      }
      return s;
    },
    'bounce.out': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeBounceOut(ts[i]);
      }
      return s;
    },
    'bounce.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeBounceInOut(ts[i]);
      }
      return s;
    },
    'back.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeBackInOut(ts[i]);
      }
      return s;
    },
    'elastic.out': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeElasticOut(ts[i]);
      }
      return s;
    },
    'elastic.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeElasticInOut(ts[i]);
      }
      return s;
    },
    'create.poly': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easePolyIn.exponent(2 + (i & 3))(ts[i]);
      }
      return s;
    },
    'create.elastic': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += easeElasticOut.amplitude(1.2).period(0.3 + (i & 3) * 0.05)(ts[i]);
      }
      return s;
    },
  });
}

void main() => runBenchmarks().forEach(print);
