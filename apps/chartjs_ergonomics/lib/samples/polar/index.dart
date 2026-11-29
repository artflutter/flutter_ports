// Original code, not ported from Chart.js: the list of the polar samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_angle.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_animation.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_basic.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_border.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_colors.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_flat.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_legend.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_scale.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_spacing.dart';
import 'package:chartjs_ergonomics/samples/polar/polar_spokes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the polar area samples, an asset folder of `pubspec.yaml`.
const String polarFolder = 'lib/samples/polar';

/// The polar area samples, in the order of the page.
final List<Sample> polarSamples = [
  const Sample(
    file: 'polar_basic',
    title: 'Minimal polar area chart',
    note: 'A PolarAreaDataset: each value sets the radius of one arc.',
    child: _Square(polarBasic),
  ),
  const Sample(
    file: 'polar_colors',
    title: 'A color for each arc',
    note: 'ChartValue.indexed gives the colors by data index.',
    child: _Square(polarColors),
  ),
  const Sample(
    file: 'polar_border',
    title: 'Wide borders',
    note: 'borderWidth with borderAlign: .inner keeps each border in its arc.',
    child: _Square(polarBorder),
  ),
  const Sample(
    file: 'polar_spacing',
    title: 'Gaps between the arcs',
    note: 'spacing in pixels.',
    child: _Square(polarSpacing),
  ),
  const Sample(
    file: 'polar_flat',
    title: 'Flat arcs',
    note: 'circular: false of the arc elements draws a straight outer edge.',
    child: _Square(polarFlat),
  ),
  const Sample(
    file: 'polar_scale',
    title: 'The radial scale',
    note: 'RadialLinearAxis sets the range and shows the labels at the arcs.',
    child: _Square(polarScale),
  ),
  const Sample(
    file: 'polar_spokes',
    title: 'Lines between the arcs',
    note: 'angleLinesDisplay shows a line at the start of each arc.',
    child: _Square(polarSpokes),
  ),
  const Sample(
    file: 'polar_angle',
    title: 'Start angle',
    note: 'startAngle of the axis turns the arcs and the grid, in degrees.',
    child: _Square(polarAngle),
  ),
  const Sample(
    file: 'polar_animation',
    title: 'Animation',
    note: 'animateScale: false keeps the size and only turns the arcs in.',
    child: _Square(polarAnimation),
  ),
  const Sample(
    file: 'polar_legend',
    title: 'Legend at the right',
    note: 'LegendOptions in pluginOptions moves the legend.',
    child: _Square(polarLegend),
  ),
];

/// A polar area chart is as high as it is wide: a box of 360 px keeps it
/// in view.
class const _Square(final ChartConfig config) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(width: 360, child: ChartView(config: config)),
  );
}
