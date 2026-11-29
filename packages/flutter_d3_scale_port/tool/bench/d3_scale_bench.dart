// Original code, not ported from d3-scale: the benchmark of the port.

/// The d3-scale benchmark of the Dart port: 25 workloads matching
/// `d3_scale_bench.mjs` (upstream d3-scale v4.0.2 in Node.js and browsers).
///
/// Run as AOT (`dart compile exe`), JS (`dart compile js -O4`), Wasm
/// (`dart compile wasm -O2`), or inside a Flutter release app on macOS,
/// Android, and iOS. Each case prints `BENCH {json}` with the median ns/op.
/// `--define=d3_scale.baseline=true` turns off the fast forms of the port
/// (the baseline columns of `doc/performance.md`).
library;

// The benchmark prints its results.
// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter_d3_scale_port/d3_scale.dart';

double _sink = 0;

const int _n = 10000;
const List<String> _letters = [
  'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', //
  'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
];

/// Whether the build turns off the fast forms of the port.
const bool baselineBuild = bool.fromEnvironment('d3_scale.baseline');

/// Runs the benchmark cases whose name contains [filter] and returns their
/// `BENCH {json}` lines (each also goes to [onLine]).
List<String> runBenchmarks({
  String target = 'dart',
  String filter = '',
  int batches = 9,
  int batchMs = 60,
  int warmMs = 300,
  void Function(String line)? onLine,
}) {
  final xs = List<double>.generate(_n, (i) => (i * 7919 % _n) / 100);
  final ys = List<double>.generate(_n, (i) => xs[i] * 9.6);
  final logXs = List<double>.generate(_n, (i) => 1 + (i * 7919 % _n) * 99.99);
  final signedXs = List<double>.generate(
    _n,
    (i) => ((i * 7919 % _n) - 5000) / 5,
  );
  final t0 = DateTime.utc(2000).millisecondsSinceEpoch;
  final dates = List<DateTime>.generate(
    _n,
    (i) => DateTime.fromMillisecondsSinceEpoch(
      t0 + (i * 7919 % _n) * 3153600,
      isUtc: true,
    ),
  );
  final keys = List<String>.generate(_n, (i) => _letters[i * 7919 % 26]);
  final samples = List<double>.generate(1000, (j) => (j * 7919 % 1000) / 10);

  final linear = scaleLinear(domain: [0, 100], range: [0, 960]);
  final clamped = scaleLinear(domain: [10, 90], range: [0, 960])..clamp = true;
  final rounded = scaleLinear(domain: [0, 100])..rangeRound([0, 960]);
  final poly = scaleLinear(domain: [0, 50, 100], range: [0, 600, 960]);
  final pow2 = scalePow(domain: [0, 100], range: [0, 960])..exponent = 2;
  final sqrt = scaleSqrt(domain: [0, 100], range: [0, 960]);
  final log = scaleLog(domain: [1, 1e6], range: [0, 960]);
  final symlog = scaleSymlog(domain: [-1000, 1000], range: [0, 960]);
  final radial = scaleRadial(domain: [0, 100], range: [0, 480]);
  final utc = scaleUtc(
    domain: [DateTime.utc(2000), DateTime.utc(2001)],
    range: [0, 960],
  );
  final sequential = scaleSequential<double>(
    (t) => t * 2 + 1,
    domain: [0, 100],
  );
  final diverging = scaleDiverging<double>(
    (t) => t * 2 + 1,
    domain: [0, 30, 100],
  );
  final quantize = scaleQuantize(
    domain: [0, 100],
    range: [0, 1, 2, 3, 4, 5, 6, 7, 8],
  );
  final quantile = scaleQuantile<double>(domain: samples, range: [0, 1, 2, 3]);
  final threshold = scaleThreshold(
    domain: [20, 40, 60, 80],
    range: [0, 1, 2, 3, 4],
  );
  final ordinal = scaleOrdinal<String, double>(
    domain: _letters,
    range: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  );
  final band = scaleBand<String>(domain: _letters, range: [0, 960])
    ..padding = 0.1;
  final point = scalePoint<String>(domain: _letters, range: [0, 960]);
  final tickScales = List.generate(
    16,
    (k) => scaleLinear(domain: [k * 0.37, 1 + k * 13.1]),
  );
  final logTickScales = List.generate(
    16,
    (k) => scaleLog(domain: [1 + k, 1000 * (k + 1)]),
  );
  final utcTickScales = List.generate(
    16,
    (k) => scaleUtc(
      domain: [
        DateTime.utc(2000),
        DateTime.fromMillisecondsSinceEpoch(
          t0 + 3600000 * (1 + k * k * 97),
          isUtc: true,
        ),
      ],
    ),
  );

  final cases = <String, void Function(int)>{
    'linear.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += linear(xs[j]);
        }
      }
      _sink += s;
    },
    'linear.invert_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += linear.invert(ys[j]);
        }
      }
      _sink += s;
    },
    'linear.clamp_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += clamped(xs[j]);
        }
      }
      _sink += s;
    },
    'linear.round_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += rounded(xs[j]);
        }
      }
      _sink += s;
    },
    'linear.poly_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += poly(xs[j]);
        }
      }
      _sink += s;
    },
    'pow.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += pow2(xs[j]);
        }
      }
      _sink += s;
    },
    'sqrt.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += sqrt(xs[j]);
        }
      }
      _sink += s;
    },
    'log.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += log(logXs[j]);
        }
      }
      _sink += s;
    },
    'symlog.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += symlog(signedXs[j]);
        }
      }
      _sink += s;
    },
    'radial.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += radial(xs[j]);
        }
      }
      _sink += s;
    },
    'utc.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += utc(dates[j]);
        }
      }
      _sink += s;
    },
    'utc.invert_10000': (n) {
      var s = 0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += utc.invert(ys[j]).millisecondsSinceEpoch;
        }
      }
      _sink += s;
    },
    'sequential.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += sequential(xs[j]);
        }
      }
      _sink += s;
    },
    'diverging.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += diverging(xs[j]);
        }
      }
      _sink += s;
    },
    'quantize.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += quantize(xs[j]);
        }
      }
      _sink += s;
    },
    'quantile.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += quantile(xs[j]);
        }
      }
      _sink += s;
    },
    'threshold.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += threshold(xs[j]);
        }
      }
      _sink += s;
    },
    'ordinal.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += ordinal(keys[j])!;
        }
      }
      _sink += s;
    },
    'band.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += band(keys[j])!;
        }
      }
      _sink += s;
    },
    'point.call_10000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var j = 0; j < _n; ++j) {
          s += point(keys[j])!;
        }
      }
      _sink += s;
    },
    'linear.ticks_1000': (n) {
      var s = 0;
      for (var i = 0; i < n; ++i) {
        for (var k = 0; k < 1000; ++k) {
          s += tickScales[k & 15].ticks().length;
        }
      }
      _sink += s;
    },
    'linear.tickFormat_1000': (n) {
      var s = 0;
      for (var i = 0; i < n; ++i) {
        for (var k = 0; k < 1000; ++k) {
          s += tickScales[k & 15].tickFormat()(k).length;
        }
      }
      _sink += s;
    },
    'linear.nice_1000': (n) {
      var s = 0.0;
      for (var i = 0; i < n; ++i) {
        for (var k = 0; k < 1000; ++k) {
          s += scaleLinear(domain: [k * 0.37, 100 + k * 1.3]).nice().domain[1];
        }
      }
      _sink += s;
    },
    'log.ticks_1000': (n) {
      var s = 0;
      for (var i = 0; i < n; ++i) {
        for (var k = 0; k < 1000; ++k) {
          s += logTickScales[k & 15].ticks().length;
        }
      }
      _sink += s;
    },
    'utc.ticks_1000': (n) {
      var s = 0;
      for (var i = 0; i < n; ++i) {
        for (var k = 0; k < 1000; ++k) {
          s += utcTickScales[k & 15].ticks().length;
        }
      }
      _sink += s;
    },
  };

  final lines = <String>[];
  final sw = Stopwatch()..start();
  for (final entry in cases.entries) {
    if (filter.isNotEmpty && !entry.key.contains(filter)) continue;
    final run = entry.value;
    // Warm up, then size a batch to about batchMs.
    var iterations = 1;
    final warmStart = sw.elapsedMicroseconds;
    while (sw.elapsedMicroseconds - warmStart < warmMs * 1000) {
      final t = sw.elapsedMicroseconds;
      run(iterations);
      final dt = sw.elapsedMicroseconds - t;
      if (dt < batchMs * 1000 ~/ 4) iterations *= 2;
    }
    final samplesNs = <double>[];
    for (var b = 0; b < batches; ++b) {
      final t = sw.elapsedMicroseconds;
      run(iterations);
      final dt = sw.elapsedMicroseconds - t;
      samplesNs.add(dt * 1000 / iterations);
    }
    samplesNs.sort();
    final result = jsonEncode({
      'target': target,
      'baseline': baselineBuild,
      'case': entry.key,
      'ns_per_op': samplesNs[samplesNs.length ~/ 2].round(),
      'iterations': iterations,
      'batches': batches,
    });
    final line = 'BENCH $result';
    lines.add(line);
    if (onLine != null) onLine(line);
  }
  if (_sink == 0.5) print('');
  return lines;
}

void main(List<String> args) {
  var target = 'dart';
  var filter = '';
  var batches = 9;
  var batchMs = 60;
  var warmMs = 300;
  for (final a in args) {
    if (a.startsWith('--target=')) target = a.substring(9);
    if (a.startsWith('--filter=')) filter = a.substring(9);
    if (a.startsWith('--batches=')) batches = int.parse(a.substring(10));
    if (a.startsWith('--batch-ms=')) batchMs = int.parse(a.substring(11));
    if (a.startsWith('--warm-ms=')) warmMs = int.parse(a.substring(10));
  }
  runBenchmarks(
    target: target,
    filter: filter,
    batches: batches,
    batchMs: batchMs,
    warmMs: warmMs,
    onLine: print,
  );
}
