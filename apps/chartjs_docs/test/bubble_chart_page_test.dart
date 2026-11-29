// Original code, not ported from Chart.js: the tests of the bubble chart page.
@TestOn('vm')
library;

import 'dart:io';

import 'package:chartjs_docs/examples/bubble_examples.dart';
import 'package:chartjs_docs/examples/line_examples.dart';
import 'package:chartjs_docs/main.dart';
import 'package:chartjs_docs/pages/bubble_chart_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/dartpad_links.dart';
import 'support/file_sources.dart';

final Snippets _snippets = regionsOf(const ['$bubbleExamples/']);

/// Each form of the examples with more than one form.
const List<String> _variants = [
  'active-on-top.drawActiveElementsOnTop: false',
  'styling.RectRotPointStyle',
  'styling.TrianglePointStyle',
  'styling.StarPointStyle',
  'styling.radius',
];

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DocsApp(sources: fileSources(), initialRoute: '/charts/bubble'),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

Object? _read(Object? scope, String key) => (scope! as JsObjectFace)[key];

/// The scope and the key of the default of each row with a chart default.
final Map<String, (Object?, String)> _defaultsOf = () {
  final point = _read(_read(defaults, 'elements'), 'point');
  return <String, (Object?, String)>{
    'borderWidth': (point, 'borderWidth'),
    'drawActiveElementsOnTop': (defaults, 'drawActiveElementsOnTop'),
    'hoverBorderWidth': (point, 'hoverBorderWidth'),
    'hoverRadius': (point, 'hoverRadius'),
    'pointStyle': (point, 'pointStyle'),
    'radius': (point, 'radius'),
  };
}();

bool _sameDefault(Object? actual, String text) => switch (actual) {
  final num value => value == num.parse(text),
  final bool value => '$value' == text,
  CirclePointStyle() => text == 'CirclePointStyle()',
  _ => false,
};

void main() {
  setUpAll(registerCharts);

  for (final size in const [Size(1440, 900), Size(800, 900), Size(412, 915)]) {
    testWidgets('the page builds at $size', (tester) async {
      await _show(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('Bubble Chart'), findsWidgets);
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

  testWidgets('the sidebar opens the bubble chart page', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DocsApp(sources: fileSources()));
    await tester.pump(const Duration(seconds: 1));
    final link = find.byKey(const ValueKey('page./charts/bubble'));
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bubble Chart'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('the table gives the defaults of the chart', () {
    for (final row in bubbleProperties) {
      final source = _defaultsOf[row.name];
      if (source == null) continue;
      final (scope, key) = source;
      expect(
        _sameDefault(_read(scope, key), row.fallback),
        isTrue,
        reason: row.name,
      );
    }
    expect(
      _defaultsOf.keys,
      everyElement(isIn(bubbleProperties.map((r) => r.name))),
    );
  });

  test('each row is a parameter of BubbleDataset', () {
    // The compiler checks each name of this call.
    final dataset = BubbleDataset(
      backgroundColor: const .constant(.solid(teal)),
      borderColor: const .constant(.solid(teal)),
      borderWidth: 1,
      clip: ChartClip.none,
      data: [DataPoint.bubble(1, 2, 3)],
      drawActiveElementsOnTop: true,
      hoverBackgroundColor: const .constant(.solid(teal)),
      hoverBorderColor: const .constant(.solid(teal)),
      hoverBorderWidth: 1,
      hoverRadius: 4,
      label: '',
      order: 0,
      pointStyle: const CirclePointStyle(),
      radius: 3,
      shadow: const ChartShadow(color: teal),
      xAxis: const LinearAxis(.x),
      yAxis: const LinearAxis(.y),
    );
    expect(dataset.label, '');
    final named = {
      'backgroundColor',
      'borderColor',
      'borderWidth',
      'clip',
      'data',
      'drawActiveElementsOnTop',
      'hoverBackgroundColor',
      'hoverBorderColor',
      'hoverBorderWidth',
      'hoverRadius',
      'label',
      'order',
      'pointStyle',
      'radius',
      'shadow',
      'xAxis',
      'yAxis',
    };
    expect(bubbleProperties.map((row) => row.name).toSet(), named);
  });

  test('the sample of the default options sets a default', () {
    final bubble = _read(Chart.overrides, 'bubble')! as JsObjectFace;
    addTearDown(() => bubble['hoverRadius'] = undefined);
    hoverRadiusInAllBubbleCharts();
    expect(bubble['hoverRadius'], 8);
  });

  testWidgets('each live chart opens its sample in DartPad', (tester) async {
    await _show(tester, const Size(1440, 900));
    expect(await dartPadFiles(tester), dartPadSamples(bubbleExamples));
    for (final file in dartPadSamples(bubbleExamples)) {
      final sample = File(file).readAsStringSync();
      expect(sample, isNot(contains('package:chartjs_docs/')), reason: file);
    }
  });

  test('the region names are unique over the source files', () {
    expect(_snippets['bubble-basic'], contains('BubbleDataset('));
    for (final name in _snippets.names) {
      expect(_snippets[name], isNot(contains('docregion')), reason: name);
    }
  });
}
