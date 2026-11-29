// Original code, not ported from Chart.js: the tests of the radar page.
@TestOn('vm')
library;

import 'dart:io';

import 'package:chartjs_docs/examples/line_examples.dart';
import 'package:chartjs_docs/examples/radar_examples.dart';
import 'package:chartjs_docs/main.dart';
import 'package:chartjs_docs/pages/radar_chart_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/dartpad_links.dart';
import 'support/file_sources.dart';

final Snippets _snippets = regionsOf(const ['$radarExamples/']);

Future<void> _show(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DocsApp(sources: fileSources(), initialRoute: '/charts/radar'),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(seconds: 2));
}

Object? _read(Object? scope, String key) => (scope! as JsObjectFace)[key];

/// The scope and the key of the default of each row with a chart default.
final Map<String, (Object?, String)> _defaultsOf = () {
  final elements = _read(defaults, 'elements');
  final line = _read(elements, 'line');
  final point = _read(elements, 'point');
  final radar = _read(_read(_read(defaults, 'datasets'), 'radar'), 'elements');
  return <String, (Object?, String)>{
    'borderCapStyle': (line, 'borderCapStyle'),
    'borderDash': (line, 'borderDash'),
    'borderDashOffset': (line, 'borderDashOffset'),
    'borderJoinStyle': (line, 'borderJoinStyle'),
    'borderWidth': (line, 'borderWidth'),
    'fill': (_read(radar, 'line'), 'fill'),
    'tension': (line, 'tension'),
    'pointBorderWidth': (point, 'borderWidth'),
    'pointHitRadius': (point, 'hitRadius'),
    'pointHoverBorderWidth': (point, 'hoverBorderWidth'),
    'pointHoverRadius': (point, 'hoverRadius'),
    'pointRadius': (point, 'radius'),
    'pointRotation': (point, 'rotation'),
    'pointStyle': (point, 'pointStyle'),
  };
}();

bool _sameDefault(Object? actual, String text) => switch (actual) {
  final num value => value == num.parse(text),
  final Enum value => '$value' == text,
  final List<Object?> value => value.isEmpty && text == '[]',
  CirclePointStyle() => text == 'CirclePointStyle()',
  _ when identical(actual, FillTarget.toStart) => text == 'FillTarget.toStart',
  _ => false,
};

void main() {
  setUpAll(registerCharts);

  for (final size in const [Size(1440, 900), Size(800, 900), Size(412, 915)]) {
    testWidgets('the page builds at $size', (tester) async {
      await _show(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('Radar Chart'), findsWidgets);
    });
  }

  testWidgets('the sidebar opens the radar chart page', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DocsApp(sources: fileSources()));
    await tester.pump(const Duration(seconds: 1));
    final link = find.byKey(const ValueKey('page./charts/radar'));
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Radar Chart'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('the table gives the defaults of the chart', () {
    for (final row in radarProperties) {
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
      everyElement(isIn(radarProperties.map((r) => r.name))),
    );
  });

  test('each row is a parameter of RadarDataset', () {
    // The compiler checks each name of this call.
    const dataset = RadarDataset(
      backgroundColor: .constant(.solid(teal)),
      borderCapStyle: StrokeCap.butt,
      borderColor: .constant(.solid(teal)),
      borderDash: [],
      borderDashOffset: 0,
      borderJoinStyle: StrokeJoin.miter,
      borderWidth: 3,
      clip: ChartClip.none,
      data: [1],
      fill: FillTarget.toStart,
      hoverBackgroundColor: .constant(.solid(teal)),
      hoverBorderCapStyle: StrokeCap.round,
      hoverBorderColor: .constant(.solid(teal)),
      hoverBorderDash: [2],
      hoverBorderDashOffset: 0,
      hoverBorderJoinStyle: StrokeJoin.round,
      hoverBorderWidth: 1,
      label: '',
      order: 0,
      pointBackgroundColor: .constant(.solid(teal)),
      pointBorderColor: .constant(.solid(teal)),
      pointBorderWidth: 1,
      pointHitRadius: .constant(1),
      pointHoverBackgroundColor: .constant(.solid(teal)),
      pointHoverBorderColor: .constant(.solid(teal)),
      pointHoverBorderWidth: .constant(1),
      pointHoverRadius: .constant(4),
      pointRadius: .constant(3),
      pointRotation: .constant(0),
      pointStyle: .constant(CirclePointStyle()),
      spanGaps: true,
      tension: 0,
    );
    expect(dataset.label, '');
    expect(radarProperties, hasLength(32));
  });

  testWidgets('each live chart opens its sample in DartPad', (tester) async {
    await _show(tester, const Size(1440, 900));
    expect(await dartPadFiles(tester), dartPadSamples(radarExamples));
    for (final file in dartPadSamples(radarExamples)) {
      final sample = File(file).readAsStringSync();
      expect(sample, isNot(contains('package:chartjs_docs/')), reason: file);
    }
  });

  test('the region names are unique over the source files', () {
    expect(_snippets['radar-basic'], contains('RadarDataset('));
    for (final name in _snippets.names) {
      expect(_snippets[name], isNot(contains('docregion')), reason: name);
    }
  });
}
