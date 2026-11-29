// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Area with Negative Values".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-negative
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<num> _values = [0, -41, 35, -51, 0, 62, -69, 32, -32, 54, 16, -50];

// plotOptions.line.colors: colorAboveThreshold and colorBelowThreshold.
const _above = Color(0xFF0088EE);
const _below = Color(0xFFFF0000);

final ChartConfig _config = ChartConfig(
  // xaxis.categories
  labels: const [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ],
  datasets: [
    LineDataset(
      // A series with no name: ApexCharts.js calls it series-1.
      label: 'series-1',
      data: const .values(_values),
      // threshold: 0: the area fills to 0, blue above it and red below it,
      // at the opacity of the top of the default gradient.
      fill: FillTarget.toOrigin.split(
        above: .solid(_above.withValues(alpha: 0.65)),
        below: .solid(_below.withValues(alpha: 0.65)),
      ),
      backgroundColor: const .constant(.solid(_above)),
      // stroke: {width: 0}
      borderWidth: 0,
      borderColor: const .constant(.solid(_above)),
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
  // One series: no legend.
  pluginOptions: [
    apexJsTitle('Negative color for values less than 0'),
    const LegendOptions(display: false),
    apexTooltip(),
  ],
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: [apexHover, apexTooltipLook],
  scales: [apexJsCategoryAxis(), apexJsValueAxis()],
);

class const ApexJsAreaNegative({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 350,
    child: ChartView(
      config: _config,
      semanticLabel: 'Area chart of positive and negative values by month',
    ),
  );
}
// #enddocregion apexjs-area-negative

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaNegative(),
        ),
      ),
    ),
  );
}
