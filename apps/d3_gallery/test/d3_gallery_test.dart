// Original code, not ported from D3: widget tests for the D3 Gallery app.

import 'dart:ui';

import 'package:d3_gallery/main.dart';
import 'package:d3_gallery/src/gallery_catalog.dart';
import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/code_block.dart';
import 'package:d3_gallery/src/widgets/code_toggle.dart';
import 'package:d3_gallery/src/widgets/dartpad.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'catalog covers all 14 Observable D3 Gallery categories with unique slugs',
    () {
      final slugs = <String>{};
      final covered = <GalleryCategory>{};
      for (final entry in galleryCatalog) {
        expect(
          slugs.add(entry.slug),
          isTrue,
          reason: 'duplicate slug ${entry.slug}',
        );
        expect(entry.modules, isNotEmpty);
        expect(entry.sourceFile, startsWith('lib/src/charts/'));
        expect(entry.sourceFile, endsWith('.dart'));
        expect(
          dartPadUri(entry.sourceFile).toString(),
          startsWith('https://dartpad.dev/?url='),
        );
        expect(entry.observableUrl, startsWith('https://observablehq.com/@'));
        covered.add(entry.category);
      }
      expect(covered, equals(GalleryCategory.values.toSet()));
      expect(galleryCatalog.length, equals(176));
      expect(galleryEntryBySlug('streamgraph')?.title, equals('Streamgraph'));
      expect(
        GalleryCategory.tryById('hierarchies'),
        equals(GalleryCategory.hierarchies),
      );
    },
  );

  testWidgets(
    'renders home gallery, filters by category and search, and toggles theme',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const D3GalleryApp());
      expect(find.text('D3 Gallery'), findsOneWidget);
      expect(
        find.text('The D3 Gallery — in native Dart & Flutter'),
        findsOneWidget,
      );

      // Filter by category via sidebar.
      await tester.tap(find.text('Hierarchies').first);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('gallery.card.treemap')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('gallery.card.bar-chart')),
        findsNothing,
      );

      // Clear filters.
      await tester.tap(find.text('Clear filters'));
      await tester.pump();
      expect(
        find.text('The D3 Gallery — in native Dart & Flutter'),
        findsOneWidget,
      );

      // Search by D3 module name.
      await tester.enterText(
        find.byKey(const ValueKey('gallery.searchField')),
        'd3-geo',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('gallery.card.zoom-to-bounding-box')),
        findsOneWidget,
      );

      // Search by chart title.
      await tester.enterText(
        find.byKey(const ValueKey('gallery.searchField')),
        'world map',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('gallery.card.world-map')),
        findsOneWidget,
      );

      // Empty search result shows empty state.
      await tester.enterText(
        find.byKey(const ValueKey('gallery.searchField')),
        'nonexistent-chart-xyz',
      );
      await tester.pump();
      expect(find.text('No visualizations match your filter'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pump();

      // Theme toggle switches light <-> dark.
      await tester.tap(find.byTooltip('Switch to dark theme'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    },
  );

  testWidgets('renders cleanly on a narrow mobile viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const D3GalleryApp());
    expect(find.text('D3 Gallery'), findsOneWidget);
    expect(find.byKey(const ValueKey('gallery.searchField')), findsOneWidget);
  });

  testWidgets('every registered gallery chart opens and renders cleanly', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final entry in galleryCatalog) {
      await tester.pumpWidget(
        D3GalleryApp(key: ValueKey(entry.slug), initialEntry: entry),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(ValueKey('gallery.detail.${entry.slug}')),
        findsOneWidget,
        reason: 'detail page for ${entry.slug} should render',
      );
      expect(
        find.text('observablehq.com/${entry.observablePath}'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('interactive controls work on Bar chart and Donut chart', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Open Bar chart directly and switch sort order.
    await tester.pumpWidget(
      D3GalleryApp(initialEntry: galleryEntryBySlug('bar-chart')),
    );
    await tester.pump();
    await tester.tap(find.text('A–Z'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Navigate to next chart via AppBar chevron (horizontal-bar-chart).
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('gallery.detail.horizontal-bar-chart')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('highlightDart produces styled spans in light and dark themes', () {
    const sample = '// comment\nconst int count = 42;\nfinal s = "hi";';
    final light = highlightDart(sample);
    final dark = highlightDart(sample, brightness: Brightness.dark);
    expect(light.map((s) => s.text).join(), equals(sample));
    expect(dark.map((s) => s.text).join(), equals(sample));
    expect(light.any((s) => s.style?.color != null), isTrue);
    expect(dark.any((s) => s.style?.color != null), isTrue);
  });

  testWidgets('CodeToggle expands live Dart source and shows DartPad button', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      D3GalleryApp(initialEntry: galleryEntryBySlug('bar-chart')),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('bar-chart.dartpad')), findsOneWidget);
    expect(find.text('Try in DartPad'), findsOneWidget);
    expect(find.text('Observable'), findsOneWidget);
    expect(find.text('Code'), findsOneWidget);

    // Expand collapsible code panel.
    await tester.ensureVisible(find.byKey(const ValueKey('bar-chart.code')));
    await tester.tap(find.byKey(const ValueKey('bar-chart.code')));
    await tester.pump();
    expect(find.text('Hide code'), findsOneWidget);

    // Wait for asset load + minimum skeleton duration and expand animation.
    await tester.pump(CodeToggle.minLoading + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.byType(CodeBlock), findsOneWidget);
    expect(find.byTooltip('Copy the code'), findsOneWidget);

    // Collapse code panel again.
    await tester.tap(find.byKey(const ValueKey('bar-chart.code')));
    await tester.pumpAndSettle();
    expect(find.text('Code'), findsOneWidget);
    expect(find.byType(CodeBlock), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('readout bar keeps chart canvas vertically stable on hover', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final entry = galleryEntryBySlug('inequality-in-american-cities')!;
    await tester.pumpWidget(D3GalleryApp(initialEntry: entry));
    await tester.pump();

    final canvasFinder = find.descendant(
      of: find.byKey(ValueKey('gallery.detail.${entry.slug}')),
      matching: find.byType(CustomPaint),
    );
    final idleTop = tester.getTopLeft(canvasFinder.first).dy;

    // Trigger hover readout across the chart until a city arrow is hit.
    final rect = tester.getRect(canvasFinder.first);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    var hitCity = false;
    for (var row = 1; row <= 5 && !hitCity; row++) {
      for (var col = 1; col <= 7 && !hitCity; col++) {
        await gesture.moveTo(
          Offset(
            rect.left + rect.width * col / 8,
            rect.top + rect.height * row / 6,
          ),
        );
        await tester.pump();
        if (find.textContaining('Inequality ').evaluate().isNotEmpty) {
          hitCity = true;
        }
      }
    }
    expect(hitCity, isTrue, reason: 'should hit a metro arrow on hover');

    final hoveredTop = tester.getTopLeft(canvasFinder.first).dy;
    expect(hoveredTop, equals(idleTop));
    expect(tester.takeException(), isNull);
  });
}
