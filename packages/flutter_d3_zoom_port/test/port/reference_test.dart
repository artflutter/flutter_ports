// Original code, not ported from d3-zoom: Node.js reference parity tests.

import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

import 'reference_data.dart';

void main() {
  test('ZoomTransform operations match pinned Node.js d3-zoom v3.0.0', () {
    for (final c in transformReferenceCases) {
      final t = ZoomTransform(c.k, c.x, c.y);
      final ts = t.scale(c.sk);
      final tt = t.translate(c.tx, c.ty);
      final (apX, apY) = t.apply((c.px, c.py));
      final (ivX, ivY) = t.invert((c.px, c.py));

      expect(ts.k, closeTo(c.skK, 1e-12));
      expect(ts.x, closeTo(c.skX, 1e-12));
      expect(ts.y, closeTo(c.skY, 1e-12));
      expect(tt.k, closeTo(c.ttK, 1e-12));
      expect(tt.x, closeTo(c.ttX, 1e-12));
      expect(tt.y, closeTo(c.ttY, 1e-12));
      expect(apX, closeTo(c.apX, 1e-12));
      expect(apY, closeTo(c.apY, 1e-12));
      expect(ivX, closeTo(c.ivX, 1e-12));
      expect(ivY, closeTo(c.ivY, 1e-12));
      expect(t.toString(), c.str);
    }
  });

  test('defaultZoomConstrain matches pinned Node.js d3-zoom v3.0.0', () {
    for (final c in constrainReferenceCases) {
      final result = defaultZoomConstrain(
        ZoomTransform(c.k, c.x, c.y),
        ((c.ex0, c.ey0), (c.ex1, c.ey1)),
        ((c.tx0, c.ty0), (c.tx1, c.ty1)),
      );
      expect(result.k, closeTo(c.rk, 1e-12));
      expect(result.x, closeTo(c.rx, 1e-12));
      expect(result.y, closeTo(c.ry, 1e-12));
    }
  });

  test('defaultWheelDelta matches pinned Node.js d3-zoom v3.0.0', () {
    for (final w in wheelDeltaReferenceCases) {
      final mode = switch (w.mode) {
        1 => ZoomWheelDeltaMode.line,
        2 => ZoomWheelDeltaMode.page,
        _ => ZoomWheelDeltaMode.pixel,
      };
      final delta = defaultWheelDelta(
        ZoomWheelEvent(w.dy, deltaMode: mode, ctrlKey: w.ctrl),
      );
      expect(delta, closeTo(w.delta, 1e-15));
    }
  });

  test('programmatic sequence matches pinned Node.js d3-zoom v3.0.0', () {
    final z = zoom()
      ..extent = const ((0, 0), (800, 600))
      ..scaleExtent = const (0.5, 8)
      ..translateExtent = const ((-200, -100), (1000, 700));

    final ops = <void Function()>[
      () => z.scaleBy(2, point: const (300, 200)),
      () => z.translateBy(50, -40),
      () => z.translateTo(400, 300, point: const (400, 300)),
      () => z.scaleTo(12, point: const (100, 100)),
      () => z.scaleTo(0.2, point: const (400, 300)),
    ];

    for (var i = 0; i < ops.length; i++) {
      ops[i]();
      final ref = sequenceReferenceCases[i];
      expect(z.currentTransform.k, closeTo(ref.k, 1e-11), reason: ref.op);
      expect(z.currentTransform.x, closeTo(ref.x, 1e-11), reason: ref.op);
      expect(z.currentTransform.y, closeTo(ref.y, 1e-11), reason: ref.op);
    }
  });

  test('interpolateZoom trajectory matches pinned Node.js d3-zoom v3.0.0', () {
    const a = zoomIdentity;
    const b = ZoomTransform(4, -900, -600);
    const p = (400.0, 300.0);
    const w = 800.0;
    final aInv = a.invert(p);
    final bInv = b.invert(p);
    final interp = defaultZoomInterpolate(
      (aInv.$1, aInv.$2, w / a.k),
      (bInv.$1, bInv.$2, w / b.k),
    );

    for (final s in flightReferenceCases) {
      final ZoomTransform t;
      if (s.u == 1.0) {
        t = b;
      } else {
        final (ux, uy, wi) = interp(s.u);
        final k = w / wi;
        t = ZoomTransform(k, p.$1 - ux * k, p.$2 - uy * k);
      }
      expect(t.k, closeTo(s.k, 1e-10), reason: 'u=${s.u}');
      expect(t.x, closeTo(s.x, 1e-9), reason: 'u=${s.u}');
      expect(t.y, closeTo(s.y, 1e-9), reason: 'u=${s.u}');
    }
  });
}
