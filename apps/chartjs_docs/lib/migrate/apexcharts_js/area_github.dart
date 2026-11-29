// Original code, not ported from Chart.js: a replica of the ApexCharts.js demo "Github Style".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion apexjs-area-github
import 'dart:math' as math;

import 'package:chartjs_docs/migrate/apexcharts/apex_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/apexjs_kit.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/github_data.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// chart.background of both charts.
const _background = Color(0xFFF6F8FA);

final List<DataPoint> _points = [
  for (final (ms, commits) in githubCommits)
    DataPoint.time(DateTime.fromMillisecondsSinceEpoch(ms), commits),
];

/// An area of `stroke: {width: 0, curve: 'monotoneCubic'}` and
/// `fill: {type: 'solid', opacity: 1}`.
LineDataset _area(Color color) => LineDataset(
  label: 'commits',
  data: .points(_points),
  fill: .toStart,
  backgroundColor: .constant(.solid(color)),
  borderColor: .constant(.solid(color)),
  borderWidth: 0,
  cubicInterpolationMode: const MonotoneCubicInterpolationMode(),
  pointRadius: const .constant(0),
  pointHoverRadius: const .constant(0),
);

/// The time axis of `xaxis: {type: 'datetime'}`, from [min] to [max].
TimeAxis _timeAxis({DateTime? min, DateTime? max}) => TimeAxis(
  .x,
  min: min,
  max: max,
  tooltipFormat: 'dd MMM',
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
    autoSkipPadding: 24,
  ),
  border: const AxisBorder(color: .solid(apexJsGrid)),
);

/// The chart `chartyear`: the weeks of the selection of the brush.
ChartConfig _monthsConfig(DateTime min, DateTime max) => ChartConfig(
  datasets: [_area(const Color(0xFFFF7F00))],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 4, 10, 0),
  interaction: const ChartInteraction(
    mode: IndexInteractionMode(),
    intersect: false,
  ),
  animation: apexAnimation,
  plugins: [apexHover, apexTooltipLook],
  pluginOptions: [const LegendOptions(display: false), apexTooltip()],
  scales: [
    _timeAxis(min: min, max: max),
    // yaxis: {forceNiceScale: true}
    apexJsValueAxis(min: 0),
  ],
);

/// The brush: the selection of the lower chart.
final class _Brush() {
  DateTime min = DateTime(2016, 2, 15);
  DateTime max = DateTime(2017, 2, 14);
}

/// The selection rectangle of the brush: `#24292e` at 0.1 alpha with a
/// dashed border, over the chart area of the lower chart.
Plugin<Object?> _brushLook(_Brush brush) => Plugin(
  id: 'githubBrush',
  afterDatasetsDraw: (chart, args, options) {
    final c = chart as Chart;
    final area = c.chartArea!;
    final x = c.scales['x']!;
    final left = x.getPixelForValue(brush.min.millisecondsSinceEpoch * 1.0);
    final right = x.getPixelForValue(brush.max.millisecondsSinceEpoch * 1.0);
    c.ctx!
      ..save()
      ..fillStyle = const Color(0x1A24292E)
      ..fillRect(left, area.top, right - left, area.height)
      ..strokeStyle = const Color(0x6624292E)
      ..lineWidth = 1
      ..setLineDash(const [3, 3])
      ..strokeRect(left, area.top, right - left, area.height)
      ..restore();
  },
);

/// The chart of the years, with the brush: `chart.brush` with the target
/// `chartyear`, and `chart.selection` from 15 Feb 2016 to 14 Feb 2017.
ChartConfig _yearsConfig(Plugin<Object?> brush) => ChartConfig(
  datasets: [_area(const Color(0xFF7BD39A))],
  maintainAspectRatio: false,
  padding: const EdgeInsets.fromLTRB(4, 4, 10, 0),
  // The brush chart has no tooltip and no hover.
  events: const [],
  animation: apexAnimation,
  plugins: [brush],
  pluginOptions: const [
    LegendOptions(display: false),
    TooltipOptions(enabled: false),
  ],
  scales: [_timeAxis(), apexJsValueAxis(min: 0)],
);

