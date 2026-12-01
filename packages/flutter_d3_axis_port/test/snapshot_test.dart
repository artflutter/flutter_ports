// Ported from d3-axis v3.0.0 test/snapshot-test.js (ISC, Mike Bostock).

// Upstream snapshot expectations verify the exact computed domain path,
// tick positions, tick labels, inner/outer tick sizes, and spacing natively
// without jsdom (D3 ADR 0032).

import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_path_port/d3_path.dart';
import 'package:test/test.dart';

import 'snapshots.dart' as snapshots;

void main() {
  // DIVERGES(d3-axis): adapt-axis-dom-free-layout, asserts native layout fields
  // matching third_party/d3-axis/test/snapshots/*.html without jsdom.
  test('snapshot axisLeftScaleLinear', () {
    final layout = snapshots.axisLeftScaleLinear();
    expect(layout.orientation, AxisOrientation.left);
    expect(layout.direction, -1);
    expect(layout.offset, 0.5);
    expect(layout.range0, 0.5);
    expect(layout.range1, 1.5);
    expect(layout.tickSizeInner, 6);
    expect(layout.tickSizeOuter, 6);
    expect(layout.tickPadding, 3);
    expect(layout.spacing, 9);
    expect(layout.domainPath(), 'M-6,0.5H0.5V1.5H-6');

    final expectedPositions = <double>[
      0.5,
      0.6,
      0.7,
      0.8,
      0.9,
      1,
      1.1,
      1.2,
      1.3,
      1.4,
      1.5,
    ];
    final expectedLabels = <String>[
      '0.0',
      '0.1',
      '0.2',
      '0.3',
      '0.4',
      '0.5',
      '0.6',
      '0.7',
      '0.8',
      '0.9',
      '1.0',
    ];
    expect(layout.ticks, hasLength(11));
    for (var i = 0; i < 11; ++i) {
      expect(layout.ticks[i].position, closeTo(expectedPositions[i], 1e-12));
      expect(layout.ticks[i].label, expectedLabels[i]);
    }

    final p = path();
    layout.drawDomain(p);
    expect(p.toString(), 'M-6,0.5L0.5,0.5L0.5,1.5L-6,1.5');
  });

  test('snapshot axisLeftScaleLinearNonNumericRange', () {
    final layout = snapshots.axisLeftScaleLinearNonNumericRange();
    expect(layout.orientation, AxisOrientation.left);
    expect(layout.direction, -1);
    expect(layout.offset, 0.5);
    expect(layout.range0, 0.5);
    expect(layout.range1, 500.5);
    expect(layout.tickSizeInner, 6);
    expect(layout.tickSizeOuter, 6);
    expect(layout.tickPadding, 3);
    expect(layout.spacing, 9);
    expect(layout.domainPath(), 'M-6,0.5H0.5V500.5H-6');

    final expectedPositions = <double>[
      0.5,
      50.5,
      100.5,
      150.5,
      200.5,
      250.5,
      300.5,
      350.5,
      400.5,
      450.5,
      500.5,
    ];
    final expectedLabels = <String>[
      '0.0',
      '0.1',
      '0.2',
      '0.3',
      '0.4',
      '0.5',
      '0.6',
      '0.7',
      '0.8',
      '0.9',
      '1.0',
    ];
    expect(layout.ticks, hasLength(11));
    for (var i = 0; i < 11; ++i) {
      expect(layout.ticks[i].position, closeTo(expectedPositions[i], 1e-12));
      expect(layout.ticks[i].label, expectedLabels[i]);
    }
  });
}
