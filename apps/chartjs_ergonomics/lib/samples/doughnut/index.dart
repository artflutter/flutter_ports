// Original code, not ported from Chart.js: the list of the doughnut samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_basic.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_border.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_colors.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_cutout.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_half.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_hover.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_legend.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_pie.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_radius.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_rings.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_rounded.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_spacing.dart';
import 'package:chartjs_ergonomics/samples/doughnut/doughnut_tooltip.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the doughnut samples, an asset folder of `pubspec.yaml`.
const String doughnutFolder = 'lib/samples/doughnut';

/// The doughnut and pie samples, in the order of the page.
final List<Sample> doughnutSamples = [
  const Sample(
    file: 'doughnut_basic',
    title: 'Minimal doughnut chart',
    note: 'A DoughnutDataset with the values in data and the names in labels.',
    child: _Square(doughnutBasic),
  ),
  const Sample(
    file: 'doughnut_pie',
    title: 'Pie chart',
    note: 'A PieDataset is a doughnut with no hole.',
    child: _Square(doughnutPie),
  ),
  const Sample(
    file: 'doughnut_colors',
    title: 'A color for each slice',
    note: 'ChartValue.indexed gives the colors by data index.',
    child: _Square(doughnutColors),
  ),
  const Sample(
    file: 'doughnut_cutout',
    title: 'Hole size',
    note: 'cutout takes a PercentRadius or a PixelRadius.',
    child: _Square(doughnutCutout),
  ),
  const Sample(
    file: 'doughnut_radius',
    title: 'Outer radius',
    note: 'radius makes the chart smaller than its area.',
    child: _Square(doughnutRadius),
  ),
  const Sample(
    file: 'doughnut_half',
    title: 'Half doughnut',
    note: 'rotation and circumference are in degrees from 12 o clock.',
    child: _Square(doughnutHalf),
  ),
  const Sample(
    file: 'doughnut_spacing',
    title: 'Gaps between the slices',
    note: 'spacing in pixels, with no border.',
    child: _Square(doughnutSpacing),
  ),
  const Sample(
    file: 'doughnut_rounded',
    title: 'Round corners',
    note: 'borderRadius rounds the corners of each slice.',
    child: _Square(doughnutRounded),
  ),
  const Sample(
    file: 'doughnut_border',
    title: 'Border inside the slice',
    note: 'borderAlign: .inner keeps the border in the slice.',
    child: _Square(doughnutBorder),
  ),
  const Sample(
    file: 'doughnut_hover',
    title: 'Hover offset',
    note: 'hoverOffset moves the hovered slice out.',
    child: _Square(doughnutHover),
  ),
  const Sample(
    file: 'doughnut_rings',
    title: 'Two rings',
    note: 'Each dataset is one ring. weight gives its share of the width.',
    child: _Square(doughnutRings),
  ),
  const Sample(
    file: 'doughnut_legend',
    title: 'Legend at the right',
    note: 'LegendOptions in pluginOptions moves the legend.',
    child: _Square(doughnutLegend),
  ),
  Sample(
    file: 'doughnut_tooltip',
    title: 'Tooltip text',
    note: 'A label callback writes the lines of the hovered slice.',
    child: _Square(doughnutTooltip),
  ),
];

/// A doughnut chart is as high as it is wide: a box of 360 px keeps it in
/// view.
class const _Square(final ChartConfig config) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(width: 360, child: ChartView(config: config)),
  );
}
