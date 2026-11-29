// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Simple Bubble Chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-bubble-simple
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// generateData of the demo: [x, y, z] with the seeded Math.random of the
// demo page (seed 42).
const List<List<(int, int, int)>> _series = [
  [
    (1, 36, 59),
    (198, 29, 26),
    (732, 36, 47),
    (193, 15, 64),
    (676, 33, 29),
    (186, 19, 34),
    (78, 51, 47),
    (634, 47, 19),
    (405, 16, 67),
    (349, 34, 42),
    (176, 10, 16),
    (746, 56, 62),
    (429, 49, 53),
    (259, 29, 31),
    (264, 42, 37),
    (40, 36, 24),
    (341, 26, 26),
    (49, 60, 48),
    (67, 60, 41),
    (527, 19, 48),
  ],
  [
    (747, 19, 56),
    (300, 32, 60),
    (134, 51, 64),
    (74, 11, 23),
    (479, 29, 30),
    (381, 36, 21),
    (738, 27, 61),
    (200, 43, 70),
    (350, 32, 71),
    (351, 59, 34),
    (596, 54, 60),
    (419, 52, 47),
    (231, 27, 33),
    (335, 38, 54),
    (48, 34, 42),
    (8, 45, 38),
    (336, 57, 22),
    (322, 24, 40),
    (183, 28, 58),
    (702, 10, 44),
  ],
  [
    (617, 37, 22),
    (301, 16, 64),
    (294, 13, 51),
    (253, 22, 38),
    (236, 41, 27),
    (214, 60, 26),
    (497, 36, 62),
    (96, 28, 28),
    (225, 18, 73),
    (545, 40, 46),
    (367, 28, 32),
    (293, 30, 41),
    (242, 27, 21),
    (547, 30, 15),
    (264, 37, 26),
    (653, 56, 73),
    (596, 21, 46),
    (148, 54, 64),
    (739, 27, 53),
    (506, 55, 22),
  ],
  [
    (511, 60, 74),
    (98, 28, 17),
    (408, 18, 45),
    (118, 50, 30),
    (163, 27, 60),
    (311, 58, 50),
    (339, 42, 72),
    (370, 33, 20),
    (565, 17, 49),
    (455, 27, 38),
    (167, 51, 44),
    (488, 35, 18),
    (473, 44, 24),
    (602, 20, 18),
    (345, 47, 73),
    (402, 12, 54),
    (286, 35, 37),
    (286, 53, 66),
    (686, 38, 18),
    (550, 23, 52),
  ],
];

/// The z range over all series: ApexCharts.js gives a bubble the radius
/// z * gridHeight / (16 * zRange). The plot of the demo is about 260 px
/// high.
final double _radiusPerZ = () {
  final zs = [
    for (final s in _series)
      for (final (_, _, z) in s) z,
  ];
  return 260 / (16 * (zs.reduce(math.max) - zs.reduce(math.min)));
}();

BubbleDataset _bubbles(
  String name,
  List<(int, int, int)> points,
  Color color,
) => BubbleDataset(
  label: name,
  data: [
    for (final (x, y, z) in points) DataPoint.bubble(x, y, z * _radiusPerZ),
  ],
  // fill: {opacity: 0.8}
  backgroundColor: .constant(.solid(color.withValues(alpha: 0.8))),
  borderColor: const .constant(.solid(Colors.white)),
  borderWidth: 1,
  hoverBackgroundColor: apexJsLighten(color, opacity: 0.8),
  hoverRadius: 0,
);

final ChartConfig _config = ChartConfig(
  datasets: [
    for (final (i, points) in _series.indexed)
      _bubbles('Bubble${i + 1}', points, apexJsPalette[i]),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
  interaction: const ChartInteraction(
    mode: NearestInteractionMode(),
    intersect: true,
  ),
  animation: apexAnimation,
  plugins: [apexTooltipLook],
  pluginOptions: [
    apexJsTitle('Simple Bubble Chart'),
    apexJsLegend(),
    // The tooltip of a bubble: the series and the value, then the size.
    apexJsBarTooltip().merge(
      TooltipOptions(
        callbacks: TooltipCallbacks(
          label: (tooltip, item) {
            final (_, y, z) = _series[item.datasetIndex][item.dataIndex];
            return ['${item.datasetLabel}: $y', 'Size: $z'];
          },
        ),
      ),
    ),
  ],
  scales: [
    // xaxis: {tickAmount: 12}: at most 13 labels.
    const LinearAxis(
      .x,
      grid: AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: AxisTicks(
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 12)),
        padding: 4,
        maxRotation: 0,
        maxTicksLimit: 13,
        callback: apexNumberTick,
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    // yaxis: {max: 70}
    apexJsValueAxis(max: 70),
  ],
);

class const ApexJsBubbleSimple({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of four series of random bubbles',
    ),
  );
}
// #enddocregion apexjs-bubble-simple

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsBubbleSimple(),
        ),
      ),
    ),
  );
}
