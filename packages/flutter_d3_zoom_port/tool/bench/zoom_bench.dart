// Original code, not ported from d3-zoom: optimized package benchmark suite.
// Prints JSONL benchmark lines to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';

import 'bench_runner.dart';

/// Runs the optimized `flutter_d3_zoom_port` benchmark cases.
List<String> runBenchmarks() {
  const t = ZoomTransform(2.35, -142.5, 88.25);
  const extent = ((0.0, 0.0), (800.0, 600.0));
  const scaleExtent = (0.5, 16.0);
  const translateExtent = ((-200.0, -150.0), (1000.0, 750.0));
  final src = benchPointsSrc;
  final dst = benchPointsDst;
  final deltas = benchWheelDeltas;
  final xScale = scaleLinear(domain: const [0, 100], range: const [0, 800]);
  final xTarget = xScale.copy();

  final wheelBehavior = zoom()
    ..extent = extent
    ..scaleExtent = scaleExtent
    ..translateExtent = translateExtent
    ..wheelDelay = 0;

  final pinchBehavior = zoom()
    ..extent = extent
    ..scaleExtent = scaleExtent
    ..translateExtent = translateExtent;

  return runZoomCases({
    'apply.batch.1024': (
      1024,
      () {
        t.applyInto(src, dst);
        return dst[0] + dst[2047];
      },
    ),
    'invert.batch.1024': (
      1024,
      () {
        t.invertInto(src, dst);
        return dst[0] + dst[2047];
      },
    ),
    'apply.scalar': (
      1024,
      () {
        var acc = 0.0;
        for (var i = 0; i < 2048; i += 2) {
          acc += t.applyX(src[i]) + t.applyY(src[i + 1]);
        }
        return acc;
      },
    ),
    'invert.scalar': (
      1024,
      () {
        var acc = 0.0;
        for (var i = 0; i < 2048; i += 2) {
          acc += t.invertX(src[i]) + t.invertY(src[i + 1]);
        }
        return acc;
      },
    ),
    'scale.translate': (
      1024,
      () {
        var cur = zoomIdentity;
        for (var i = 0; i < 1024; i++) {
          cur = cur.scale(1.0005).translate(0.5, -0.25);
        }
        return cur.k + cur.x + cur.y;
      },
    ),
    'constrain.bounded': (
      1024,
      () {
        var acc = 0.0;
        for (var i = 0; i < 1024; i++) {
          final c = defaultZoomConstrain(
            ZoomTransform(2.5, -400.0 + i * 0.8, 300.0 - i * 0.6),
            extent,
            translateExtent,
          );
          acc += c.x + c.y;
        }
        return acc;
      },
    ),
    'constrain.unbounded': (
      1024,
      () {
        var acc = 0.0;
        for (var i = 0; i < 1024; i++) {
          final c = defaultZoomConstrain(
            ZoomTransform(2.5, -400.0 + i * 0.8, 300.0 - i * 0.6),
            extent,
            defaultTranslateExtent,
          );
          acc += c.x + c.y;
        }
        return acc;
      },
    ),
    'rescaleX.linear': (
      256,
      () {
        var acc = 0.0;
        for (var i = 0; i < 256; i++) {
          final rx = ZoomTransform(
            1.5 + i * 0.01,
            -i * 1.2,
            0,
          ).rescaleX(xScale);
          acc += rx.domain[0] + rx.domain[1];
        }
        return acc;
      },
    ),
    'rescaleX.into': (
      256,
      () {
        var acc = 0.0;
        for (var i = 0; i < 256; i++) {
          ZoomTransform(
            1.5 + i * 0.01,
            -i * 1.2,
            0,
          ).rescaleXInto(xScale, xTarget);
          acc += xTarget.domain[0] + xTarget.domain[1];
        }
        return acc;
      },
    ),
    'gesture.wheel': (
      1024,
      () {
        wheelBehavior.transform(zoomIdentity);
        for (var i = 0; i < 1024; i++) {
          wheelBehavior.handleWheelAt(deltas[i], 400, 300);
        }
        final cur = wheelBehavior.currentTransform;
        return cur.k + cur.x + cur.y;
      },
    ),
    'gesture.pinch': (
      1024,
      () {
        pinchBehavior
          ..transform(zoomIdentity)
          ..handlePointerStart(1, 200, 300)
          ..handlePointerStart(2, 600, 300);
        for (var i = 0; i < 1024; i++) {
          final d = (i & 63) * 2.0;
          if (i.isEven) {
            pinchBehavior.handlePointerMove(1, 200 - d, 300 + d * 0.2);
          } else {
            pinchBehavior.handlePointerMove(2, 600 + d, 300 - d * 0.2);
          }
        }
        pinchBehavior
          ..handlePointerEnd(1)
          ..handlePointerEnd(2);
        final cur = pinchBehavior.currentTransform;
        return cur.k + cur.x + cur.y;
      },
    ),
  });
}

void main() {
  runBenchmarks().forEach(print);
}
