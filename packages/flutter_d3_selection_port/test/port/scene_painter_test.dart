// Original code, not ported from d3-selection: Flutter scene painter tests.
@TestOn('vm')
library;

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_d3_selection_port/flutter_d3_selection_port.dart';
import 'package:flutter_test/flutter_test.dart';

D3Node _buildRichScene() {
  final svg = D3Node.svg()..setAttribute('fill', '#1565c0');
  final layer = svg.appendChild(
    D3Node.svg('g')
      ..setAttribute('transform', 'translate(10, 20)')
      ..setAttribute('opacity', '0.9')
      ..appendChild(
        D3Node.svg('rect')
          ..id = 'bar-a'
          ..setAttribute('x', '0')
          ..setAttribute('y', '0')
          ..setAttribute('width', '60')
          ..setAttribute('height', '40')
          ..setAttribute('rx', '6')
          ..setAttribute('fill', '#2e7d32')
          ..setAttribute('stroke', '#1b5e20')
          ..setAttribute('stroke-width', '2'),
      )
      ..appendChild(
        D3Node.svg('circle')
          ..id = 'dot-b'
          ..setAttribute('cx', '120')
          ..setAttribute('cy', '30')
          ..setAttribute('r', '18')
          ..setAttribute('fill', 'rgb(220, 20, 60)'),
      )
      ..appendChild(
        D3Node.svg('line')
          ..id = 'axis-line'
          ..setAttribute('x1', '0')
          ..setAttribute('y1', '70')
          ..setAttribute('x2', '180')
          ..setAttribute('y2', '70')
          ..setAttribute('stroke', 'steelblue')
          ..setAttribute('stroke-width', '3'),
      )
      ..appendChild(
        D3Node.svg('path')
          ..id = 'tri-path'
          ..setAttribute('d', 'M 10 90 L 50 90 L 30 130 Z')
          ..setAttribute('fill', '#f57c00')
          ..setAttribute('stroke', '#e65100'),
      )
      ..appendChild(
        D3Node.svg('text')
          ..id = 'label-a'
          ..setAttribute('x', '30')
          ..setAttribute('y', '24')
          ..setAttribute('text-anchor', 'middle')
          ..setAttribute('dominant-baseline', 'middle')
          ..setAttribute('font-size', '14')
          ..setAttribute('font-weight', 'bold')
          ..setAttribute('fill', '#ffffff')
          ..textContent = 'A',
      ),
  );
  assert(layer.children.length == 5, 'expected 5 shapes');
  return svg;
}

void main() {
  group('CSS color, transform, and SVG path parsers', () {
    test('parseD3CssColor handles hex, rgb, rgba, named, and none', () {
      expect(parseD3CssColor('none'), isNull);
      expect(parseD3CssColor(''), isNull);
      expect(parseD3CssColor('#f0a'), const Color(0xFFFF00AA));
      expect(parseD3CssColor('#1565c0'), const Color(0xFF1565C0));
      expect(parseD3CssColor('steelblue'), const Color(0xFF4682B4));
      expect(parseD3CssColor('rgb(10, 20, 30)'), const Color(0xFF0A141E));
      expect(
        parseD3CssColor('rgba(10, 20, 30, 0.5)'),
        const Color.fromARGB(128, 10, 20, 30),
      );
    });

    test(
      'parseD3Transform parses translate, scale, rotate and inverts points',
      () {
        final t = parseD3Transform('translate(10, 20) scale(2)');
        expect(t.tx, 10);
        expect(t.ty, 20);
        expect(t.sx, 2);
        expect(t.sy, 2);
        expect(t.invertPoint(const Offset(30, 60)), const Offset(10, 20));
      },
    );

    test('parseD3SvgPath builds a closed path containing interior points', () {
      final path = parseD3SvgPath('M 0 0 L 40 0 L 40 40 L 0 40 Z');
      expect(path.contains(const Offset(20, 20)), isTrue);
      expect(path.contains(const Offset(50, 50)), isFalse);
    });
  });

  group('D3ScenePainter & D3SceneRenderCache', () {
    test('paints all SVG primitives and hits cache on unchanged repaints', () {
      final root = _buildRichScene();
      final cache = D3SceneRenderCache();
      final painter = D3ScenePainter(
        root: root,
        cache: cache,
        backgroundColor: const Color(0xFFFFFFFF),
      );

      final recorder1 = ui.PictureRecorder();
      painter.paint(Canvas(recorder1), const Size(300, 200));
      recorder1.endRecording().dispose();

      final initialParses = cache.parseCount;
      expect(initialParses, 7); // svg + g + 5 shapes
      expect(cache.cacheHitCount, 0);

      // Second paint without mutations: 0 new parses, 7 cache hits!
      final recorder2 = ui.PictureRecorder();
      painter.paint(Canvas(recorder2), const Size(300, 200));
      recorder2.endRecording().dispose();

      expect(cache.parseCount, initialParses);
      expect(cache.cacheHitCount, 7);

      // Mutate a single rect: only that 1 node re-parses!
      root.querySelector('#bar-a')!.setAttribute('width', '80');
      final recorder3 = ui.PictureRecorder();
      painter.paint(Canvas(recorder3), const Size(300, 200));
      recorder3.endRecording().dispose();

      expect(cache.parseCount, initialParses + 1);
      expect(cache.cacheHitCount, 13);
    });

    test(
      'hitTestD3Scene resolves transformed rect, circle, line, path, text',
      () {
        final root = _buildRichScene();
        final cache = D3SceneRenderCache();

        // Layer translates by (10, 20):
        // rect bar-a is at [10..70, 20..60], text 'A' is centered at (40, 44).
        expect(
          hitTestD3Scene(root, const Offset(15, 25), cache: cache)?.id,
          'bar-a',
        );
        // circle dot-b center is at (10+120, 20+30) = (130, 50), r=18.
        expect(
          hitTestD3Scene(root, const Offset(130, 50), cache: cache)?.id,
          'dot-b',
        );
        // line axis-line is y = 20+70 = 90, x in [10..190].
        expect(
          hitTestD3Scene(root, const Offset(100, 90), cache: cache)?.id,
          'axis-line',
        );
        // triangle tri-path is shifted by (10, 20): (20,110),(60,110),(40,150).
        expect(
          hitTestD3Scene(root, const Offset(40, 125), cache: cache)?.id,
          'tri-path',
        );
        // Empty space returns null.
        expect(
          hitTestD3Scene(root, const Offset(280, 190), cache: cache),
          isNull,
        );
      },
    );

    testWidgets(
      'D3SceneView repaints via ChangeNotifier with 0 widget rebuilds',
      (tester) async {
        final root = _buildRichScene();
        final repaint = ChangeNotifier();
        addTearDown(repaint.dispose);

        var builds = 0;
        D3Node? tapped;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                builds++;
                return SizedBox(
                  width: 300,
                  height: 200,
                  child: D3SceneView(
                    root: root,
                    repaint: repaint,
                    onNodeTap: (node, _) => tapped = node,
                  ),
                );
              },
            ),
          ),
        );

        expect(builds, 1);

        // Mutate scene and notify repaint: widget must NOT rebuild!
        root.querySelector('#bar-a')!.setAttribute('fill', '#1565c0');
        repaint.notifyListeners();
        await tester.pump();
        expect(builds, 1);

        // Tap inside dot-b at (130, 50).
        await tester.tapAt(const Offset(130, 50));
        await tester.pump();
        expect(tapped?.id, 'dot-b');
        expect(builds, 1);
      },
    );
  });
}
