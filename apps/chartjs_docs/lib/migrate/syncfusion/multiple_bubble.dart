// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Bubble with multiple series".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-multiple-bubble
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bubble_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// A country: the literacy rate, the GDP growth rate and the population in
/// billions.
typedef _Country = (num literacy, num growth, num size);

const List<(String, Color, List<_Country>)> _regions = [
  ('North America', Sf.blue, [(99.4, 2.2, 0.312), (86.1, 4.0, 0.115)]),
  (
    'Europe',
    Sf.purple,
    [(99, 0.7, 0.0818), (99.6, 3.4, 0.143), (79.2, 3.9, 0.162)],
  ),
  (
    'Asia',
    Sf.slate,
    [
      (92.2, 7.8, 1.347),
      (74, 6.5, 1.241),
      (90.4, 6.0, 0.238),
      (99, 0.2, 0.128),
      (92.6, 6.6, 0.096),
      (82.2, 3.97, 0.7),
      (72.5, 4.5, 0.7),
      (81, 3.5, 0.21),
      (66.8, 3.9, 0.028),
      (78.4, 2.9, 0.231),
    ],
  ),
  ('Africa', Sf.amber, [(72, 2.0, 0.0826), (61.3, 1.45, 0.162)]),
];

/// The bubbles of a series: each series scales its sizes by its own
/// largest size.
List<DataPoint> _bubbles(List<_Country> countries) {
  final maxSize = countries.map((c) => c.$3).reduce(math.max);
  return [
    for (final (literacy, growth, size) in countries)
      DataPoint.bubble(literacy, growth, sfBubbleRadius(size, maxSize)),
  ];
}

final ChartConfig _config = ChartConfig(
  datasets: [
    // order: -i draws each series over the series before it, as
    // Syncfusion does.
    for (final (i, (name, color, countries)) in _regions.indexed)
      sfBubbles(name, _bubbles(countries), color, order: -i),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfBubbleInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('World countries details'),
    // The legend keeps the order of the series.
    sfLegend(const CirclePointStyle(), reverse: true),
    sfBubbleTooltip(
      header: false,
      text: (item) {
        final (literacy, growth, size) =
            _regions[item.datasetIndex].$3[item.dataIndex];
        return [
          'Literacy rate : $literacy%',
          'GDP growth rate : $growth',
          'Population : ${size}B',
        ];
      },
    ),
  ],
  scales: [
    sfNumericXAxis(min: 60, max: 100, title: 'Literacy rate'),
    sfValueAxis(title: 'GDP growth rate'),
  ],
);

class const SfMultipleBubble({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 340,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of the countries of four regions',
    ),
  );
}
// #enddocregion sf-multiple-bubble

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfMultipleBubble(),
        ),
      ),
    ),
  );
}
