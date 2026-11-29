// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Area Chart - Datetime X-Axis".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-datetime
import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts/area_datetime_data.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

double _ms(String text) =>
    DateTime.parse(text).millisecondsSinceEpoch.toDouble();

// annotations.yaxis and annotations.xaxis.
final Plugin<Object?> _annotations = apexAnnotations(const [
  (axis: 'y', value: 30, text: 'Support', background: Apex.green),
  // 14 Nov 2012.
  (axis: 'x', value: 1352847600000, text: 'Rally', background: Apex.purple),
]);

ChartConfig _config(ApexZoom zoom) => ChartConfig(
  datasets: [
    LineDataset(
      // A series with no name: ApexCharts.js calls it series-1.
      label: 'series-1',
      data: .points([
        for (final (ms, value) in stockAbc)
          DataPoint.time(DateTime.fromMillisecondsSinceEpoch(ms), value),
      ]),
      // fill: {type: 'gradient', gradient: {shadeIntensity: 1,
      // opacityFrom: 0.7, opacityTo: 0.9}}
      fill: .toStart,
      backgroundColor: apexAreaFill(Apex.blue, from: 0.7, to: 0.9, shade: 1),
      borderColor: const .constant(.solid(Apex.blue)),
      borderWidth: 4,
      // markers: {size: 0}
      pointRadius: const .constant(0),
      pointHoverRadius: const .constant(0),
    ),
  ],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 36, 10, 0),
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: apexZoomPlugins([_annotations, apexHover, apexTooltipLook]),
  pluginOptions: [
    const LegendOptions(display: false),
    apexTooltip(),
    zoom.options,
  ],
  scales: [
    // xaxis: {type: 'datetime', min: 01 Mar 2012, tickAmount: 6}, and
    // tooltip.x.format: 'dd MMM yyyy'.
    TimeAxis(
      .x,
      min: DateTime(2012, 3),
      minUnit: TimeUnit.day,
      tooltipFormat: 'dd MMM yyyy',
      displayFormats: const TimeDisplayFormats(
        day: 'dd MMM',
        month: "MMM ''yy",
        year: 'yyyy',
      ),
      grid: const AxisGrid(
        color: .constant(.solid(apexJsGrid)),
        drawOnChartArea: false,
        tickLength: 6,
      ),
      ticks: const AxisTicks(
        color: .constant(.solid(Apex.text)),
        font: .constant(TextStyle(fontSize: 12)),
        padding: 4,
        maxRotation: 0,
        maxTicksLimit: 7,
      ),
      border: const AxisBorder(color: .solid(apexJsGrid)),
    ),
    // zoom.autoScaleYaxis: Chart.js fits the y axis to the points in view.
    apexJsValueAxis(),
  ],
);

/// The buttons of the page: each one zooms the x axis to a range.
const List<(String, String, String)> _ranges = [
  ('1M', '2013-01-28', '2013-02-27'),
  ('6M', '2012-09-27', '2013-02-27'),
  ('1Y', '2012-02-27', '2013-02-27'),
  ('YTD', '2013-01-01', '2013-02-27'),
  ('ALL', '2012-01-23', '2013-02-27'),
];

class const ApexJsAreaDatetime({super.key}) extends StatefulWidget {
  @override
  State<ApexJsAreaDatetime> createState() => _ApexJsAreaDatetimeState();
}

class _ApexJsAreaDatetimeState() extends State<ApexJsAreaDatetime> {
  final ApexZoom _zoom = ApexZoom();
  // The button with the class `active` at the start.
  String _active = '1Y';

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // .toolbar {margin-left: 45px}
      Padding(
        padding: const EdgeInsets.only(left: 45),
        child: Wrap(
          spacing: 4,
          children: [
            for (final (id, from, to) in _ranges)
              _RangeButton(
                key: ValueKey('apexjs-area-datetime.$id'),
                label: id,
                active: _active == id,
                onTap: () {
                  setState(() => _active = id);
                  _zoom.zoomTo(_ms(from), _ms(to));
                },
              ),
          ],
        ),
      ),
      ApexZoomChart(
        config: _config,
        zoom: _zoom,
        height: 350,
        semanticLabel: 'Area chart of a price over one year',
      ),
    ],
  );
}

/// A `button` of the page: white with a gray border, 2 px at the bottom,
/// or blue with white text when it is active.
class const _RangeButton({
  required final String label,
  required final bool active,
  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    child: GestureDetector(
      onTap: onTap,
      // The second pixel of the bottom border: an outer box of its color.
      child: Container(
        padding: const EdgeInsets.only(bottom: 1),
        decoration: BoxDecoration(
          color: active ? Colors.blue : const Color(0xFFDDDDDD),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 4),
          decoration: BoxDecoration(
            color: active ? Apex.blue : Colors.white,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(
              color: active ? Colors.blue : const Color(0xFFE7E7E7),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: active ? Colors.white : const Color(0xFF222222),
            ),
          ),
        ),
      ),
    ),
  );
}
// #enddocregion apexjs-area-datetime

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaDatetime(),
        ),
      ),
    ),
  );
}
