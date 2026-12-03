// Original code, not ported from d3-brush: selection bounds for the tests.

import 'package:flutter_d3_brush_port/d3_brush.dart';

/// The bounds of [selection]: x0, y0, x1 and y1 of a rectangle, v0 and v1 of
/// an interval, or null.
List<double>? coordinates(BrushSelection? selection) => switch (selection) {
  BrushSelection2D() => [
    selection.x0,
    selection.y0,
    selection.x1,
    selection.y1,
  ],
  BrushSelection1D() => [selection.v0, selection.v1],
  null => null,
};
