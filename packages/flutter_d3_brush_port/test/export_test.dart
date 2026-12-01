// Ported from d3-brush v3.0.0 test/export-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:test/test.dart';

void main() {
  test('brush methods', () {
    expect(brush().mode, BrushMode.xy);
    expect(brushX().mode, BrushMode.x);
    expect(brushY().mode, BrushMode.y);
    expect(brushSelection(brush()), isNull);
  });
}