class const ApexJsAreaGithub({super.key}) extends StatefulWidget {
  @override
  State<ApexJsAreaGithub> createState() => _ApexJsAreaGithubState();
}

class _ApexJsAreaGithubState() extends State<ApexJsAreaGithub> {
  final _Brush _brush = _Brush();
  late final ChartConfig _years = _yearsConfig(_brushLook(_brush));
  Chart? _yearsChart;

  /// The time of the pointer at the start of a drag: [_grab] to move the
  /// brush, or [_anchor], the fixed edge of a new selection.
  double? _grab;
  double? _anchor;

  /// getSeriesTotalXRange: the commits in the selection.
  int get _commits => [
    for (final (ms, commits) in githubCommits)
      if (ms >= _brush.min.millisecondsSinceEpoch &&
          ms <= _brush.max.millisecondsSinceEpoch)
        commits,
  ].fold(0, (sum, commits) => sum + commits);

  double? _timeAt(double pixel) =>
      _yearsChart?.scales['x']?.getValueForPixel(pixel);

  void _start(DragStartDetails details) {
    final t = _timeAt(details.localPosition.dx);
    if (t == null) return;
    final inside =
        t >= _brush.min.millisecondsSinceEpoch &&
        t <= _brush.max.millisecondsSinceEpoch;
    // A drag inside the selection moves it, and a drag outside draws a new
    // selection from the press.
    _grab = inside ? t : null;
    _anchor = inside ? null : t;
  }

  void _update(DragUpdateDetails details) {
    final t = _timeAt(details.localPosition.dx);
    if (t == null) return;
    setState(() {
      if (_grab case final grab?) {
        final shift = Duration(milliseconds: (t - grab).round());
        _brush
          ..min = _brush.min.add(shift)
          ..max = _brush.max.add(shift);
        _grab = t;
      } else if (_anchor case final anchor? when t != anchor) {
        _brush
          ..min = DateTime.fromMillisecondsSinceEpoch(
            math.min(anchor, t).round(),
          )
          ..max = DateTime.fromMillisecondsSinceEpoch(
            math.max(anchor, t).round(),
          );
      }
    });
    _yearsChart?.render();
  }

  @override
  Widget build(BuildContext context) => Container(
    // #wrapper: white, a border of #ddd, 20 px on the top.
    padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFDDDDDD)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A000000),
          offset: Offset(0, 22),
          blurRadius: 35,
          spreadRadius: -16,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: _background,
          child: SizedBox(
            height: 180,
            child: ChartView(
              config: _monthsConfig(_brush.min, _brush.max),
              semanticLabel: 'Area chart of the commits of the selected weeks',
            ),
          ),
        ),
        // .github-style: the image of the user, the name and the commits.
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 0, 10),
          child: Row(
            spacing: 10,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE1E4E8),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const Icon(Icons.person, color: Color(0xFF959DA5)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'coder',
                    style: TextStyle(fontSize: 18, color: Color(0xFF0366D6)),
                  ),
                  Text(
                    '$_commits commits',
                    key: const ValueKey('apexjs-area-github.commits'),
                    style: const TextStyle(color: Color(0xFF777777)),
                  ),
                ],
              ),
            ],
          ),
        ),
        ColoredBox(
          color: _background,
          child: SizedBox(
            height: 150,
            child: GestureDetector(
              // The start of a drag is the press, not the point where the
              // drag wins.
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: _start,
              onHorizontalDragUpdate: _update,
              child: ChartView(
                config: _years,
                onChartCreated: (chart) => _yearsChart = chart,
                semanticLabel: 'Area chart of all commits, with a selection',
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
// #enddocregion apexjs-area-github

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ApexJsAreaGithub(),
        ),
      ),
    ),
  );
}
