// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Default bubble chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-default-bubble
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bubble_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The countries: the literacy rate, the GDP growth rate and the
/// population in billions.
const List<(String, num, num, num)> _countries = [
  ('China', 92.2, 7.8, 1.347),
  ('India', 74, 6.5, 1.241),
  ('Indonesia', 90.4, 6.0, 0.238),
  ('US', 99.4, 2.2, 0.312),
  ('Germany', 99, 0.7, 0.0818),
  ('Egypt', 72, 2.0, 0.0826),
  ('Russia', 99.6, 3.4, 0.143),
  ('Japan', 99, 0.2, 0.128),
  ('Mexico', 86.1, 4.0, 0.115),
  ('Philippines', 92.6, 6.6, 0.096),
  ('Nigeria', 61.3, 1.45, 0.162),
  ('Hong Kong', 82.2, 3.97, 0.7),
  ('Netherland', 79.2, 3.9, 0.162),
  ('Jordan', 72.5, 4.5, 0.7),
  ('Australia', 81, 3.5, 0.21),
  ('Mongolia', 66.8, 3.9, 0.028),
  ('Taiwan', 78.4, 2.9, 0.231),
];

final num _maxSize = _countries.map((c) => c.$4).reduce(math.max);

final ChartConfig _config = ChartConfig(
  datasets: [
    // BubbleSeries(opacity: 0.7): the size gives the radius.
    sfBubbles('Countries', [
      for (final (_, literacy, growth, size) in _countries)
        DataPoint.bubble(literacy, growth, sfBubbleRadius(size, _maxSize)),
    ], Sf.blue),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  interaction: sfBubbleInteraction,
  plugins: [sfTooltipLook],
  pluginOptions: [
    sfTitle('World countries details'),
    const LegendOptions(display: false),
    // format: 'point.x\nLiteracy rate : point.x%\nGDP growth rate :
    // point.y\nPopulation : point.sizeB'
    sfBubbleTooltip(
      header: false,
      text: (item) {
        final (_, literacy, growth, size) = _countries[item.dataIndex];
        return [
          '$literacy',
          'Literacy rate : $literacy%',
          'GDP growth rate : $growth',
          'Population : ${size}B',
        ];
      },
    ),
  ],
  scales: [
    // NumericAxis(minimum: 60, maximum: 100, title: 'Literacy rate')
    sfNumericXAxis(min: 60, max: 100, title: 'Literacy rate'),
    sfValueAxis(title: 'GDP growth rate'),
  ],
);

class const SfDefaultBubble({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of the literacy and growth of countries',
    ),
  );
}
// #enddocregion sf-default-bubble

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfDefaultBubble(),
        ),
      ),
    ),
  );
}
