// Original code, not ported from Chart.js: the data of the scatter samples.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// x and y of each point. DataPoint is not const: the lists and the configs
// of the scatter samples are final.
final heights = [
  DataPoint(150, 50),
  DataPoint(160, 58),
  DataPoint(165, 61),
  DataPoint(170, 72),
  DataPoint(175, 70),
  DataPoint(182, 80),
  DataPoint(190, 88),
];
final widths = [
  DataPoint(152, 62),
  DataPoint(158, 52),
  DataPoint(168, 66),
  DataPoint(172, 60),
  DataPoint(180, 74),
  DataPoint(186, 70),
];

const red = Color(0xFFFF6384);
const blue = Color(0xFF36A2EB);
const white = Color(0xFFFFFFFF);
// #enddocregion sample
