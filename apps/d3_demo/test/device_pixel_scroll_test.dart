// Original code, not ported from D3: tests of the whole-pixel scroll.

import 'package:d3_demo/device_pixel_scroll.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const ratio = 2.625;

  Future<ScrollPosition> pumpList(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: DevicePixelScroll(
          child: ListView(
            children: [
              for (var i = 0; i < 100; i++)
                SizedBox(height: 97.3, child: Text('$i')),
            ],
          ),
        ),
      ),
    );
    return tester.state<ScrollableState>(find.byType(Scrollable)).position;
  }

  bool onDevicePixel(double pixels) {
    final device = pixels * ratio;
    return (device - device.roundToDouble()).abs() < 1e-6;
  }

  testWidgets('a jump lands on a whole device pixel', (tester) async {
    final position = await pumpList(tester);
    position.jumpTo(123.456);
    await tester.pump();
    expect(onDevicePixel(position.pixels), isTrue);
    expect(position.pixels, closeTo(123.456, 0.5 / ratio));
  });

  testWidgets('a slow drag keeps its sub-pixel steps', (tester) async {
    final position = await pumpList(tester);
    final gesture = await tester.startGesture(const Offset(200, 600));
    // Pass the drag slop first, then 40 steps of 0.1 logical pixels.
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    final start = position.pixels;
    for (var i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(0, -0.1));
      await tester.pump();
      expect(onDevicePixel(position.pixels), isTrue);
    }
    expect(position.pixels - start, closeTo(4, 1 / ratio));
    await gesture.up();
  });

  testWidgets('a fling stays on whole device pixels', (tester) async {
    final position = await pumpList(tester);
    await tester.fling(find.byType(ListView), const Offset(0, -900), 3000);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(onDevicePixel(position.pixels), isTrue);
    }
    expect(position.pixels, greaterThan(500));
  });
}
