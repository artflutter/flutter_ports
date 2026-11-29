// Original code, not ported from Chart.js: the tests of the area chart page.
@TestOn('vm')
library;

import 'dart:io';

import 'package:chartjs_docs/examples/line_examples.dart';
import 'package:chartjs_docs/main.dart';
import 'package:chartjs_docs/pages/area_chart_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/dartpad_links.dart';
import 'support/file_sources.dart';

final Snippets _snippets = regionsOf(const ['$areaExamples/']);

/// Each form of the examples with more than one form.
const List<String> _variants = [
  'boundary..toStart',
  'boundary..toEnd',
  'boundary..toValue(25)',
  'boundary..none',
  'stack-shape..shape',
  'draw-time.beforeDraw',
  'draw-time.beforeDatasetsDraw',
  'propagate.propagate: false',
];

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DocsApp(sources: fileSources(), initialRoute: '/charts/area'),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(registerCharts);

  for (final size in const [Size(1440, 900), Size(800, 900), Size(412, 915)]) {
    testWidgets('the page builds at $size', (tester) async {
      await _show(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('Area Chart'), findsWidgets);
    });
  }

  testWidgets('each form of the examples draws', (tester) async {
    await _show(tester, const Size(1440, 900));
    for (final variant in _variants) {
      final chip = find.byKey(ValueKey(variant));
      await tester.ensureVisible(chip);
      await tester.pump();
      await tester.tap(chip);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull, reason: variant);
    }
  });

  testWidgets('the sidebar opens the area chart page', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DocsApp(sources: fileSources()));
    await tester.pump(const Duration(seconds: 1));
    final link = find.byKey(const ValueKey('page./charts/area'));
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Area Chart'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('the table gives the defaults of the filler', () {
    final defaults = filler.defaults! as FillerOptions;
    final values = <String, Object?>{
      'drawTime': defaults.drawTime,
      'propagate': defaults.propagate,
    };
    expect(values.keys, fillerProperties.map((row) => row.name));
    for (final row in fillerProperties) {
      final value = values[row.name];
      final text = switch (value) {
        final FillerDrawTime time => 'FillerDrawTime.${time.name}',
        _ => '$value',
      };
      expect(text, row.fallback, reason: row.name);
    }
  });

  test('each row is a parameter of FillerOptions', () {
    // The compiler checks each name of this call.
    const options = FillerOptions(
      drawTime: FillerDrawTime.beforeDraw,
      propagate: false,
    );
    expect(options.propagate, isFalse);
  });

  testWidgets('each live chart opens its sample in DartPad', (tester) async {
    await _show(tester, const Size(1440, 900));
    expect(await dartPadFiles(tester), dartPadSamples(areaExamples));
    for (final file in dartPadSamples(areaExamples)) {
      final sample = File(file).readAsStringSync();
      expect(sample, isNot(contains('package:chartjs_docs/')), reason: file);
    }
  });

  test('the region names are unique over the source files', () {
    expect(_snippets['area-basic'], contains('LineDataset('));
    for (final name in _snippets.names) {
      expect(_snippets[name], isNot(contains('docregion')), reason: name);
    }
  });
}
