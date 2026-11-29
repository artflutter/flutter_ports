// Original code, not ported from Chart.js: a replica of the Syncfusion demo "Vertical gradient".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion sf-vertical-gradient
import 'dart:math' as math;

// The natural spline of the shadcn/ui replicas: SplineType.natural.
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_area_kit.dart';
import 'package:chartjs_docs/migrate/syncfusion/sf_bar_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _years = [
  '1997', '1998', '1999', '2000', '2001', '2002', '2003', '2004', //
];
const List<num> _country1 = [
  22.44,
  25.18,
  24.15,
  25.83,
  25.69,
  24.75,
  27.38,
  25.31,
];
const List<num> _country2 = [17.5, 21.5, 19.5, 22.5, 21.5, 20.5, 23.5, 19.5];

/// LinearGradient(begin: bottomCenter, end: topCenter) over the box of the
/// series: from the bottom of the plot (16) to the top value of [values].
ChartValue<ChartPaint> _gradient(
  List<num> values,
  List<Color> colors,
  List<double> stops,
) => .resolver((context) {
  final y = context.chart.scales['y'];
  if (y == null) return ChartPaint.solid(colors.first);
  return ChartGradient.linear(
    Offset(0, y.getPixelForValue(16)),
    Offset(0, y.getPixelForValue(values.reduce(math.max).toDouble())),
    colors,
    stops: stops,
  );
});

/// A `SplineAreaSeries` with a `gradient` and a `borderColor`: a border of
/// 2 px.
LineDataset _area(
  String name,
  List<num> values,
  Color border,
  ChartValue<ChartPaint> gradient, {
  int? order,
}) => LineDataset(
  label: name,
  // Syncfusion draws the second series over the first.
  order: order,
  data: .values(values),
  fill: .toStart,
  backgroundColor: gradient,
  borderColor: .constant(.solid(border)),
  borderWidth: 2,
  cubicInterpolationMode: const NaturalCurve(),
  pointRadius: const .constant(0),
  // The trackball marks the points of the hovered year.
  pointHoverRadius: const .constant(4),
  pointBackgroundColor: .constant(.solid(border)),
  pointHoverBackgroundColor: .constant(.solid(border)),
  pointHoverBorderColor: const .constant(.solid(Colors.white)),
  pointHoverBorderWidth: const .constant(1),
);

/// The line of the trackball at the hovered year.
final Plugin<Object?> _trackballLine = Plugin(
  id: 'sfTrackballLine',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final active = c.getActiveElements();
    if (active.isEmpty) return;
    final area = c.chartArea!;
    final x = active.first.element!.x;
    c.ctx!
      ..save()
      ..strokeStyle = Sf.text
      ..lineWidth = 1
      ..beginPath()
      ..moveTo(x, area.top)
      ..lineTo(x, area.bottom)
      ..stroke()
      ..restore();
  },
);

final ChartConfig _config = ChartConfig(
  labels: _years,
  datasets: [
    // Color.fromRGBO(269, 210, 255, 1) keeps the low 8 bits of 269: 13.
    _area(
      'Country 1',
      _country1,
      const Color.fromRGBO(0, 156, 144, 1),
      _gradient(
        _country1,
        const [
          Color.fromRGBO(13, 210, 255, 1),
          Color.fromRGBO(143, 236, 154, 1),
        ],
        const [0.2, 0.6],
      ),
    ),
    _area(
      'Country 2',
      _country2,
      const Color.fromRGBO(0, 63, 136, 1),
      _gradient(
        _country2,
        const [
          Color.fromRGBO(140, 108, 245, 1),
          Color.fromRGBO(125, 185, 253, 1),
        ],
        const [0.3, 0.7],
      ),
      order: -1,
    ),
  ],
  maintainAspectRatio: false,
  padding: sfPadding,
  // TrackballBehavior(activationMode: singleTap): all series at the year.
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  plugins: [sfTooltipLook, _trackballLine],
  pluginOptions: [
    const LegendOptions(display: false),
    sfTooltip(
      text: (item) => '${item.datasetLabel}: ${sfNumber(item.raw! as num)}%',
      mode: const IndexInteractionMode(),
    ).merge(
      const TooltipOptions(
        intersect: false,
        position: SfPointTipPositioner(),
        callbacks: TooltipCallbacks(labelColor: _border),
      ),
    ),
  ],
  scales: [
    // CategoryAxis(labelPlacement: onTicks, labelRotation: -45)
    const CategoryAxis(
      .x,
      offset: false,
      grid: AxisGrid(
        drawOnChartArea: false,
        color: .constant(.solid(Sf.axisLine)),
        tickLength: 5,
      ),
      ticks: AxisTicks(
        color: .constant(.solid(Sf.text)),
        font: .constant(sfLabelFont),
        padding: 5,
        minRotation: 45,
        maxRotation: 45,
        autoSkip: false,
      ),
      border: AxisBorder(color: ChartPaint.solid(Sf.axisLine)),
    ),
    // minimum: 16, maximum: 28, interval: 4, labelFormat: '{value}%', no
    // axis line, the tick marks of Syncfusion.
    sfValueAxis(
      min: 16,
      max: 28,
      stepSize: 4,
      ticks: true,
      callback: sfPercentTick,
    ),
  ],
);

// The marker of a row of the tooltip: the border color of the series.
TooltipLabelStyle _border(TooltipModel tooltip, TooltipItem item) =>
    TooltipLabelStyle(
      borderColor: const .solid(Colors.white),
      backgroundColor: .solid(
        item.datasetIndex == 0
            ? const Color.fromRGBO(0, 156, 144, 1)
            : const Color.fromRGBO(0, 63, 136, 1),
      ),
    );

class const SfVerticalGradient({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: ChartView(
      config: _config,
      semanticLabel:
          'Spline area chart of two countries with vertical gradients',
    ),
  );
}
// #enddocregion sf-vertical-gradient

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: SfVerticalGradient(),
        ),
      ),
    ),
  );
}
