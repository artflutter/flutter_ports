// Original code, not ported from D3: rebuild-count, lazy-rendering, and
// interaction tests for FetchDemoPage.

import 'package:d3_demo/pages/fetch_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'repeated fetches rebuild 0 static controls and stay within frame budget',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FetchDemoPage())),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Typed HTTP Data Loader & Mock Playground'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('fetch.list.table')), findsOneWidget);
      expect(find.text('20 rows × 5 cols'), findsOneWidget);

      // Verify rapid repeated refetches via the Fetch button rebuild 0 page
      // roots, 0 preset buttons, 0 endpoint chips, 0 status chips, and 0
      // latency sliders when responses arrive.
      var staticControlRebuilds = 0;
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        final w = element.widget;
        if (w is FetchDemoPage ||
            w is ChoiceChip ||
            w is Slider ||
            w is OutlinedButton) {
          staticControlRebuilds++;
        }
        previous?.call(element, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      final sw = Stopwatch()..start();
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('fetch.refetch')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
      }
      sw.stop();

      expect(staticControlRebuilds, 0);
      expect(sw.elapsedMilliseconds, lessThan(2000));

      // Switch to 2,500-row CSV and confirm lazy ListView.builder renders only
      // the visible window rather than all 2,500 rows.
      await tester.tap(find.byKey(const ValueKey('fetch.preset.csvLarge')));
      await tester.pumpAndSettle();
      expect(find.text('2500 rows × 5 cols'), findsOneWidget);
      expect(find.text('S-0000'), findsOneWidget);
      expect(find.text('S-2499'), findsNothing);

      // Switch to JSON Tree (1,500 items).
      await tester.tap(find.byKey(const ValueKey('fetch.preset.json')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fetch.list.json')), findsOneWidget);
      expect(find.text('1500 JSON items'), findsOneWidget);

      // Switch to SVG / XML.
      await tester.tap(find.byKey(const ValueKey('fetch.preset.svg')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fetch.list.xml')), findsOneWidget);

      // Switch to Binary D3Blob.
      await tester.tap(find.byKey(const ValueKey('fetch.preset.binary')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fetch.list.blob')), findsOneWidget);
      expect(find.textContaining('D3Blob(32768 B'), findsOneWidget);

      // Verify 204 No Content, 404 Not Found, and 500 Server Error presets.
      await tester.tap(find.byKey(const ValueKey('fetch.preset.204')));
      await tester.pumpAndSettle();
      expect(find.text('null (204 No Content)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('fetch.preset.404')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fetch.errorText')), findsOneWidget);
      expect(
        find.textContaining('FetchStatusException: 404 Not Found'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('fetch.preset.500')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('FetchStatusException: 500 Internal Server Error'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );
}
