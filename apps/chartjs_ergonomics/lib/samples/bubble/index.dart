// Original code, not ported from Chart.js: the list of the bubble samples.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_active_on_top.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_axes.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_basic.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_colors.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_elements.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_hover.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_indexed.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_radius.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_scriptable.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_style.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_tooltip.dart';
import 'package:chartjs_ergonomics/samples/bubble/bubble_two.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

/// The folder of the bubble samples, an asset folder of `pubspec.yaml`.
const String bubbleFolder = 'lib/samples/bubble';

/// The bubble samples, in the order of the page.
final List<Sample> bubbleSamples = [
  Sample(
    file: 'bubble_basic',
    title: 'Minimal bubble chart',
    note: 'A BubbleDataset of DataPoint.bubble(x, y, r) items.',
    child: ChartView(config: bubbleBasic),
  ),
  Sample(
    file: 'bubble_colors',
    title: 'Bubble colors',
    note: 'backgroundColor, borderColor and borderWidth of the dataset.',
    child: ChartView(config: bubbleColors),
  ),
  Sample(
    file: 'bubble_two',
    title: 'Two datasets',
    note: 'Each dataset is one color and one legend item.',
    child: ChartView(config: bubbleTwo),
  ),
  Sample(
    file: 'bubble_indexed',
    title: 'A color for each bubble',
    note: 'ChartValue.indexed gives the colors by data index.',
    child: ChartView(config: bubbleIndexed),
  ),
  Sample(
    file: 'bubble_scriptable',
    title: 'Color from a function',
    note: 'ChartValue.resolver reads the data item of each bubble.',
    child: ChartView(config: bubbleScriptable),
  ),
  Sample(
    file: 'bubble_radius',
    title: 'Fixed radius',
    note: 'radius applies to a DataPoint with no r.',
    child: ChartView(config: bubbleRadius),
  ),
  Sample(
    file: 'bubble_style',
    title: 'Bubble shape',
    note: 'pointStyle takes a PointStyle object.',
    child: ChartView(config: bubbleStyle),
  ),
  Sample(
    file: 'bubble_hover',
    title: 'Hover style',
    note:
        'hoverRadius adds pixels to the radius of a bubble under the pointer.',
    child: ChartView(config: bubbleHover),
  ),
  Sample(
    file: 'bubble_elements',
    title: 'Point element options',
    note: 'hitRadius and rotation are options of ChartElements(point: ...).',
    child: ChartView(config: bubbleElements),
  ),
  Sample(
    file: 'bubble_axes',
    title: 'Axis ranges and titles',
    note: 'A bubble chart has two linear axes.',
    child: ChartView(config: bubbleAxes),
  ),
  Sample(
    file: 'bubble_tooltip',
    title: 'Tooltip text',
    note: 'The raw item of a tooltip item is the DataPoint.',
    child: ChartView(config: bubbleTooltip),
  ),
  Sample(
    file: 'bubble_active_on_top',
    title: 'Active bubble in place',
    note: 'drawActiveElementsOnTop: false keeps the draw order on a hover.',
    child: ChartView(config: bubbleActiveOnTop),
  ),
];
