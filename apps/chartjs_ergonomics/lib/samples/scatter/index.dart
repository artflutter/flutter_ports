// Original code, not ported from Chart.js: the list of the scatter samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_axes.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_basic.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_colors.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_line.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_points.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_tooltip.dart';
import 'package:chartjs_ergonomics/samples/scatter/scatter_two.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the scatter samples, an asset folder of `pubspec.yaml`.
const String scatterFolder = 'lib/samples/scatter';

/// The scatter samples, in the order of the page.
final List<Sample> scatterSamples = [
  Sample(
    file: 'scatter_basic',
    title: 'Minimal scatter chart',
    note: 'A ScatterDataset of DataPoint(x, y) items on a linear x axis.',
    child: ChartView(config: scatterBasic),
  ),
  Sample(
    file: 'scatter_two',
    title: 'Two datasets',
    note: 'Each dataset is one color and one legend item.',
    child: ChartView(config: scatterTwo),
  ),
  Sample(
    file: 'scatter_points',
    title: 'Point style',
    note: 'The point parameters set the size, the shape and the border.',
    child: ChartView(config: scatterPoints),
  ),
  Sample(
    file: 'scatter_line',
    title: 'Line through the points',
    note: 'showLine: true draws a line between the points.',
    child: ChartView(config: scatterLine),
  ),
  Sample(
    file: 'scatter_axes',
    title: 'Axis ranges and titles',
    note: 'LinearAxis sets the range and the title of each axis.',
    child: ChartView(config: scatterAxes),
  ),
  Sample(
    file: 'scatter_colors',
    title: 'Color from a function',
    note: 'ChartValue.resolver reads the data index of each point.',
    child: ChartView(config: scatterColors),
  ),
  Sample(
    file: 'scatter_tooltip',
    title: 'Tooltip text',
    note: 'A label callback writes the x and the y of the point.',
    child: ChartView(config: scatterTooltip),
  ),
];
