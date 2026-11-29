// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Line Column".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-mixed-line-column
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<num> _blog = [
  440,
  505,
  414,
  671,
  227,
  413,
  201,
  352,
  752,
  320,
  257,
  160,
];
const List<num> _social = [23, 42, 35, 27, 43, 22, 17, 31, 22, 22, 12, 16];

// yaxis: [{title: 'Website Blog'}, {opposite: true, title: 'Social Media'}]
final LinearAxis _blogAxis = apexJsValueAxis(title: 'Website Blog');
final LinearAxis _socialAxis = apexJsValueAxis(
  title: 'Social Media',
  position: .right,
  grid: false,
);

final ChartConfig _config = ChartConfig(
  labels: [
    for (var day = 1; day <= 12; day++) '${'$day'.padLeft(2, '0')} Jan 2001',
  ],
  datasets: [
    // type: 'column'. The first dataset gives the type of the chart: bar.
    BarDataset(
      label: 'Website Blog',
      data: const .values(_blog),
      yAxis: _blogAxis,
      backgroundColor: apexJsSeries(Apex.blue),
      hoverBackgroundColor: apexJsLighten(Apex.blue),
      categoryPercentage: 0.7,
      barPercentage: 1,
    ),
    // type: 'line', stroke.width: 4.
    LineDataset(
      label: 'Social Media',
      data: const .values(_social),
      yAxis: _socialAxis,
      borderColor: apexJsSeries(Apex.green),
      backgroundColor: const .constant(.solid(Apex.green)),
      borderWidth: 4,
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: [
    apexHover,
    // dataLabels: {enabled: true, enabledOnSeries: [1]}
    apexJsLineLabelsOn({1}),
    apexTooltipLook,
  ],
  pluginOptions: [
    apexJsTitle('Traffic Sources'),
    apexJsLegend(),
    apexTooltip(),
  ],
  scales: [apexJsCategoryAxis(), _blogAxis, _socialAxis],
);

class const ApexJsMixedLineColumn({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel:
          'Column chart of the blog visits and line of the social media visits',
    ),
  );
}
// #enddocregion apexjs-mixed-line-column

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsMixedLineColumn(),
        ),
      ),
    ),
  );
}
