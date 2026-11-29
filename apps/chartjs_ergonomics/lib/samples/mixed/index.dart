// Original code, not ported from Chart.js: the list of the mixed samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_area.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_basic.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_colors.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_order.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_stacked.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_tooltip.dart';
import 'package:chartjs_ergonomics/samples/mixed/mixed_two_axes.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the mixed samples, an asset folder of `pubspec.yaml`.
const String mixedFolder = 'lib/samples/mixed';

/// The mixed chart samples, in the order of the page.
final List<Sample> mixedSamples = [
  const Sample(
    file: 'mixed_basic',
    title: 'Bars and a line',
    note:
        'The class of each dataset gives its type. The first dataset gives '
        'the chart type.',
    child: ChartView(config: mixedBasic),
  ),
  const Sample(
    file: 'mixed_order',
    title: 'Line on top',
    note: 'order is a weight: a lower order draws later, on top.',
    child: ChartView(config: mixedOrder),
  ),
  const Sample(
    file: 'mixed_colors',
    title: 'Colors of each type',
    note: 'Each dataset takes the color parameters of its own class.',
    child: ChartView(config: mixedColors),
  ),
  const Sample(
    file: 'mixed_area',
    title: 'Bars and an area',
    note: 'A LineDataset with a fill is an area.',
    child: ChartView(config: mixedArea),
  ),
  const Sample(
    file: 'mixed_two_axes',
    title: 'A second y axis',
    note:
        'yAxis names the axis of a dataset. position: .right puts it on the '
        'right.',
    child: ChartView(config: mixedTwoAxes),
  ),
  const Sample(
    file: 'mixed_stacked',
    title: 'Stacked bars and a line',
    note: 'stack gives the bars one stack. The line has its own stack.',
    child: ChartView(config: mixedStacked),
  ),
  const Sample(
    file: 'mixed_tooltip',
    title: 'One tooltip for both',
    note: 'The index mode shows the bar and the line of a month together.',
    child: ChartView(config: mixedTooltip),
  ),
];
