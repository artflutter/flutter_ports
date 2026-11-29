// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Irregular Timeseries".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-irregular
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

// The values of samples/assets/irregular-data-series.js that the demo
// takes: 12 of dataSeries[2], 18 of dataSeries[1] and 12 of dataSeries[0].
const List<num> _a = [
  50000000, 60379978, 40493749, 60785250, 67391904, 61576838, //
  61413854, 82177211, 103762210, 84381072, 54352310, 65531790,
];
const List<num> _b = [
  150000000, 160379978, 170493749, 160785250, 167391904, 161576838, //
  161413854, 152177211, 140762210, 144381072, 154352310, 165531790,
  175748881, 187064037, 197520685, 210176418, 196122924, 207337480,
];
const List<num> _c = [
  20000000, 10379978, 30493749, 10785250, 33901904, 11576838, //
  14413854, 15177211, 16622100, 17381072, 18802310, 15531790,
];

/// One day after each start: series A from 2 Jan 2014, B from 3 Jan and C
/// from 8 Jan.
List<DataPoint> _days(int firstDay, List<num> values) => [
  for (final (i, value) in values.indexed)
    DataPoint.time(DateTime(2014, 1, firstDay + i), value),
];

/// fill.gradient: {shadeIntensity: 1, opacityFrom: 0.45, opacityTo: 0.05,
/// stops: [20, 100]}: the color at 0.45 alpha from 20 % of the height, to
/// white at 0.05 alpha at the bottom.
ChartValue<ChartPaint> _fade(Color color) => .resolver((context) {
  final area = context.chart.chartArea;
  if (area == null) return ChartPaint.solid(color.withValues(alpha: 0.45));
  return ChartGradient.linear(
    Offset(0, area.top),
    Offset(0, area.bottom),
    [color.withValues(alpha: 0.45), Colors.white.withValues(alpha: 0.05)],
    stops: const [0.2, 1],
  );
});

LineDataset _area(String name, List<DataPoint> points, Color color) =>
    LineDataset(
      label: name,
      data: .points(points),
      fill: .toStart,
      backgroundColor: _fade(color),
      borderColor: .constant(.solid(color)),
      borderWidth: 4,
      // markers: {size: 0}
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    );

/// tooltip: {shared: true} with series of other dates: the nearest point in
/// x, and the point of each other series at the same date.
final class const _SameDateMode() extends InteractionMode {
  @override
  List<ActiveElement> itemsAt(
    covariant Chart chart,
    Object e,
    Object options, [
    bool? useFinalPosition,
  ]) {
    final nearest = const NearestInteractionMode().itemsAt(
      chart,
      e,
      options,
      useFinalPosition,
    );
    if (nearest.isEmpty) return nearest;
    final x = nearest.first.element!.x;
    return [
      for (final meta in chart.getSortedVisibleDatasetMetas())
        for (final (index, element) in meta.data.indexed)
          if ((element.x - x).abs() < 0.5)
            ActiveElement(
              datasetIndex: meta.index,
              index: index,
              element: element,
            ),
    ];
  }
}

final ChartConfig _config = ChartConfig(
  datasets: [
    _area('PRODUCT A', _days(2, _a), Apex.blue),
    _area('PRODUCT B', _days(3, _b), Apex.green),
    _area('PRODUCT C', _days(8, _c), Apex.yellow),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
  // title: {align: 'left', offsetX: 14}, and legend: {position: 'top',
  // horizontalAlign: 'right', offsetX: -10}.
  pluginOptions: [
    apexJsTitle('Irregular Data in Time Series'),
    apexJsLegend(position: .top, align: .end),
    // The tooltip of the kit has the index mode: this mode replaces it.
    apexTooltip(value: _millions)
        .merge(const TooltipOptions(mode: _SameDateMode())),
    // ApexCharts.js draws the areas under all lines.
    const FillerOptions(drawTime: .beforeDatasetsDraw),
  ],
  interaction: const ChartInteraction(
    mode: _SameDateMode(),
    intersect: false,
    axis: .x,
  ),
  animation: apexAnimation,
  plugins: [apexHover, apexTooltipLook],
  scales: [
    // xaxis: {type: 'datetime', tickAmount: 8, min: 01/01/2014,
    // max: 01/20/2014}, labels rotated by 15 degrees, as DD MMM YYYY.
    TimeAxis(
      .x,
      min: DateTime(2014),
      max: DateTime(2014, 1, 20),
      unit: .day,
      tooltipFormat: 'dd MMM',
      displayFormats: const TimeDisplayFormats(day: 'dd MMM yyyy'),
      grid: const AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: const AxisTicks(
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 12)),
        padding: 4,
        minRotation: 15,
        maxRotation: 15,
        maxTicksLimit: 9,
      ),
      border: const AxisBorder(color: .solid(apexJsGrid)),
    ),
    // yaxis.labels: the color #8e8da4 and the value in millions.
    const LinearAxis(
      .y,
      grid: AxisGrid(color: .constant(.solid(apexJsGrid)), drawTicks: false),
      ticks: AxisTicks(
        color: .constant(.solid(Color(0xFF8E8DA4))),
        font: .constant(TextStyle(fontSize: 11)),
        padding: 12,
        callback: _millionsTick,
      ),
      border: AxisBorder(display: false),
    ),
  ],
);

/// `(val / 1000000).toFixed(2)`, the formatter of the labels and of the
/// tooltip values.
String _millions(num value) => (value / 1000000).toStringAsFixed(2);

List<String>? _millionsTick(
  Scale scale,
  double value,
  int index,
  List<Tick> t,
) => [_millions(value)];

class const ApexJsAreaIrregular({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of three products on irregular days',
    ),
  );
}
// #enddocregion apexjs-area-irregular

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaIrregular(),
        ),
      ),
    ),
  );
}
