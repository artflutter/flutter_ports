// Original code, not ported from d3-ease: the baseline benchmark.
// The cases of ease_bench.dart on the frozen first port.
// ignore_for_file: avoid_print

import 'dart:typed_data';

import '../../test/port/baseline_ease.dart';
import 'bench_runner.dart';

/// Runs the cases of ease_bench.dart on the baseline port.
List<String> runBenchmarks() {
  final polyIn25 = baselinePolyIn.exponent(2.5);
  final polyOut4 = baselinePolyOut.exponent(4);
  return runCases({
    'linear': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineLinear(ts[i]);
      }
      return s;
    },
    'quad.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineQuadInOut(ts[i]);
      }
      return s;
    },
    'cubic.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineCubicInOut(ts[i]);
      }
      return s;
    },
    'poly.in.3': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselinePolyIn(ts[i]);
      }
      return s;
    },
    'poly.inOut.3': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselinePolyInOut(ts[i]);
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
        s += baselineSinInOut(ts[i]);
      }
      return s;
    },
    'exp.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineExpInOut(ts[i]);
      }
      return s;
    },
    'circle.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineCircleInOut(ts[i]);
      }
      return s;
    },
    'bounce.out': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineBounceOut(ts[i]);
      }
      return s;
    },
    'bounce.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineBounceInOut(ts[i]);
      }
      return s;
    },
    'back.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineBackInOut(ts[i]);
      }
      return s;
    },
    'elastic.out': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineElasticOut(ts[i]);
      }
      return s;
    },
    'elastic.inOut': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineElasticInOut(ts[i]);
      }
      return s;
    },
    'create.poly': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselinePolyIn.exponent(2 + (i & 3))(ts[i]);
      }
      return s;
    },
    'create.elastic': (Float64List ts) {
      var s = 0.0;
      for (var i = 0; i < ts.length; i++) {
        s += baselineElasticOut.amplitude(1.2).period(0.3 + (i & 3) * 0.05)(
          ts[i],
        );
      }
      return s;
    },
  });
}

void main() => runBenchmarks().forEach(print);
