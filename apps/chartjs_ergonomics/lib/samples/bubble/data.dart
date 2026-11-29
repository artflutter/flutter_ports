// Original code, not ported from Chart.js: the data of the bubble samples.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
// x, y and the radius in pixels. DataPoint.bubble is not const: the
// lists and the configs of the bubble samples are final.
final cities = [
  DataPoint.bubble(20, 30, 15),
  DataPoint.bubble(40, 10, 10),
  DataPoint.bubble(30, 22, 8),
  DataPoint.bubble(12, 18, 12),
  DataPoint.bubble(48, 26, 6),
];
final towns = [
  DataPoint.bubble(15, 12, 7),
  DataPoint.bubble(35, 28, 11),
  DataPoint.bubble(25, 8, 5),
  DataPoint.bubble(45, 18, 9),
];

const teal = Color(0xFF4BC0C0);
const tealFill = Color(0x994BC0C0);
const red = Color(0xFFFF6384);
const redFill = Color(0x99FF6384);
const blue = Color(0xFF36A2EB);
const blueFill = Color(0x9936A2EB);
// #enddocregion sample
