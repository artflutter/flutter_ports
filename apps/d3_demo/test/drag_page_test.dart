// Original code, not ported from D3: drag repaint isolation and controls.

import 'package:d3_demo/pages/drag_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('simultaneous node dragging rebuilds zero page or controls', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DragDemoPage())),
    );
    final canvas = find.byKey(const ValueKey('drag.canvas'));
    final origin = tester.getTopLeft(canvas);
    final scale = tester.getSize(canvas).width / 640;
    var rebuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is DragDemoPage ||
          element.widget is Slider ||
          element.widget is FilterChip) {
        rebuilds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    final a = await tester.startGesture(
      origin + const Offset(80, 280) * scale,
      pointer: 1,
    );
    final b = await tester.startGesture(
      origin + const Offset(220, 80) * scale,
      pointer: 2,
    );
    await tester.pump();
    expect(find.textContaining('active 2'), findsOneWidget);
    for (var i = 0; i < 30; i++) {
      await a.moveBy(const Offset(2, -1));
      await b.moveBy(const Offset(1, 2));
      await tester.pump(const Duration(microseconds: 8333));
    }
    expect(find.textContaining('drag 60'), findsOneWidget);
    expect(rebuilds, 0);
    await a.up();
    await b.up();
    await tester.pump();
    expect(find.textContaining('active 0'), findsOneWidget);
    expect(find.textContaining('end 2'), findsOneWidget);
    expect(rebuilds, 0);
    await tester.tap(find.byKey(const ValueKey('drag.snap')));
    await tester.pump();
    expect(
      tester
          .widget<FilterChip>(find.byKey(const ValueKey('drag.snap')))
          .selected,
      isTrue,
    );
    await tester.drag(
      find.byKey(const ValueKey('drag.threshold')),
      const Offset(50, 0),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
