// Original code, not ported from d3-zoom: faster-forms parity twin tests.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

import 'baseline_zoom.dart';

void main() {
  test('optimized ZoomTransform ops match baseline on seeded inputs', () {
    final rng = math.Random(42);
    final src = Float64List(256);
    final dstOpt = Float64List(256);
    final dstBase = Float64List(256);
    final invOpt = Float64List(256);
    final invBase = Float64List(256);

    for (var i = 0; i < src.length; i++) {
      src[i] = (rng.nextDouble() - 0.5) * 2000;
    }

    for (var trial = 0; trial < 100; trial++) {
      final k = 0.05 + rng.nextDouble() * 40;
      final x = (rng.nextDouble() - 0.5) * 4000;
      final y = (rng.nextDouble() - 0.5) * 4000;
      final opt = ZoomTransform(k, x, y);
      final base = BaselineZoomTransform(k, x, y);

      final sk = 0.25 + rng.nextDouble() * 4;
      final tx = (rng.nextDouble() - 0.5) * 200;
      final ty = (rng.nextDouble() - 0.5) * 200;
      final optS = opt.scale(sk);
      final baseS = base.scale(sk);
      expect(optS.k, baseS.k);
      expect(optS.x, baseS.x);
      expect(optS.y, baseS.y);

      final optT = opt.translate(tx, ty);
      final baseT = base.translate(tx, ty);
      expect(optT.k, baseT.k);
      expect(optT.x, baseT.x);
      expect(optT.y, baseT.y);

      opt.applyInto(src, dstOpt);
      base.applyInto(src, dstBase);
      opt.invertInto(dstOpt, invOpt);
      base.invertInto(dstBase, invBase);

      for (var i = 0; i < src.length; i++) {
        expect(dstOpt[i], closeTo(dstBase[i], 1e-11));
        expect(invOpt[i], closeTo(invBase[i], 1e-9));
      }
    }
  });

  test(
    'optimized defaultZoomConstrain matches baseline on bounded & unbounded',
    () {
      final rng = math.Random(1337);
      const extents = <ZoomExtent>[
        ((0, 0), (800, 600)),
        ((20, 40), (780, 560)),
        ((-100, -50), (300, 250)),
      ];
      const translateExtents = <ZoomExtent>[
        defaultTranslateExtent,
        ((0, 0), (800, 600)),
        ((-200, -150), (1000, 750)),
      ];

      for (final e in extents) {
        for (final te in translateExtents) {
          for (var i = 0; i < 60; i++) {
            final k = 0.2 + rng.nextDouble() * 12;
            final x = (rng.nextDouble() - 0.5) * 3000;
            final y = (rng.nextDouble() - 0.5) * 3000;
            final opt = defaultZoomConstrain(ZoomTransform(k, x, y), e, te);
            final base = baselineDefaultConstrain(
              BaselineZoomTransform(k, x, y),
              e,
              te,
            );
            expect(opt.k, closeTo(base.k, 1e-12));
            expect(opt.x, closeTo(base.x, 1e-11));
            expect(opt.y, closeTo(base.y, 1e-11));
          }
        }
      }
    },
  );

  test('optimized rescaleX/rescaleY and in-place variants match baseline', () {
    final rng = math.Random(99);
    final xLin = scaleLinear(domain: const [-50, 150], range: const [0, 800]);
    final yLin = scaleLinear(domain: const [0, 100], range: const [600, 0]);
    final xTime = scaleUtc(
      domain: [DateTime.utc(2020), DateTime.utc(2025)],
      range: const [0, 800],
    );
    final xPoly = scaleLinear(
      domain: const [0, 50, 100],
      range: const [0, 300, 800],
    );
    final xInto = xLin.copy();
    final yInto = yLin.copy();

    for (var i = 0; i < 50; i++) {
      final k = 0.5 + rng.nextDouble() * 10;
      final x = (rng.nextDouble() - 0.5) * 1000;
      final y = (rng.nextDouble() - 0.5) * 1000;
      final opt = ZoomTransform(k, x, y);
      final base = BaselineZoomTransform(k, x, y);

      final optX = opt.rescaleX(xLin);
      final baseX = base.rescaleX(xLin);
      opt.rescaleXInto(xLin, xInto);
      for (var j = 0; j < 2; j++) {
        expect(optX.domain[j], closeTo(baseX.domain[j], 1e-12));
        expect(xInto.domain[j], closeTo(baseX.domain[j], 1e-12));
      }

      final optY = opt.rescaleY(yLin);
      final baseY = base.rescaleY(yLin);
      opt.rescaleYInto(yLin, yInto);
      for (var j = 0; j < 2; j++) {
        expect(optY.domain[j], closeTo(baseY.domain[j], 1e-12));
        expect(yInto.domain[j], closeTo(baseY.domain[j], 1e-12));
      }

      final optTime = opt.rescaleX(xTime);
      final baseTime = base.rescaleX(xTime);
      expect(optTime.domain, baseTime.domain);

      final optPoly = opt.rescaleX(xPoly);
      final basePoly = base.rescaleX(xPoly);
      for (var j = 0; j < 3; j++) {
        expect(optPoly.domain[j], closeTo(basePoly.domain[j], 1e-12));
      }
    }
  });

  test('optimized wheel and pinch steps match baseline', () {
    final rng = math.Random(2026);
    const e = ((0.0, 0.0), (800.0, 600.0));
    const se = (0.5, 16.0);
    const te = ((-100.0, -100.0), (900.0, 700.0));

    final z = zoom()
      ..extent = e
      ..scaleExtent = se
      ..translateExtent = te
      ..wheelDelay = 0;

    var base = const BaselineZoomTransform(1, 0, 0);
    for (var i = 0; i < 40; i++) {
      final dy = (rng.nextDouble() - 0.5) * 400;
      final px = rng.nextDouble() * 800;
      final py = rng.nextDouble() * 600;
      final event = ZoomWheelEvent(dy);
      z.handleWheel(event, (px, py));
      base = baselineWheelStep(base, event, (px, py), e, se, te);
      expect(z.currentTransform.k, closeTo(base.k, 1e-10));
      expect(z.currentTransform.x, closeTo(base.x, 1e-9));
      expect(z.currentTransform.y, closeTo(base.y, 1e-9));
    }

    // Two-finger pinch twin
    z.transform(zoomIdentity);
    base = const BaselineZoomTransform(1, 0, 0);
    z
      ..handlePointerStart(1, 200, 300)
      ..handlePointerStart(2, 600, 300);
    final l0 = base.invert((200, 300));
    final l1 = base.invert((600, 300));

    for (var i = 0; i < 20; i++) {
      final p0x = 180.0 - i * 4;
      final p0y = 300.0 + i * 2;
      final p1x = 620.0 + i * 5;
      final p1y = 300.0 - i * 1.5;
      z
        ..handlePointerMove(1, p0x, p0y)
        ..handlePointerMove(2, p1x, p1y);
      base = baselinePinchStep(base, (p0x, p0y), l0, (p1x, p1y), l1, e, se, te);
      expect(z.currentTransform.k, closeTo(base.k, 1e-10));
      expect(z.currentTransform.x, closeTo(base.x, 1e-9));
      expect(z.currentTransform.y, closeTo(base.y, 1e-9));
    }
    z
      ..handlePointerEnd(1)
      ..handlePointerEnd(2);
  });
}
