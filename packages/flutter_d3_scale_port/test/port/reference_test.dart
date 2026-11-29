// Original code, not ported from d3-scale: Node.js reference parity tests.

import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:test/test.dart';

import 'd3_scale_reference.dart';

void _expectNumList(
  List<double> actual,
  List<double> expected, {
  double tol = 1e-11,
  String? reason,
}) {
  expect(actual.length, expected.length, reason: reason);
  for (var i = 0; i < expected.length; ++i) {
    final a = actual[i];
    final e = expected[i];
    if (e.isNaN) {
      expect(a.isNaN, isTrue, reason: '$reason[$i]: expected NaN, got $a');
    } else if (e.isInfinite) {
      expect(a, e, reason: '$reason[$i]');
    } else if (tol == 0) {
      expect(a, e, reason: '$reason[$i]');
    } else {
      final scale = e.abs() > 1 ? e.abs() * tol : tol;
      expect(a, closeTo(e, scale), reason: '$reason[$i]');
    }
  }
}

void main() {
  test('continuous scales match Node.js upstream d3-scale v4.0.2', () {
    for (var idx = 0; idx < refContinuous.length; ++idx) {
      final c = refContinuous[idx];
      final label = '${c.kind}(${c.param})#$idx';
      if (c.kind == 'identity') {
        final s = scaleIdentity(c.domain);
        _expectNumList(
          [for (final x in refInputs) s(x)],
          c.outputs,
          tol: 0,
          reason: '$label outputs',
        );
        _expectNumList(
          [for (final y in refInvertInputs) s.invert(y)],
          c.inverts,
          tol: 0,
          reason: '$label inverts',
        );
        for (var j = 0; j < refTickCounts.length; ++j) {
          _expectNumList(
            s.ticks(refTickCounts[j]),
            c.ticks[j],
            reason: '$label ticks(${refTickCounts[j]})',
          );
        }
        final fmt = s.tickFormat();
        expect(
          [for (final t in s.ticks()) fmt(t)],
          c.formats,
          reason: '$label formats',
        );
        _expectNumList(s.copy().nice().domain, c.nice, reason: '$label nice');
        continue;
      }
      if (c.kind == 'radial') {
        final s = scaleRadial(domain: c.domain)..clamp = c.clamp;
        if (c.round) {
          s.rangeRound(c.range);
        } else {
          s.range = c.range;
        }
        _expectNumList(
          [for (final x in refInputs) s(x)],
          c.outputs,
          reason: '$label outputs',
        );
        _expectNumList(
          [for (final y in refInvertInputs) s.invert(y)],
          c.inverts,
          reason: '$label inverts',
        );
        for (var j = 0; j < refTickCounts.length; ++j) {
          _expectNumList(
            s.ticks(refTickCounts[j]),
            c.ticks[j],
            reason: '$label ticks(${refTickCounts[j]})',
          );
        }
        final fmt = s.tickFormat();
        expect(
          [for (final t in s.ticks()) fmt(t)],
          c.formats,
          reason: '$label formats',
        );
        _expectNumList(s.copy().nice().domain, c.nice, reason: '$label nice');
        continue;
      }

      late final ContinuousScale<num, double> s;
      switch (c.kind) {
        case 'linear':
          s = scaleLinear();
        case 'pow':
          s = scalePow()..exponent = c.param;
        case 'log':
          s = scaleLog()..base = c.param;
        case 'symlog':
          s = scaleSymlog()..constant = c.param;
        default:
          fail('unknown kind ${c.kind}');
      }
      s.domain = c.domain;
      if (c.round) {
        s.rangeRound(c.range);
      } else {
        s.range = c.range;
      }
      s.clamp = c.clamp;

      _expectNumList(
        [for (final x in refInputs) s(x)],
        c.outputs,
        reason: '$label outputs',
      );
      _expectNumList(
        [for (final y in refInvertInputs) s.invert(y).toDouble()],
        c.inverts,
        reason: '$label inverts',
      );
      switch (s) {
        case final ScaleLinear<double> sc:
          for (var j = 0; j < refTickCounts.length; ++j) {
            _expectNumList(sc.ticks(refTickCounts[j]), c.ticks[j]);
          }
          expect([for (final t in sc.ticks()) sc.tickFormat()(t)], c.formats);
          _expectNumList(sc.copy().nice().domain, c.nice);
        case final ScalePow<double> sc:
          for (var j = 0; j < refTickCounts.length; ++j) {
            _expectNumList(sc.ticks(refTickCounts[j]), c.ticks[j]);
          }
          expect([for (final t in sc.ticks()) sc.tickFormat()(t)], c.formats);
          _expectNumList(sc.copy().nice().domain, c.nice);
        case final ScaleLog<double> sc:
          for (var j = 0; j < refTickCounts.length; ++j) {
            _expectNumList(sc.ticks(refTickCounts[j]), c.ticks[j]);
          }
          expect([for (final t in sc.ticks()) sc.tickFormat()(t)], c.formats);
          _expectNumList(sc.copy().nice().domain, c.nice);
        case final ScaleSymlog<double> sc:
          for (var j = 0; j < refTickCounts.length; ++j) {
            _expectNumList(sc.ticks(refTickCounts[j]), c.ticks[j]);
          }
          expect([for (final t in sc.ticks()) sc.tickFormat()(t)], c.formats);
          _expectNumList(sc.copy().nice().domain, c.nice);
      }
    }
  });

  test('scaleUtc matches Node.js upstream d3-scale v4.0.2', () {
    final t0 = DateTime.utc(2011, 1, 1, 12, 34, 56, 789).millisecondsSinceEpoch;
    for (final c in refUtc) {
      final s = scaleUtc(
        domain: [
          DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true),
          DateTime.fromMillisecondsSinceEpoch(t0 + c.span, isUtc: true),
        ],
        range: [0, 960],
      );
      _expectNumList(
        [
          for (final ms in c.inputs)
            s(DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true)),
        ],
        c.outputs,
        reason: 'utc(${c.span}) outputs',
      );
      final actualInverts = [
        for (final y in refInvertInputs) s.invert(y).millisecondsSinceEpoch,
      ];
      expect(actualInverts.length, c.inverts.length);
      for (var i = 0; i < c.inverts.length; ++i) {
        // Shifted-affine invert avoids 1-ULP cancellation at 1.29e12 ms before
        // millisecond truncation, so an exact integer boundary may differ by at
        // most 1 ms from upstream a * (1 - t) + b * t.
        expect(
          (actualInverts[i] - c.inverts[i]).abs(),
          lessThanOrEqualTo(1),
          reason: 'utc(${c.span}) inverts[$i]',
        );
      }
      for (var j = 0; j < refTickCounts.length; ++j) {
        expect(
          [for (final d in s.ticks(refTickCounts[j])) d.millisecondsSinceEpoch],
          c.ticks[j],
          reason: 'utc(${c.span}) ticks(${refTickCounts[j]})',
        );
      }
      final fmt = s.tickFormat();
      expect([for (final d in s.ticks()) fmt(d)], c.formats);
      expect([
        for (final d in s.copy().nice().domain) d.millisecondsSinceEpoch,
      ], c.nice);
    }
  });

  test('sequential & diverging scales match Node.js upstream v4.0.2', () {
    double id(double t) => t;
    for (final c in refSequential) {
      if (c.kind.startsWith('sequential')) {
        final s =
            (switch (c.kind) {
                'sequential' => scaleSequential<double>(id),
                'sequentialLog' => scaleSequentialLog<double>(
                  id,
                )..base = c.param,
                'sequentialPow' => scaleSequentialPow<double>(
                  id,
                )..exponent = c.param,
                'sequentialSqrt' => scaleSequentialSqrt<double>(id),
                'sequentialSymlog' => scaleSequentialSymlog<double>(
                  id,
                )..constant = c.param,
                _ => throw StateError(c.kind),
              })
              ..domain = c.domain
              ..clamp = c.clamp;
        _expectNumList(
          [for (final x in refInputs) s(x)],
          c.outputs,
          reason: '${c.kind} outputs',
        );
        _expectNumList(s.ticks(), c.ticks, reason: '${c.kind} ticks');
      } else {
        final s =
            (switch (c.kind) {
                'diverging' => scaleDiverging<double>(id),
                'divergingLog' => scaleDivergingLog<double>(id)..base = c.param,
                'divergingPow' => scaleDivergingPow<double>(
                  id,
                )..exponent = c.param,
                'divergingSqrt' => scaleDivergingSqrt<double>(id),
                'divergingSymlog' => scaleDivergingSymlog<double>(
                  id,
                )..constant = c.param,
                _ => throw StateError(c.kind),
              })
              ..domain = c.domain
              ..clamp = c.clamp;
        _expectNumList(
          [for (final x in refInputs) s(x)],
          c.outputs,
          reason: '${c.kind} outputs',
        );
        _expectNumList(s.ticks(), c.ticks, reason: '${c.kind} ticks');
      }
    }
  });

  test('quantize, quantile & threshold match Node.js upstream v4.0.2', () {
    for (final c in refQuantize) {
      final range = List<double>.generate(c.k, (i) => i.toDouble());
      final s = scaleQuantize(domain: c.domain, range: range);
      _expectNumList([for (final x in refInputs) s(x)], c.outputs, tol: 0);
      _expectNumList(s.thresholds(), c.thresholds);
      for (var i = 0; i < c.k; ++i) {
        final (a, b) = s.invertExtent(i.toDouble());
        _expectNumList([a, b], c.extents[i]);
      }
    }
    for (final c in refQuantile) {
      final range = List<double>.generate(c.k, (i) => i.toDouble());
      final s = scaleQuantile<double>(domain: c.domain, range: range);
      _expectNumList([for (final x in refInputs) s(x)], c.outputs, tol: 0);
      _expectNumList(s.quantiles(), c.quantiles);
      for (var i = 0; i < c.k; ++i) {
        final (a, b) = s.invertExtent(i.toDouble());
        _expectNumList([a, b], c.extents[i]);
      }
    }
    for (final c in refThreshold) {
      final range = List<double>.generate(
        c.domain.length + 1,
        (i) => i.toDouble(),
      );
      final s = scaleThreshold(domain: c.domain, range: range);
      _expectNumList([for (final x in refInputs) s(x)], c.outputs, tol: 0);
    }
  });

  test('band, point & tickFormat match Node.js upstream v4.0.2', () {
    for (final c in refBand) {
      final domain = List<String>.generate(c.n, (i) => 'k$i');
      final b = scaleBand<String>(domain: domain, range: c.range)
        ..paddingInner = c.inner
        ..paddingOuter = c.outer
        ..align = c.align
        ..round = c.round;
      expect(b.bandwidth, closeTo(c.bandwidth, 1e-12));
      expect(b.step, closeTo(c.step, 1e-12));
      _expectNumList([for (final d in domain) b(d)!], c.outputs);

      final p = scalePoint<String>(domain: domain, range: c.range)
        ..padding = c.outer
        ..align = c.align
        ..round = c.round;
      expect(p.step, closeTo(c.pointStep, 1e-12));
      _expectNumList([for (final d in domain) p(d)!], c.pointOutputs);
    }
    for (final c in refTickFormat) {
      final f = tickFormat(c.start, c.stop, c.count, c.specifier);
      expect([for (final v in c.values) f(v)], c.formats);
    }
  });
}
