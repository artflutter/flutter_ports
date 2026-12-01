// Original code, not ported from D3: two-pointer drag frame-timing probe.
// Run with flutter run --profile -t lib/main_drag_profile.dart.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:math' as math;

import 'package:d3_demo/pages/drag_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

final GlobalKey _page = GlobalKey();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      home: Scaffold(body: DragDemoPage(key: _page)),
    ),
  );
  await Future<void>.delayed(const Duration(seconds: 2));
  final canvas = _canvas(_page.currentContext! as Element)!;
  final origin = canvas.localToGlobal(Offset.zero);
  final scale = canvas.size.width / 640;
  final a = origin + const Offset(80, 280) * scale;
  final b = origin + const Offset(220, 80) * scale;
  final binding = GestureBinding.instance;
  for (final (id, point) in [(1, a), (2, b)]) {
    binding
      ..handlePointerEvent(PointerAddedEvent(pointer: id, position: point))
      ..handlePointerEvent(PointerDownEvent(pointer: id, position: point));
  }
  final timings = <FrameTiming>[];
  void collect(List<FrameTiming> batch) => timings.addAll(batch);
  var lastA = a;
  var lastB = b;
  for (var frame = 0; frame < 720; frame++) {
    if (frame == 120) SchedulerBinding.instance.addTimingsCallback(collect);
    final delta = Offset(math.sin(frame / 30) * 60, math.cos(frame / 40) * 30);
    final nextA = a + delta;
    final nextB = b - delta;
    binding
      ..handlePointerEvent(
        PointerMoveEvent(pointer: 1, position: nextA, delta: nextA - lastA),
      )
      ..handlePointerEvent(
        PointerMoveEvent(pointer: 2, position: nextB, delta: nextB - lastB),
      );
    lastA = nextA;
    lastB = nextB;
    await SchedulerBinding.instance.endOfFrame;
  }
  binding
    ..handlePointerEvent(PointerUpEvent(pointer: 1, position: lastA))
    ..handlePointerEvent(PointerUpEvent(pointer: 2, position: lastB));
  await Future<void>.delayed(const Duration(seconds: 1));
  SchedulerBinding.instance.removeTimingsCallback(collect);
  final build = timings.map((t) => t.buildDuration.inMicroseconds).toList()
    ..sort();
  final raster = timings.map((t) => t.rasterDuration.inMicroseconds).toList()
    ..sort();
  Map<String, int> stats(List<int> values) => {
    'p50_us': values[values.length ~/ 2],
    'p95_us': values[(values.length * 0.95).floor()],
    'max_us': values.last,
    'over_8333_us': values.where((v) => v > 8333).length,
    'over_16667_us': values.where((v) => v > 16667).length,
  };
  print(
    jsonEncode({
      'probe': 'd3-drag-two-pointer',
      'frames': timings.length,
      'build': stats(build),
      'raster': stats(raster),
    }),
  );
}

RenderBox? _canvas(Element element) {
  if (element.widget.key == const ValueKey<String>('drag.canvas')) {
    return element.findRenderObject()! as RenderBox;
  }
  RenderBox? result;
  element.visitChildElements((child) => result ??= _canvas(child));
  return result;
}
