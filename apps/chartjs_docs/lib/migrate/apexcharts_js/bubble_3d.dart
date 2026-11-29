// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "3D Bubble Chart".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-bubble-3d
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// generateData of the demo: [day, y, z] from 11 Feb 2017, with the seeded
// Math.random of the demo page (seed 42).
const List<List<(int, int)>> _series = [
  [
    (10, 46),
    (47, 31),
    (29, 26),
    (59, 46),
    (37, 30),
    (15, 64),
    (55, 42),
    (22, 30),
    (19, 34),
    (15, 64),
    (37, 66),
    (47, 19),
    (37, 22),
    (53, 43),
    (34, 42),
    (21, 15),
    (11, 75),
    (56, 62),
    (39, 61),
    (41, 35),
  ],
  [
    (29, 31),
    (27, 54),
    (28, 18),
    (36, 24),
    (33, 35),
    (19, 18),
    (60, 48),
    (14, 75),
    (32, 57),
    (19, 48),
    (60, 26),
    (44, 39),
    (32, 60),
    (19, 64),
    (51, 20),
    (11, 23),
    (42, 38),
    (22, 45),
    (36, 21),
    (60, 36),
  ],
  [
    (49, 31),
    (43, 70),
    (33, 41),
    (56, 43),
    (59, 34),
    (50, 67),
    (47, 49),
    (52, 47),
    (25, 35),
    (25, 42),
    (38, 54),
    (13, 44),
    (33, 15),
    (45, 38),
    (32, 72),
    (16, 41),
    (24, 40),
    (22, 37),
    (46, 72),
    (10, 44),
  ],
  [
    (51, 47),
    (16, 39),
    (16, 64),
    (29, 19),
    (40, 35),
    (22, 38),
    (26, 52),
    (20, 32),
    (60, 26),
    (43, 46),
    (50, 22),
    (28, 28),
    (25, 25),
    (58, 59),
    (40, 46),
    (34, 37),
    (24, 38),
    (30, 41),
    (26, 36),
    (15, 59),
  ],
];

/// theme: {palette: 'palette2'}
const List<Color> _palette = [
  Color(0xFF3F51B5),
  Color(0xFF03A9F4),
  Color(0xFF4CAF50),
  Color(0xFFF9CE1D),
];

/// The radius of z: z * gridHeight / (16 * zRange), with a plot of about
/// 260 px.
final double _radiusPerZ = () {
  final zs = [
    for (final s in _series)
      for (final (_, z) in s) z,
  ];
  return 260 / (16 * (zs.reduce(math.max) - zs.reduce(math.min)));
}();

/// fill: {type: 'gradient'} with the bubble defaults (shade: 'light',
/// inverse: true, shadeIntensity: 0.55, opacityFrom: 0.4, opacityTo: 0.8):
/// a vertical gradient over each bubble, light on the top.
ChartValue<ChartPaint> _gradient(int series, Color color) =>
    .resolver((context) {
      final index = context.dataIndex;
      final x = context.chart.scales['x'];
      final y = context.chart.scales['y'];
      if (index == null || x == null || y == null) {
        return ChartPaint.solid(color.withValues(alpha: 0.8));
      }
      final (value, z) = _series[series][index];
      final day = DateTime(2017, 2, 11 + index).millisecondsSinceEpoch;
      final cx = x.getPixelForValue(day.toDouble());
      final cy = y.getPixelForValue(value.toDouble());
      final r = z * _radiusPerZ;
      return ChartGradient.linear(Offset(cx, cy - r), Offset(cx, cy + r), [
        Color.lerp(color, Colors.white, 0.55)!.withValues(alpha: 0.4),
        color.withValues(alpha: 0.8),
      ]);
    });

BubbleDataset _bubbles(int series) => BubbleDataset(
  label: 'Product${series + 1}',
  data: [
    for (final (i, (y, z)) in _series[series].indexed)
      DataPoint.bubble(
        DateTime(2017, 2, 11 + i).millisecondsSinceEpoch,
        y,
        z * _radiusPerZ,
      ),
  ],
  backgroundColor: _gradient(series, _palette[series]),
  hoverBackgroundColor: _gradient(series, _palette[series]),
  borderColor: const .constant(.solid(Colors.white)),
  borderWidth: 1,
  hoverRadius: 0,
  // The legend and the tooltip take this color.
  hoverBorderColor: .constant(.solid(_palette[series])),
);

/// The legend items: the palette color of each series.
List<LegendItem> _legendItems(Chart chart) => [
  for (var i = 0; i < _series.length; i++)
    LegendItem(
      text: ['Product${i + 1}'],
      fillStyle: .solid(_palette[i]),
      strokeStyle: .solid(_palette[i]),
      datasetIndex: i,
      hidden: !chart.isDatasetVisible(i),
      pointStyle: const CirclePointStyle(),
    ),
];

final ChartConfig _config = ChartConfig(
  datasets: [for (var i = 0; i < _series.length; i++) _bubbles(i)],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
  interaction: const ChartInteraction(
    mode: NearestInteractionMode(),
    intersect: true,
  ),
  animation: apexAnimation,
  plugins: [apexTooltipLook],
  pluginOptions: [
    apexJsTitle('3D Bubble Chart'),
    // The legend marker of a series: its palette color.
    const LegendOptions(
      position: ChartPosition.bottom,
      labels: LegendLabelOptions(
        boxWidth: 8,
        boxHeight: 8,
        usePointStyle: true,
        color: .solid(Apex.text),
        font: TextStyle(fontSize: 12),
        padding: 8,
        generateLabels: _legendItems,
      ),
    ),
    apexJsBarTooltip().merge(
      TooltipOptions(
        callbacks: TooltipCallbacks(
          label: (tooltip, item) {
            final (y, z) = _series[item.datasetIndex][item.dataIndex];
            return ['${item.datasetLabel}: $y', 'Size: $z'];
          },
        ),
      ),
    ),
  ],
  scales: [
    // xaxis: {type: 'datetime', tickAmount: 12, labels: {rotate: 0}}
    const TimeAxis(
      .x,
      unit: .day,
      tooltipFormat: 'dd MMM',
      displayFormats: TimeDisplayFormats(day: 'dd MMM'),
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
      ),
      border: AxisBorder(color: .solid(apexJsGrid)),
    ),
    apexJsValueAxis(max: 70),
  ],
);

class const ApexJsBubble3d({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Bubble chart of four products with shaded bubbles',
    ),
  );
}
// #enddocregion apexjs-bubble-3d

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsBubble3d(),
        ),
      ),
    ),
  );
}
