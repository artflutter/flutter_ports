// Original code, not ported from Chart.js: the list of the radar samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_basic.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_curve.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_fill.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_grid.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_labels.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_points.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_range.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_spokes.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_ticks.dart';
import 'package:chartjs_ergonomics/samples/radar/radar_two.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the radar samples, an asset folder of `pubspec.yaml`.
const String radarFolder = 'lib/samples/radar';

/// The radar samples, in the order of the page.
final List<Sample> radarSamples = [
  const Sample(
    file: 'radar_basic',
    title: 'Minimal radar chart',
    note: 'A RadarDataset with a value for each label.',
    child: _Square(radarBasic),
  ),
  const Sample(
    file: 'radar_two',
    title: 'Two datasets',
    note: 'Each dataset is one shape and one legend item.',
    child: _Square(radarTwo),
  ),
  const Sample(
    file: 'radar_fill',
    title: 'Filled shape',
    note: 'fill: .toOrigin fills the shape with backgroundColor.',
    child: _Square(radarFill),
  ),
  const Sample(
    file: 'radar_points',
    title: 'Point style',
    note: 'The point parameters set the marker at each value.',
    child: _Square(radarPoints),
  ),
  const Sample(
    file: 'radar_curve',
    title: 'Curved shape',
    note: 'tension above 0 draws a curve through the points.',
    child: _Square(radarCurve),
  ),
  const Sample(
    file: 'radar_range',
    title: 'Scale range',
    note: 'RadialLinearAxis sets the range of the values.',
    child: _Square(radarRange),
  ),
  const Sample(
    file: 'radar_grid',
    title: 'Round grid',
    note: 'AxisGrid(circular: true) draws circles in place of polygons.',
    child: _Square(radarGrid),
  ),
  const Sample(
    file: 'radar_spokes',
    title: 'No spokes',
    note: 'angleLinesDisplay: false hides the lines to the labels.',
    child: _Square(radarSpokes),
  ),
  const Sample(
    file: 'radar_labels',
    title: 'Label style',
    note:
        'pointLabelsColor and pointLabelsFont style the names around the '
        'chart.',
    child: _Square(radarLabels),
  ),
  const Sample(
    file: 'radar_ticks',
    title: 'Hidden ticks',
    note: 'AxisTicks(display: false) hides the numbers on the scale.',
    child: _Square(radarTicks),
  ),
];

/// A radar chart is as high as it is wide: a box of 360 px keeps it in
/// view.
class const _Square(final ChartConfig config) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(width: 360, child: ChartView(config: config)),
  );
}
