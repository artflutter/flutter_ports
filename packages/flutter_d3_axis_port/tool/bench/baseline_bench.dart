// Original code, not ported from d3-axis: baseline benchmark cases.
// ignore_for_file: avoid_print

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/d3_path.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

import '../../test/port/baseline_axis.dart';
import 'bench_runner.dart';

/// A zero-allocation sink implementing [CanvasPath] to measure pure path
/// emission throughput without string building overhead.
final class _CountingPath() implements CanvasPath {
  double checksum = 0;

  void reset() => checksum = 0;

  @override
  void moveTo(double x, double y) => checksum += x + y;

  @override
  void lineTo(double x, double y) => checksum += x + y;

  @override
  void closePath() {}

  @override
  void quadraticCurveTo(double x1, double y1, double x, double y) {}

  @override
  void bezierCurveTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x,
    double y,
  ) {}

  @override
  void arcTo(double x1, double y1, double x2, double y2, double r) {}

  @override
  void arc(
    double x,
    double y,
    double r,
    double a0,
    double a1, [
    bool ccw = false,
  ]) {}

  @override
  void rect(double x, double y, double w, double h) {}
}

/// Runs all benchmark cases against the frozen baseline implementation.
List<String> runBenchmarks() {
  final linScale = scaleLinear(domain: [0, 1000], range: [0, 800]);
  final linAxis = axisBottom(linScale.toAxisScale()).ticksCount(10);

  final logScale = scaleLog(domain: [1, 10000], range: [400, 0]);
  final logAxis = axisLeft(logScale.toAxisScale());

  final bandScale = scaleBand<String>(
    domain: [for (var i = 0; i < 20; i++) 'Cat$i'],
    range: [0, 800],
  )..padding = 0.1;
  final bandAxis = axisBottom(bandScale.toAxisScale());

  final timeScale = scaleUtc(
    domain: [DateTime.utc(2024), DateTime.utc(2025)],
    range: [0, 800],
  );
  final timeAxis = axisBottom(timeScale.toAxisScale()).ticksCount(8);

  final explicitValues = <num>[for (var i = 0; i < 50; i++) i * 20];
  final explicitAxis = axisBottom(linScale.toAxisScale())
    ..tickValues = explicitValues
    ..tickFormat = (v) => '${v.toInt()}';

  final topAxis = axisTop(linScale.toAxisScale()).ticksCount(8);
  final rightAxis = axisRight(
    scaleLinear(domain: [0, 500], range: [400, 0]).toAxisScale(),
  ).ticksCount(8);
  final bottomAxis = axisBottom(linScale.toAxisScale()).ticksCount(8);
  final leftAxis = axisLeft(
    scaleLinear(domain: [0, 500], range: [400, 0]).toAxisScale(),
  ).ticksCount(8);

  final sink = _CountingPath();

  return runAxisCases({
    'linear.layout': (
      12000,
      () {
        final l = baselineAxisLayout(linAxis);
        return l.range1 + l.ticks.last.position + l.ticks.last.label.length;
      },
    ),
    'log.layout': (
      4000,
      () {
        final l = baselineAxisLayout(logAxis);
        return l.range1 + l.ticks.last.position + l.ticks.length;
      },
    ),
    'band.layout': (
      20000,
      () {
        final l = baselineAxisLayout(bandAxis);
        return l.range1 + l.ticks.last.position + l.ticks.last.label.length;
      },
    ),
    'time.layout': (
      3000,
      () {
        final l = baselineAxisLayout(timeAxis);
        return l.range1 + l.ticks.last.position + l.ticks.last.label.length;
      },
    ),
    'explicit50.layout': (
      15000,
      () {
        final l = baselineAxisLayout(explicitAxis);
        return l.range1 + l.ticks.last.position + l.ticks.last.label.length;
      },
    ),
    'linear.positions': (
      15000,
      () {
        final pos = baselineTickPositions(linAxis);
        return pos.first + pos.last;
      },
    ),
    'band.positions': (
      20000,
      () {
        final pos = baselineTickPositions(bandAxis);
        return pos.first + pos.last;
      },
    ),
    'linear.drawPath': (
      15000,
      () {
        sink.reset();
        final d = baselineRenderPath(linAxis, sink);
        return sink.checksum + d.length;
      },
    ),
    'band.drawPath': (
      20000,
      () {
        sink.reset();
        final d = baselineRenderPath(bandAxis, sink);
        return sink.checksum + d.length;
      },
    ),
    'four.axes.frame': (
      4000,
      () {
        sink.reset();
        final l1 = baselineAxisLayout(topAxis)..draw(sink);
        final l2 = baselineAxisLayout(rightAxis)..draw(sink);
        final l3 = baselineAxisLayout(bottomAxis)..draw(sink);
        final l4 = baselineAxisLayout(leftAxis)..draw(sink);
        return sink.checksum +
            l1.ticks.length +
            l2.ticks.length +
            l3.ticks.length +
            l4.ticks.length;
      },
    ),
  });
}

void main() => runBenchmarks().forEach(print);
