// Original code, not ported from D3: brush rebuild counts and controls.

import 'package:d3_demo/pages/brush_page.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('drag and resize rebuild zero page, mode chips or buttons', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BrushDemoPage())),
    );
    await tester.pump();
    var rebuilds = 0;
    final previous = debugOnRebuildDirtyWidget;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if (element.widget is BrushDemoPage ||
          element.widget is ChoiceChip ||
          element.widget is FilledButton ||
          element.widget is OutlinedButton) {
        rebuilds++;
      }
      previous?.call(element, builtOnce);
    };
    addTearDown(() => debugOnRebuildDirtyWidget = previous);
    final plot = find.byKey(const ValueKey('brush.scatter'));
    final origin = tester.getTopLeft(plot);
    final gesture = await tester.startGesture(origin + const Offset(100, 80));
    for (var i = 0; i < 30; i++) {
      await gesture.moveTo(origin + Offset(150 + i * 5, 120 + i * 2));
      await tester.pump(const Duration(microseconds: 8333));
    }
    await gesture.up();
    await tester.pump();
    expect(rebuilds, 0);
    final view = tester.widget<D3BrushView>(plot);
    final b = view.controller.behavior;
    final resize = await tester.startGesture(origin + Offset(b.x1, b.y1));
    await resize.moveBy(const Offset(20, 20));
    await tester.pump();
    await resize.up();
    await tester.pump();
    expect(rebuilds, 0);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('brush.readout'))).data,
      isNot(startsWith('0 / 2400 selected')),
    );
    await tester.tap(find.byKey(const ValueKey('brush.clear')));
    await tester.pump();
    expect(find.textContaining('0 / 2400 selected'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('brush.mode.x')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('brush.center')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<D3BrushView>(plot).controller.value,
      isA<BrushSelection1D>(),
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
