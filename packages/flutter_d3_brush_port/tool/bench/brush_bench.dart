// Original code, not ported from d3-brush: benchmark entry point.
// ignore_for_file: avoid_print
import 'suite.dart';

/// Runs reproducible brush workloads.
List<String> runBenchmarks() => runBrushBenchmarks(baseline: false);
void main() => runBenchmarks().forEach(print);
