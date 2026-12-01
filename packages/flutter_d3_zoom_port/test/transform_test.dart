// Ported from d3-zoom v3.0.0 test/transform-test.js (ISC, Mike Bostock).

import 'dart:typed_data';

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

void main() {
  test('zoomIdentity transform contains k = 1, x = y = 0', () {
    expect(zoomIdentity, const ZoomTransform(1, 0, 0));
  });

  test('transform.scale(k) returns a new transform scaled with k', () {
    final transform = zoomIdentity.scale(2.5);
    expect(transform.scale(2), const ZoomTransform(5, 0, 0));
    expect(identical(transform.scale(1), transform), isTrue);
  });

  test(
    'transform.translate(x, y) returns a new transform translated with x and y',
    () {
      final transform = zoomIdentity.translate(2, 3);
      expect(transform.translate(-4, 4), const ZoomTransform(1, -2, 7));
      expect(
        transform.scale(2).translate(-4, 4),
        const ZoomTransform(2, -6, 11),
      );
      expect(identical(transform.translate(0, 0), transform), isTrue);
    },
  );

  test(
    'transform.apply([x, y]) returns the transformation of the specified point',
    () {
      expect(zoomIdentity.translate(2, 3).scale(2).apply((4, 5)), (10.0, 13.0));
    },
  );

  test('transform.applyX(x) returns the transformation of the specified '
      'x-coordinate', () {
    expect(zoomIdentity.translate(2, 0).scale(2).applyX(4), 10.0);
  });

  test('transform.applyY(y) returns the transformation of the specified '
      'y-coordinate', () {
    expect(zoomIdentity.translate(0, 3).scale(2).applyY(5), 13.0);
  });

  test('transform.invert([x, y]) returns the inverse transformation of the '
      'specified point', () {
    expect(zoomIdentity.translate(2, 3).scale(2).invert((4, 5)), (1.0, 1.0));
  });

  test(
    'transform.invertX(x) returns the inverse transformation of the specified '
    'x-coordinate',
    () {
      expect(zoomIdentity.translate(2, 0).scale(2).invertX(4), 1.0);
    },
  );

  test(
    'transform.invertY(y) returns the inverse transformation of the specified '
    'y-coordinate',
    () {
      expect(zoomIdentity.translate(0, 3).scale(2).invertY(5), 1.0);
    },
  );

  test('transform.rescaleX(x) rescales linear, log, pow, and time scales', () {
    final t = zoomIdentity.translate(100, -50).scale(2);
    final linear = scaleLinear(domain: const [0, 100], range: const [0, 400]);
    final rxLinear = t.rescaleX(linear);
    expect(rxLinear, isA<ScaleLinear<double>>());
    expect(rxLinear.domain, [-12.5, 37.5]);
    expect(linear.domain, [0.0, 100.0]);
    expect(rxLinear(0), closeTo(t.applyX(linear(0)), 1e-12));
    expect(rxLinear(25), closeTo(t.applyX(linear(25)), 1e-12));

    final logScale = scaleLog(domain: const [1, 100], range: const [0, 400]);
    final rxLog = t.rescaleX(logScale);
    expect(rxLog, isA<ScaleLog<double>>());
    expect(rxLog(10), closeTo(t.applyX(logScale(10)), 1e-12));

    final start = DateTime.utc(2025);
    final end = DateTime.utc(2025, 1, 11);
    final timeScale = scaleUtc(domain: [start, end], range: const [0, 400]);
    final rxTime = t.rescaleX(timeScale);
    expect(rxTime, isA<ScaleTime<double>>());
    final mid = DateTime.utc(2025, 1, 3);
    expect(rxTime(mid), closeTo(t.applyX(timeScale(mid)), 1e-6));

    // In-place rescaleXInto matches rescaleX.
    final targetLinear = linear.copy();
    t.rescaleXInto(linear, targetLinear);
    expect(targetLinear.domain, rxLinear.domain);
  });

  test('transform.rescaleY(y) rescales linear and time scales', () {
    final t = zoomIdentity.translate(100, -50).scale(4);
    final linear = scaleLinear(domain: const [0, 100], range: const [400, 0]);
    final ry = t.rescaleY(linear);
    expect(ry, isA<ScaleLinear<double>>());
    expect(ry(40), closeTo(t.applyY(linear(40)), 1e-12));
    expect(linear.domain, [0.0, 100.0]);

    final targetLinear = linear.copy();
    t.rescaleYInto(linear, targetLinear);
    expect(targetLinear.domain, ry.domain);
  });

  test('transform.applyInto and invertInto match point operations', () {
    const t = ZoomTransform(2.5, -12.5, 44.25);
    final src = Float64List.fromList([0, 0, 4, 5, -3.5, 12.25]);
    final out = Float64List(src.length);
    final inv = Float64List(src.length);

    t.applyInto(src, out);
    for (var i = 0; i < src.length; i += 2) {
      expect(out[i], closeTo(t.applyX(src[i]), 1e-12));
      expect(out[i + 1], closeTo(t.applyY(src[i + 1]), 1e-12));
    }

    t.invertInto(out, inv);
    for (var i = 0; i < src.length; i++) {
      expect(inv[i], closeTo(src[i], 1e-12));
    }

    // In-place aliasing works cleanly.
    final inplace = Float64List.fromList(src);
    t
      ..applyInto(inplace, inplace)
      ..invertInto(inplace, inplace);
    for (var i = 0; i < src.length; i++) {
      expect(inplace[i], closeTo(src[i], 1e-12));
    }
  });

  test(
    'transform.toString() returns a string representing the SVG transform',
    () {
      expect(zoomIdentity.toString(), 'translate(0,0) scale(1)');
      expect(
        const ZoomTransform(2.5, -10, 4.25).toString(),
        'translate(-10,4.25) scale(2.5)',
      );
      expect(
        const ZoomTransform(1, -0, 0).toString(),
        'translate(0,0) scale(1)',
      );
    },
  );
}
