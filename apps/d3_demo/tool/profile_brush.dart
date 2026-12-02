// Original code, not ported from D3: brush demo frame-timing profile.
// Run with flutter run --profile -t tool/profile_brush.dart on a device.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:math' as math;

import 'package:d3_demo/pages/brush_page.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final samples = <FrameTiming>[];
  var frame = 0;
  final controllers = <D3BrushController>[];
  void collect(List<FrameTiming> timings) {
    if (frame > 60 && frame <= 660) samples.addAll(timings);
  }

  SchedulerBinding.instance.addTimingsCallback(collect);
  runApp(const MaterialApp(home: Scaffold(body: BrushDemoPage())));
  void discover(Element element) {
    final widget = element.widget;
    if (widget is D3BrushView && !controllers.contains(widget.controller)) {
      controllers.add(widget.controller);
    }
    element.visitChildElements(discover);
  }

  // Each brush of the page resizes from its lower right corner (2D) or its
  // right edge (the x brush of the overview).
  void tick(Duration elapsed) {
    final x = 400 + 120 * math.sin(frame / 24);
    final y = 200 + 70 * math.cos(frame / 19);
    for (final controller in controllers) {
      final b = controller.behavior;
      final xOnly = b.mode == BrushMode.x;
      if (frame % 120 == 0) {
        b
          ..handlePointerUp()
          ..move(
            xOnly
                ? const BrushSelection1D(100, 400)
                : const BrushSelection2D(100, 60, 400, 240),
          )
          ..handlePointerDown(400, xOnly ? b.extent.y1 / 2 : 240);
      }
      b.handlePointerMove(x, xOnly ? b.extent.y1 / 2 : y);
    }
    frame++;
    if (frame <= 660) {
      SchedulerBinding.instance.scheduleFrameCallback(tick);
    } else {
      for (final controller in controllers) {
        controller.behavior.handlePointerUp();
      }
      Future<void>.delayed(const Duration(seconds: 1), () {
        SchedulerBinding.instance.removeTimingsCallback(collect);
        final build =
            samples.map((f) => f.buildDuration.inMicroseconds).toList()..sort();
        final raster =
            samples.map((f) => f.rasterDuration.inMicroseconds).toList()
              ..sort();
        int percentile(List<int> values, double p) =>
            values[(values.length * p).floor().clamp(0, values.length - 1)];
        print(
          jsonEncode({
            'profile': 'brush-demo-2400',
            'frames': samples.length,
            'build_p50_us': percentile(build, .5),
            'build_p95_us': percentile(build, .95),
            'raster_p50_us': percentile(raster, .5),
            'raster_p95_us': percentile(raster, .95),
            'over_60hz': samples
                .where(
                  (f) =>
                      f.buildDuration.inMicroseconds > 16667 ||
                      f.rasterDuration.inMicroseconds > 16667,
                )
                .length,
            'over_120hz': samples
                .where(
                  (f) =>
                      f.buildDuration.inMicroseconds > 8333 ||
                      f.rasterDuration.inMicroseconds > 8333,
                )
                .length,
          }),
        );
      });
    }
  }

  WidgetsBinding.instance.addPostFrameCallback((_) {
    discover(WidgetsBinding.instance.rootElement!);
    SchedulerBinding.instance.scheduleFrameCallback(tick);
  });
}
