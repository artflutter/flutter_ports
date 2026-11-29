// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Polar Area Monochrome".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-polar-monochrome
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _roses = ['Rose A', 'Rose B', 'Rose C', 'Rose D', 'Rose E'];

/// theme.monochrome: {shadeTo: 'light', shadeIntensity: 0.6}
final List<Color> _colors = apexJsMonochrome(_roses.length, intensity: 0.6);

final ChartConfig _config = ChartConfig(
  labels: _roses,
  datasets: [
    PolarAreaDataset(
      data: const [42, 47, 52, 58, 65],
      // fill: {opacity: 1}
      backgroundColor: apexJsSlices(_colors).fill,
      hoverBackgroundColor: apexJsSlices(_colors).hover,
      // stroke: {width: 1, colors: undefined}: the slice color.
      borderColor: apexJsSlices(_colors).fill,
      borderWidth: 1,
    ),
  ],
  maintainAspectRatio: false,
  pluginOptions: [
    // legend: {position: 'bottom'}
    apexJsPieLegend(narrow: true),
    apexJsPieTooltip(_colors),
  ],
  animation: apexAnimation,
  scales: const [
    // yaxis: {show: false}, rings and spokes of 0 px.
    RadialLinearAxis(
      grid: AxisGrid(display: false),
      ticks: AxisTicks(display: false),
    ),
  ],
);

class const ApexJsPolarMonochrome({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    // chart: {width: 380}
    child: SizedBox(
      width: 380,
      height: 400,
      child: ChartView(
        config: _config,
        semanticLabel: 'Polar area chart of five roses in shades of one blue',
      ),
    ),
  );
}
// #enddocregion apexjs-polar-monochrome

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsPolarMonochrome(),
        ),
      ),
    ),
  );
}
