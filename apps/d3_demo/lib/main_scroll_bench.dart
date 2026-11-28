// Original code, not ported from D3: the web scroll benchmark of the demo.

// The benchmark opens each tab of the demo, scrolls its page down and up at a
// fixed speed with one jump for each frame, and posts the frame figures of each
// pass as one JSON line to `POST /line` of the page origin.
//
// Query parameters: `tabs` (comma list of tab indexes, default all), `speed`
// (px/s, default 1500), `passes` (default 2), `run` (a label), `settle` (ms
// before the first pass of a tab, default 2000).

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui';

import 'package:d3_demo/main.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

@JS('fetch')
external JSPromise<JSAny?> _fetch(JSString url, JSAny init);

@JS('navigator.userAgent')
external JSString get _userAgent;

const _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');

Future<void> _post(Map<String, Object?> line) async {
  final init = <String, Object?>{
    'method': 'POST',
    'body': jsonEncode(line),
  }.jsify()!;
  try {
    await _fetch('/line'.toJS, init).toDart;
  } on Object {
    // The report is best effort.
  }
}

Future<void> _delay(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

ScrollableState? _pageScrollable() {
  ScrollableState? best;
  void visit(Element e) {
    if (e is StatefulElement && e.state is ScrollableState) {
      final s = e.state as ScrollableState;
      final p = s.position;
      if (s.axisDirection == AxisDirection.down &&
          p.hasContentDimensions &&
          Visibility.of(e) &&
          e.findAncestorWidgetOfExactType<IndexedStack>() != null &&
          p.maxScrollExtent > (best?.position.maxScrollExtent ?? 0)) {
        best = s;
      }
    }
    e.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  return best;
}

double _pct(List<double> sorted, double q) {
  if (sorted.isEmpty) return double.nan;
  final i = ((sorted.length - 1) * q).round();
  return sorted[i];
}

Map<String, Object?> _stats(List<double> values) {
  final s = [...values]..sort();
  double r(double v) => (v * 100).roundToDouble() / 100;
  return {
    'n': s.length,
    'p50': r(_pct(s, 0.5)),
    'p90': r(_pct(s, 0.9)),
    'p99': r(_pct(s, 0.99)),
    'max': r(s.isEmpty ? double.nan : s.last),
  };
}

/// One pass: scroll from the current offset to [target] at [speed] px/s.
///
/// With [external], the pass makes no jump: it posts a `ready` line, and the
/// driver of the page sends wheel events until the offset reaches [target].
Future<Map<String, Object?>> _pass(
  ScrollPosition position,
  double target,
  double speed,
  List<FrameTiming> timings, {
  Map<String, Object?>? external,
}) async {
  final start = position.pixels;
  final distance = target - start;
  final duration = distance.abs() / speed * 1000;
  final stamps = <double>[];
  final work = <double>[];
  final done = Completer<void>();
  timings.clear();
  final sw = Stopwatch();
  late final Ticker ticker;
  ticker = Ticker((elapsed) {
    final t = elapsed.inMicroseconds / 1000;
    stamps.add(
      SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds /
          1000,
    );
    sw
      ..reset()
      ..start();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      work.add(sw.elapsedMicroseconds / 1000);
    });
    final bool end;
    if (external != null) {
      end =
          (position.pixels - target).abs() < 1 ||
          (distance > 0 && position.pixels >= position.maxScrollExtent - 1) ||
          t > 30000;
    } else {
      final f = (t / duration).clamp(0.0, 1.0);
      position.jumpTo(start + distance * f);
      end = f >= 1;
    }
    if (end && !done.isCompleted) {
      ticker.stop();
      done.complete();
    }
  });
  ticker.start();
  if (external != null) {
    await _post({...external, 'event': 'ready', 'distance': distance});
  }
  await done.future;
  ticker.dispose();
  await _delay(400);
  final intervals = <double>[
    for (var i = 1; i < stamps.length; i++) stamps[i] - stamps[i - 1],
  ];
  final sorted = [...intervals]..sort();
  final vsync = sorted.isEmpty
      ? 16.7
      : _pct(sorted.take(sorted.length ~/ 2 + 1).toList(), 0.5);
  var missed = 0;
  var late = 0;
  for (final d in intervals) {
    final m = (d / vsync).round() - 1;
    if (m > 0) {
      missed += m;
      late++;
    }
  }
  final build = [
    for (final f in timings) f.buildDuration.inMicroseconds / 1000,
  ];
  final raster = [
    for (final f in timings) f.rasterDuration.inMicroseconds / 1000,
  ];
  return {
    'durMs': (stamps.isEmpty ? 0 : stamps.last - stamps.first).round(),
    'vsync': (vsync * 100).roundToDouble() / 100,
    'frames': stamps.length,
    'late': late,
    'missed': missed,
    'interval': _stats(intervals),
    'ints': [for (final d in intervals) (d * 10).roundToDouble() / 10],
    'works': [for (final w in work) (w * 10).roundToDouble() / 10],
    'work': _stats(work),
    'build': _stats(build),
    'raster': _stats(raster),
  };
}

Future<void> main() async {
  final q = Uri.base.queryParameters;
  final tabs = q['tabs'] == null
      ? List<int>.generate(16, (i) => i)
      : q['tabs']!.split(',').map(int.parse).toList();
  final speed = double.parse(q['speed'] ?? '1500');
  final passes = int.parse(q['passes'] ?? '2');
  final settle = int.parse(q['settle'] ?? '2000');
  final run = q['run'] ?? 'run';
  final wheel = q['drive'] == 'wheel';
  WidgetsFlutterBinding.ensureInitialized();
  final timings = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback(timings.addAll);
  final view = PlatformDispatcher.instance.implicitView!;
  await _post({
    'run': run,
    'event': 'start',
    'ua': _userAgent.toDart,
    'wasm': _isWasm,
    'dpr': view.devicePixelRatio,
    'size': [view.physicalSize.width, view.physicalSize.height],
  });
  for (final tab in tabs) {
    final sw = Stopwatch()..start();
    runApp(D3DemoApp(key: ValueKey('bench-$tab'), initialTab: tab));
    await SchedulerBinding.instance.endOfFrame;
    final firstFrameMs = sw.elapsedMilliseconds;
    await _delay(settle);
    final scrollable = _pageScrollable();
    if (scrollable == null) {
      await _post({'run': run, 'tab': tab, 'error': 'no scrollable'});
      continue;
    }
    final position = scrollable.position;
    final max = position.maxScrollExtent;
    for (var pass = 1; pass <= passes; pass++) {
      final down = await _pass(
        position,
        position.maxScrollExtent,
        speed,
        timings,
        external: wheel ? {'run': run, 'tab': tab, 'pass': pass} : null,
      );
      await _post({
        'run': run,
        'tab': tab,
        'pass': pass,
        'dir': 'down',
        'extent': max.round(),
        'drive': wheel ? 'wheel' : 'jump',
        if (pass == 1) 'firstFrameMs': firstFrameMs,
        ...down,
      });
      final up = await _pass(
        position,
        0,
        speed,
        timings,
        external: wheel ? {'run': run, 'tab': tab, 'pass': pass} : null,
      );
      await _post({'run': run, 'tab': tab, 'pass': pass, 'dir': 'up', ...up});
    }
  }
  await _post({'run': run, 'event': 'done'});
}
