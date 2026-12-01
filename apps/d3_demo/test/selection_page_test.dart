// Original code, not ported from D3: rebuild-count & interaction tests for
// SelectionDemoPage.

import 'package:d3_demo/pages/selection_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'joins, hover, and node inspection rebuild 0 page or unrelated controls',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SelectionDemoPage())),
      );
      await tester.pump();

      expect(
        find.text('General Update Pattern (D3Node + D3ScenePainter)'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('selection.stats')), findsOneWidget);
      expect(find.text('Enter: 12'), findsOneWidget);

      var pageRebuilds = 0;
      var randomizeRebuilds = 0;
      var shuffleRebuilds = 0;
      var sortRebuilds = 0;
      var toggleRebuilds = 0;
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        final w = element.widget;
        if (w is SelectionDemoPage) pageRebuilds++;
        final key = w.key;
        if (key == const ValueKey('selection.randomize')) randomizeRebuilds++;
        if (key == const ValueKey('selection.shuffle')) shuffleRebuilds++;
        if (key == const ValueKey('selection.sort')) sortRebuilds++;
        if (key == const ValueKey('selection.toggleMode')) toggleRebuilds++;
        previous?.call(element, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      // 1. Trigger Randomize, Shuffle, Sort — page and toggle rebuild 0 times,
      //    and tapping one button never rebuilds sibling buttons.
      await tester.tap(find.byKey(const ValueKey('selection.randomize')));
      await tester.pump();
      expect(pageRebuilds, 0);
      expect(shuffleRebuilds, 0);
      expect(sortRebuilds, 0);
      expect(toggleRebuilds, 0);

      final randBeforeShuffle = randomizeRebuilds;
      await tester.tap(find.byKey(const ValueKey('selection.shuffle')));
      await tester.pump();
      expect(pageRebuilds, 0);
      expect(randomizeRebuilds, randBeforeShuffle);
      expect(sortRebuilds, 0);
      expect(toggleRebuilds, 0);

      final shuffleBeforeSort = shuffleRebuilds;
      await tester.tap(find.byKey(const ValueKey('selection.sort')));
      await tester.pump();
      expect(pageRebuilds, 0);
      expect(randomizeRebuilds, randBeforeShuffle);
      expect(shuffleRebuilds, shuffleBeforeSort);
      expect(toggleRebuilds, 0);

      // 2. Toggle Keyed vs Index Join mode — page & action buttons rebuild 0x.
      final sortBeforeToggle = sortRebuilds;
      await tester.tap(find.byKey(const ValueKey('selection.toggleMode')));
      await tester.pump();
      expect(find.text('Index Join'), findsOneWidget);
      expect(pageRebuilds, 0);
      expect(randomizeRebuilds, randBeforeShuffle);
      expect(shuffleRebuilds, shuffleBeforeSort);
      expect(sortRebuilds, sortBeforeToggle);

      // 3. Hover and tap bars on the D3SceneView canvas — 0 page or control
      //    rebuilds!
      final toggleBeforeCanvas = toggleRebuilds;
      final viewportRect = tester.getRect(
        find.byKey(const ValueKey('selection.viewport')),
      );
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      Offset? hitPos;
      for (var dx = 40.0; dx < viewportRect.width - 40.0; dx += 20.0) {
        final pos = Offset(viewportRect.left + dx, viewportRect.top + 240);
        await tester.sendEventToBinding(mouse.hover(pos));
        await tester.pump();
        if (find.textContaining('Tag: rect').evaluate().isNotEmpty) {
          hitPos ??= pos;
        }
      }
      expect(hitPos, isNotNull);
      await tester.tapAt(hitPos!);
      await tester.pump();
      expect(pageRebuilds, 0);
      expect(randomizeRebuilds, randBeforeShuffle);
      expect(shuffleRebuilds, shuffleBeforeSort);
      expect(sortRebuilds, sortBeforeToggle);
      expect(toggleRebuilds, toggleBeforeCanvas);

      // Inspector panel updated with D3Node details on hover/tap.
      expect(find.textContaining('Tag: rect'), findsOneWidget);
      expect(find.textContaining('Classes:'), findsOneWidget);
      expect(find.textContaining('Datum:'), findsOneWidget);
      expect(find.textContaining('Attributes:'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
}
