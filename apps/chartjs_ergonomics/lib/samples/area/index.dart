// Original code, not ported from Chart.js: the list of the area samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/area/area_between.dart';
import 'package:chartjs_ergonomics/samples/area/area_boundaries.dart';
import 'package:chartjs_ergonomics/samples/area/area_dataset.dart';
import 'package:chartjs_ergonomics/samples/area/area_draw_time.dart';
import 'package:chartjs_ergonomics/samples/area/area_gradient.dart';
import 'package:chartjs_ergonomics/samples/area/area_origin.dart';
import 'package:chartjs_ergonomics/samples/area/area_propagate.dart';
import 'package:chartjs_ergonomics/samples/area/area_radar.dart';
import 'package:chartjs_ergonomics/samples/area/area_smooth.dart';
import 'package:chartjs_ergonomics/samples/area/area_split.dart';
import 'package:chartjs_ergonomics/samples/area/area_stacked.dart';
import 'package:chartjs_ergonomics/samples/area/area_stepped.dart';
import 'package:chartjs_ergonomics/samples/area/area_value.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the area samples, an asset folder of `pubspec.yaml`.
const String areaFolder = 'lib/samples/area';

/// The area samples, in the order of the page. Each one shows one feature
/// of the option `fill` or of the filler plugin.
final List<Sample> areaSamples = [
  const Sample(
    file: 'area_origin',
    title: 'Area to the origin',
    note: 'fill: .toOrigin fills to 0. backgroundColor is the area color.',
    child: ChartView(config: areaOrigin),
  ),
  const Sample(
    file: 'area_boundaries',
    title: 'Area to the start and to the end',
    note: '.toStart fills to the bottom of the axis, .toEnd to its top.',
    child: ChartView(config: areaBoundaries),
  ),
  const Sample(
    file: 'area_value',
    title: 'Area to a value',
    note: '.toValue(60) fills to the line of that value.',
    child: ChartView(config: areaValue),
  ),
  Sample(
    file: 'area_split',
    title: 'Two colors above and below',
    note: 'split gives the target one color above it and one below it.',
    child: ChartView(config: areaSplit),
  ),
  const Sample(
    file: 'area_between',
    title: 'Area between two lines',
    note: '.toPrevious fills to the dataset before this one.',
    child: ChartView(config: areaBetween),
  ),
  const Sample(
    file: 'area_dataset',
    title: 'Area to a dataset by index',
    note: '.toDataset(0) fills to the dataset at index 0.',
    child: ChartView(config: areaDataset),
  ),
  const Sample(
    file: 'area_stacked',
    title: 'Stacked areas',
    note:
        'A stacked value axis, and .toStacked: each area fills to the stack '
        'below it.',
    child: ChartView(config: areaStacked),
  ),
  const Sample(
    file: 'area_smooth',
    title: 'Smooth area',
    note: 'The curve of the line is also the edge of the area.',
    child: ChartView(config: areaSmooth),
  ),
  const Sample(
    file: 'area_stepped',
    title: 'Stepped area',
    note: 'stepped: .middle steps halfway between two points.',
    child: ChartView(config: areaStepped),
  ),
  Sample(
    file: 'area_gradient',
    title: 'Gradient fill',
    note: 'A ChartGradient in a resolver, with the pixels of the chart area.',
    child: ChartView(config: areaGradient),
  ),
  const Sample(
    file: 'area_draw_time',
    title: 'Areas under all lines',
    note: 'FillerOptions(drawTime: ...) in pluginOptions.',
    child: ChartView(config: areaDrawTime),
  ),
  const Sample(
    file: 'area_propagate',
    title: 'Fill past a hidden target',
    note:
        'FillerOptions(propagate: true): tap Middle in the legend to show it.',
    child: ChartView(config: areaPropagate),
  ),
  const Sample(
    file: 'area_radar',
    title: 'Radar shape',
    note: '.shape fills the inside of the line of a radar dataset.',
    child: ChartView(config: areaRadar),
  ),
];
