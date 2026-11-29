// Original code, not ported from Chart.js: the tests of the polar area page.
@TestOn('vm')
library;

import 'dart:io';

import 'package:chartjs_docs/examples/line_examples.dart';
import 'package:chartjs_docs/examples/polar_examples.dart';
import 'package:chartjs_docs/main.dart';
import 'package:chartjs_docs/pages/polar_chart_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/dartpad_links.dart';
import 'support/file_sources.dart';

final Snippets _snippets = regionsOf(const ['$polarExamples/']);

/// Each form of the examples with more than one form.
const List<String> _variants = [
  'styling.circular: false',
  'styling.spacing',
  'border-align.inner',
  'config.RadialLinearAxis',
];

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DocsApp(sources: fileSources(), initialRoute: '/charts/polar'),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

Object? _read(Object? scope, String key) => (scope! as JsObjectFace)[key];

/// The scope and the key of the default of each row with a chart default.
final Map<String, (Object?, String)> _defaultsOf = () {
  final arc = _read(_read(defaults, 'elements'), 'arc');
  final dataset = _read(_read(defaults, 'datasets'), 'polarArea');
  return <String, (Object?, String)>{
    'borderAlign': (arc, 'borderAlign'),
    'borderRadius': (arc, 'borderRadius'),
    'borderWidth': (arc, 'borderWidth'),
    'offset': (arc, 'offset'),
    'selfJoin': (arc, 'selfJoin'),
    'spacing': (dataset, 'spacing'),
    'spacingMode': (dataset, 'spacingMode'),
  };
}();

bool _sameDefault(Object? actual, String text) => switch (actual) {
  final num value => value == num.parse(text),
  final bool value => '$value' == text,
  final Enum value => '$value' == text,
  _ => false,
};

void main() {
  setUpAll(registerCharts);

  for (final size in const [Size(1440, 900), Size(800, 900), Size(412, 915)]) {
    testWidgets('the page builds at $size', (tester) async {
      await _show(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('Polar Area Chart'), findsWidgets);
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

  testWidgets('the sidebar opens the polar area chart page', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DocsApp(sources: fileSources()));
    await tester.pump(const Duration(seconds: 1));
    final link = find.byKey(const ValueKey('page./charts/polar'));
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Polar Area Chart'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('the table gives the defaults of the chart', () {
    for (final row in polarProperties) {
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
      everyElement(isIn(polarProperties.map((r) => r.name))),
    );
  });

  test('each row is a parameter of PolarAreaDataset', () {
    // The compiler checks each name of this call.
    const dataset = PolarAreaDataset(
      angle: 72,
      backgroundColor: .constant(.solid(teal)),
      borderAlign: ArcBorderAlign.inner,
      borderColor: .constant(.solid(teal)),
      borderJoinStyle: StrokeJoin.round,
      borderRadius: 1,
      borderWidth: 1,
      clip: ChartClip.none,
      data: [1],
      hoverBackgroundColor: .constant(.solid(teal)),
      hoverBorderColor: .constant(.solid(teal)),
      hoverBorderWidth: 1,
      hoverOffset: 1,
      label: '',
      offset: 0,
      order: 0,
      selfJoin: false,
      shadow: ChartShadow(color: teal),
      spacing: 0,
      spacingMode: ArcSpacingMode.angular,
    );
    expect(dataset.label, '');
    final named = {
      'angle',
      'backgroundColor',
      'borderAlign',
      'borderColor',
      'borderJoinStyle',
      'borderRadius',
      'borderWidth',
      'clip',
      'data',
      'hoverBackgroundColor',
      'hoverBorderColor',
      'hoverBorderWidth',
      'hoverOffset',
      'label',
      'offset',
      'order',
      'selfJoin',
      'shadow',
      'spacing',
      'spacingMode',
    };
    expect(polarProperties.map((row) => row.name).toSet(), named);
  });

  test('the sample of the default options sets a default', () {
    final polar = _read(Chart.overrides, 'polarArea')! as JsObjectFace;
    final before = polar['animation'];
    addTearDown(() => polar['animation'] = before);
    noScaleAnimationInAllPolarAreaCharts();
    final animation = polar['animation']! as JsObjectFace;
    expect(animation['animateScale'], isFalse);
  });

  testWidgets('each live chart opens its sample in DartPad', (tester) async {
    await _show(tester, const Size(1440, 900));
    expect(await dartPadFiles(tester), dartPadSamples(polarExamples));
    for (final file in dartPadSamples(polarExamples)) {
      final sample = File(file).readAsStringSync();
      expect(sample, isNot(contains('package:chartjs_docs/')), reason: file);
    }
  });

  test('the region names are unique over the source files', () {
    expect(_snippets['polar-basic'], contains('PolarAreaDataset('));
    for (final name in _snippets.names) {
      expect(_snippets[name], isNot(contains('docregion')), reason: name);
    }
  });
}
