// Ported from d3 v7.9.0 test/d3-test.js (ISC, Mike Bostock).

import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart' show Matrix4;
import 'package:flutter_d3_port/d3.dart' as d3;
import 'package:flutter_d3_port/flutter_d3_port.dart' as flutter_d3;
import 'package:test/test.dart';

// Note: upstream `test/docs-test.js` is `n/a: upstream docs site link check`.
// This test ports all 30 dependency checks from `test/d3-test.js` and verifies
// every module is exported and callable through both the pure Dart barrel
// (`package:flutter_d3_port/d3.dart`) and the Flutter barrel
// (`package:flutter_d3_port/flutter_d3_port.dart`) with zero ambiguous exports.

void main() {
  test('d3 exports everything from d3-array', () {
    expect(d3.d3ArrayVersion, '3.2.4');
    expect(flutter_d3.d3ArrayVersion, d3.d3ArrayVersion);
    expect(d3.sum([1, 2, 3, 4]), 10);
    expect(flutter_d3.fsum([1, 1e16, 1, -1e16]), 2);
    expect(d3.extent([3, 1, 4, 1, 5]), (1, 5));
    expect(flutter_d3.ticks(0, 10, 5), [0, 2, 4, 6, 8, 10]);
    expect(d3.range(4), [0, 1, 2, 3]);
    expect(flutter_d3.bisectLeft([1, 2, 2, 3], 2), 1);
    final set = d3.InternSet.dates(values: [DateTime.utc(2024)]);
    expect(set.contains(DateTime.utc(2024)), isTrue);
  });

  test('d3 exports everything from d3-axis', () {
    expect(d3.d3AxisVersion, '3.0.0');
    expect(flutter_d3.d3AxisVersion, d3.d3AxisVersion);
    final scale = d3.scaleLinear(domain: [0, 100], range: [0, 400]);
    final layout = d3.axisBottom(scale.toAxisScale()).ticksCount(5).layout();
    expect(layout.domainPath(), 'M0.5,6V0.5H400.5V6');
    expect(layout.ticks, hasLength(6));
    final painter = flutter_d3.D3AxisPainter<num>(layout: layout);
    expect(painter, isA<flutter_d3.D3AxisPainter<num>>());
  });

  test('d3 exports everything from d3-brush', () {
    expect(d3.d3BrushVersion, '3.0.0');
    expect(flutter_d3.d3BrushVersion, d3.d3BrushVersion);
    final b = d3.brushX()
      ..extent = const d3.BrushExtent(0, 0, 100, 100)
      ..move(const d3.BrushSelection1D(20, 80));
    final sel = d3.brushSelection(b)! as d3.BrushSelection1D;
    expect((sel.v0, sel.v1), (20, 80));
    final controller = flutter_d3.D3BrushController(
      behavior: flutter_d3.brush(),
    );
    expect(controller.value, isNull);
    controller.dispose();
  });

  test('d3 exports everything from d3-chord', () {
    expect(d3.d3ChordVersion, '3.0.1');
    expect(flutter_d3.d3ChordVersion, d3.d3ChordVersion);
    const matrix = <List<double>>[
      [11975, 5871, 8916, 2868],
      [1951, 10048, 2060, 6171],
      [8010, 16145, 8090, 8045],
      [1013, 990, 940, 6907],
    ];
    final chords = d3.chord(padAngle: 0.05)(matrix);
    expect(chords.groups, hasLength(4));
    final gen = flutter_d3.ribbon(radius: 120);
    expect(gen(chords.first), startsWith('M'));
    expect(gen.toUiPath(chords.first), isA<ui.Path>());
  });

  test('d3 exports everything from d3-color', () {
    expect(d3.d3ColorVersion, '3.1.0');
    expect(flutter_d3.d3ColorVersion, d3.d3ColorVersion);
    final c = d3.color('steelblue')!;
    expect(c.formatHex(), '#4682b4');
    final uiColor = const flutter_d3.Rgb(70, 130, 180).toUiColor();
    expect(uiColor, isA<ui.Color>());
    expect(uiColor.toD3Rgb().formatHex(), '#4682b4');
  });

  test('d3 exports everything from d3-contour', () {
    expect(d3.d3ContourVersion, '4.0.2');
    expect(flutter_d3.d3ContourVersion, d3.d3ContourVersion);
    final gen = d3.contours(size: (3, 3), thresholdsValues: const [0.5]);
    final polys = gen(const [0, 0, 0, 0, 1, 0, 0, 0, 0]);
    expect(polys, hasLength(1));
    final density = flutter_d3.contourDensityPoints(
      size: (50, 50),
      thresholdsCount: 3,
    );
    expect(density(const [(25, 25)]), isNotEmpty);
  });

  test('d3 exports everything from d3-delaunay', () {
    expect(d3.d3DelaunayVersion, '6.0.4');
    expect(flutter_d3.d3DelaunayVersion, d3.d3DelaunayVersion);
    final del = d3.Delaunay.fromCoords(const [
      (0, 0),
      (10, 0),
      (0, 10),
      (10, 10),
    ]);
    expect(del.find(9, 9), 3);
    final vor = del.voronoi((0, 0, 10, 10));
    expect(vor.renderToSvg(), startsWith('M'));
    expect(del.toUiPath(), isA<ui.Path>());
    expect(vor.toUiPath(), isA<ui.Path>());
  });

  test('d3 exports everything from d3-dispatch', () {
    expect(d3.d3DispatchVersion, '3.0.1');
    expect(flutter_d3.d3DispatchVersion, d3.d3DispatchVersion);
    final seen = <String>[];
    d3.dispatch<String>(['start', 'end'])
      ..on('start.a', seen.add)
      ..call('start', 'go');
    expect(seen, ['go']);
    expect(flutter_d3.dispatch<int>(['tick']).copy(), isA<d3.Dispatch<int>>());
  });

  test('d3 exports everything from d3-drag', () {
    expect(d3.d3DragVersion, '3.0.0');
    expect(flutter_d3.d3DragVersion, d3.d3DragVersion);
    final behavior = d3.drag<d3.DragSubject>(
      subjectPosition: (s) => (s.x, s.y),
    );
    final controller = flutter_d3.D3DragController<d3.DragSubject>(behavior);
    behavior
      ..handlePointerDown(
        identifier: 1,
        x: 5,
        y: 5,
        datum: const d3.DragSubject(10, 10),
      )
      ..handlePointerMove(identifier: 1, x: 15, y: 20)
      ..handlePointerUp(identifier: 1, x: 15, y: 20);
    expect(controller.value?.type, d3.DragEventType.end);
    controller.dispose();
  });

  test('d3 exports everything from d3-dsv', () {
    expect(d3.d3DsvVersion, '3.0.1');
    expect(flutter_d3.d3DsvVersion, d3.d3DsvVersion);
    final table = d3.csvParse('city,pop\nParis,2161');
    expect(table.columns, ['city', 'pop']);
    expect(table.first['city'], 'Paris');
    expect(flutter_d3.tsvParse('a\tb\n1\t2').first['b'], '2');
  });

  test('d3 exports everything from d3-ease', () {
    expect(d3.d3EaseVersion, '3.0.1');
    expect(flutter_d3.d3EaseVersion, d3.d3EaseVersion);
    expect(d3.easeCubicInOut(0.5), closeTo(0.5, 1e-12));
    final curve = flutter_d3.easeCubicInOut.toCurve();
    expect(curve, isA<Curve>());
    expect(curve.transform(0.5), closeTo(0.5, 1e-12));
  });

  test('d3 exports everything from d3-fetch', () {
    expect(d3.d3FetchVersion, '3.0.1');
    expect(flutter_d3.d3FetchVersion, d3.d3FetchVersion);
    expect(d3.text, isA<Function>());
    expect(d3.buffer, isA<Function>());
    expect(d3.blob, isA<Function>());
    expect(d3.json, isA<Function>());
    expect(d3.csv, isA<Function>());
    expect(d3.tsv, isA<Function>());
    expect(d3.xml, isA<Function>());
    expect(flutter_d3.image, isA<Function>());
    expect(flutter_d3.assetCsv, isA<Function>());
  });

  test('d3 exports everything from d3-force', () {
    expect(d3.d3ForceVersion, '3.0.0');
    expect(flutter_d3.d3ForceVersion, d3.d3ForceVersion);
    final nodes = [d3.SimulationNode(), d3.SimulationNode()];
    final sim = d3.forceSimulation(nodes)
      ..stop()
      ..force('charge', d3.forceManyBody())
      ..tick();
    expect(nodes[0].x, isNot(nodes[1].x));
    final notifier = flutter_d3.ForceSimulationNotifier(sim);
    expect(notifier.simulation, same(sim));
    notifier.dispose();
  });

  test('d3 exports everything from d3-format', () {
    expect(d3.d3FormatVersion, '3.1.2');
    expect(flutter_d3.d3FormatVersion, d3.d3FormatVersion);
    expect(d3.format('.2s')(4200000), '4.2M');
    expect(flutter_d3.formatPrefix(',.1', 1e3)(1500), '1.5k');
  });

  test('d3 exports everything from d3-geo', () {
    expect(d3.d3GeoVersion, '3.1.1');
    expect(flutter_d3.d3GeoVersion, d3.d3GeoVersion);
    final proj = d3.geoMercator();
    expect(proj(const (0, 0)), isNotNull);
    final pathGen = flutter_d3.geoPath(proj);
    expect(pathGen(const d3.GeoSphere()), isNotNull);
    expect(pathGen.toUiPath(const d3.GeoSphere()), isA<ui.Path>());
  });

  test('d3 exports everything from d3-hierarchy', () {
    expect(d3.d3HierarchyVersion, '3.1.2');
    expect(flutter_d3.d3HierarchyVersion, d3.d3HierarchyVersion);
    final root = d3.hierarchy<String>(
      'root',
      (n) => n == 'root' ? const ['a', 'b'] : null,
    )..sum((n) => n == 'root' ? 0 : 5);
    expect(root.value, 10);
    expect(flutter_d3.treemap<String>(size: (100, 100))(root).x1, 100);
  });

  test('d3 exports everything from d3-interpolate', () {
    expect(d3.d3InterpolateVersion, '3.0.1');
    expect(flutter_d3.d3InterpolateVersion, d3.d3InterpolateVersion);
    expect(d3.interpolateNumber(0, 10)(0.3), closeTo(3, 1e-12));
    final matrix = Matrix4.translationValues(12, 24, 0);
    final parts = matrix.toTransformParts();
    expect((parts.translateX, parts.translateY), (12, 24));
    expect(parts.toMatrix4(), isA<Matrix4>());
  });

  test('d3 exports everything from d3-path', () {
    expect(d3.d3PathVersion, '3.1.0');
    expect(flutter_d3.d3PathVersion, d3.d3PathVersion);
    final p = d3.path()
      ..moveTo(0, 0)
      ..lineTo(5, 10);
    expect('$p', 'M0,0L5,10');
    final uiCtx = flutter_d3.UiPathContext()
      ..moveTo(0, 0)
      ..lineTo(5, 10);
    expect(uiCtx.path, isA<ui.Path>());
  });

  test('d3 exports everything from d3-polygon', () {
    expect(d3.d3PolygonVersion, '3.0.1');
    expect(flutter_d3.d3PolygonVersion, d3.d3PolygonVersion);
    const square = <d3.PolygonPoint>[(0, 0), (0, 2), (2, 2), (2, 0)];
    expect(d3.polygonArea(square), 4);
    expect(flutter_d3.polygonCentroid(square), (1.0, 1.0));
  });

  test('d3 exports everything from d3-quadtree', () {
    expect(d3.d3QuadtreeVersion, '3.0.1');
    expect(flutter_d3.d3QuadtreeVersion, d3.d3QuadtreeVersion);
    final q = d3.quadtree(const [(0.0, 0.0), (10.0, 10.0)]);
    expect(q.find(9, 9), (10.0, 10.0));
    expect(flutter_d3.quadtree(const [(1.0, 2.0)]).size(), 1);
  });

  test('d3 exports everything from d3-random', () {
    expect(d3.d3RandomVersion, '3.0.1');
    expect(flutter_d3.d3RandomVersion, d3.d3RandomVersion);
    final rng = d3.randomLcg(0.5);
    final v1 = rng();
    expect(v1, inInclusiveRange(0.0, 1.0));
    expect(flutter_d3.randomUniform.source(d3.randomLcg(0.5))(0, 1)(), v1);
  });

  test('d3 exports everything from d3-scale', () {
    expect(d3.d3ScaleVersion, '4.0.2');
    expect(flutter_d3.d3ScaleVersion, d3.d3ScaleVersion);
    final s = d3.scaleLinear(domain: [0, 10], range: [0, 100]);
    expect(s(2.5), 25);
    expect(flutter_d3.scaleBand<String>(domain: ['a', 'b']).bandwidth, 0.5);
  });

  test('d3 exports everything from d3-scale-chromatic', () {
    expect(d3.d3ScaleChromaticVersion, '3.1.0');
    expect(flutter_d3.d3ScaleChromaticVersion, d3.d3ScaleChromaticVersion);
    expect(d3.schemeCategory10, hasLength(10));
    expect(flutter_d3.schemeTableau10.toUiColors(), hasLength(10));
    expect(
      flutter_d3.interpolateViridis.toUiColorInterpolator()(0.5),
      isA<ui.Color>(),
    );
  });

  test('d3 exports everything from d3-selection', () {
    expect(d3.d3SelectionVersion, '3.0.0');
    expect(flutter_d3.d3SelectionVersion, d3.d3SelectionVersion);
    final root = d3.D3Node.svg();
    final joined = d3
        .select(root)
        .selectAll('circle')
        .data<int>(const [1, 2, 3], key: (v, _) => '$v')
        .join(enter: (e) => e.append('circle').attr('r', '5'));
    expect(joined.size(), 3);
    final painter = flutter_d3.D3ScenePainter(root: root);
    expect(painter, isA<flutter_d3.D3ScenePainter>());
  });

  test('d3 exports everything from d3-shape', () {
    expect(d3.d3ShapeVersion, '3.2.0');
    expect(flutter_d3.d3ShapeVersion, d3.d3ShapeVersion);
    final lineGen = d3.line<(double, double)>()
      ..x = ((p, _, _) => p.$1)
      ..y = ((p, _, _) => p.$2);
    expect(lineGen(const [(0, 0), (10, 20)]), 'M0,0L10,20');
    expect(lineGen.toUiPath(const [(0, 0), (10, 20)]), isA<ui.Path>());
    expect(flutter_d3.symbol<int>(d3.symbolStar, 64)(0), startsWith('M'));
  });

  test('d3 exports everything from d3-time', () {
    expect(d3.d3TimeVersion, '3.1.0');
    expect(flutter_d3.d3TimeVersion, d3.d3TimeVersion);
    final floor = d3.utcDay.floor(DateTime.utc(2024, 6, 15, 13, 45));
    expect(floor, DateTime.utc(2024, 6, 15));
    expect(
      flutter_d3.utcDays(DateTime.utc(2024), DateTime.utc(2024, 1, 4)),
      hasLength(3),
    );
  });

  test('d3 exports everything from d3-time-format', () {
    expect(d3.d3TimeFormatVersion, '4.1.0');
    expect(flutter_d3.d3TimeFormatVersion, d3.d3TimeFormatVersion);
    final dt = DateTime.utc(2024, 6, 15);
    expect(d3.utcFormat('%Y-%m-%d')(dt), '2024-06-15');
    expect(flutter_d3.utcParse('%Y-%m-%d')('2024-06-15'), dt);
  });

  test('d3 exports everything from d3-timer', () {
    expect(d3.d3TimerVersion, '3.0.1');
    expect(flutter_d3.d3TimerVersion, d3.d3TimerVersion);
    final prev = d3.setTimerClock(d3.AsyncTimerClock());
    addTearDown(() => d3.setTimerClock(prev));
    var fired = false;
    d3.timeout((_) => fired = true, 0, 0);
    flutter_d3.timerFlush();
    expect(fired, isTrue);
  });

  test('d3 exports everything from d3-transition', () {
    expect(d3.d3TransitionVersion, '3.0.1');
    expect(flutter_d3.d3TransitionVersion, d3.d3TransitionVersion);
    final target = Object();
    final t = d3.transition([target], name: 'spec').duration(50);
    expect(t.durationGet(), 50);
    flutter_d3.interrupt(target, 'spec');
    flutter_d3.TransitionFrameNotifier().dispose();
  });

  test('d3 exports everything from d3-zoom', () {
    expect(d3.d3ZoomVersion, '3.0.0');
    expect(flutter_d3.d3ZoomVersion, d3.d3ZoomVersion);
    final tx = d3.zoomIdentity.translate(5, 10).scale(2);
    expect(tx.apply((1, 2)), (7, 14));
    expect(tx.toMatrix4(), isA<Matrix4>());
    final controller = flutter_d3.D3ZoomController();
    expect(controller.value, d3.zoomIdentity);
    controller.dispose();
  });
}
