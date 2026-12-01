// Original code, not ported from D3: widget tests for the combined D3 demo app.

import 'package:d3_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders all thirty D3 demo tabs and interacts cleanly', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const D3DemoApp());

    // Tab 0: Color demo.
    expect(find.text('D3 for Flutter'), findsOneWidget);
    expect(
      find.text('CSS Color Parser, 5 Color Spaces & CIELCh Gamut Slicer'),
      findsOneWidget,
    );
    expect(find.text('In sRGB gamut'), findsOneWidget);

    await tester.tap(find.text('rebeccapurple'));
    await tester.pump();
    expect(find.textContaining('#663399'), findsWidgets);

    // Tab 1: Interpolate demo.
    await tester.tap(find.text('Interpolate'));
    await tester.pump();
    expect(
      find.text('Smooth Pan-and-Zoom, Perceptual Blending & 2D Transforms'),
      findsOneWidget,
    );

    await tester.tap(find.text('Orion Core'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Gray → Steelblue'));
    await tester.pump();
    await tester.tap(find.text('Gray → Steelblue'));
    await tester.pump();

    // Tab 2: Chromatic demo.
    await tester.tap(find.text('Chromatic'));
    await tester.pump();
    expect(
      find.text('Live Scalar Heatmap, Color-Vision Check & 76-Scheme Browser'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cividis'));
    await tester.pump();
    expect(find.text('Interactive Scalar Field — Cividis'), findsOneWidget);

    await tester.ensureVisible(find.text('Diverging (9)'));
    await tester.pump();
    await tester.tap(find.text('Diverging (9)'));
    await tester.pump();
    expect(find.text('ColorBrewer classes k = 7'), findsOneWidget);

    await tester.ensureVisible(find.text('Cyclical (2)'));
    await tester.pump();
    await tester.tap(find.text('Cyclical (2)'));
    await tester.pump();
    expect(find.text('Rainbow (wraps 0 ≡ 1)'), findsOneWidget);

    // Tab 3: Path demo.
    await tester.tap(find.text('Path'));
    await tester.pump();
    expect(
      find.text('CanvasPath Studio, Live SVG Serializer & Native dart:ui.Path'),
      findsOneWidget,
    );

    await tester.tap(find.text('Gauge Arc (arc)'));
    await tester.pump();
    expect(find.text('Sweep angle'), findsOneWidget);

    await tester.ensureVisible(find.text('pathRound(0)'));
    await tester.pump();
    await tester.tap(find.text('pathRound(0)'));
    await tester.pump();
    expect(find.textContaining('M'), findsWidgets);

    // Tab 4: Shape demo.
    await tester.tap(find.text('Shape'));
    await tester.pump();
    expect(
      find.text('Curves, Arcs, Streamgraph Stacks, Symbols & Links'),
      findsOneWidget,
    );

    await tester.tap(find.text('Arc & Pie'));
    await tester.pump();
    expect(find.text('Inner radius'), findsOneWidget);

    await tester.tap(find.text('Streamgraph Stack'));
    await tester.pump();
    expect(find.text('Stack offset'), findsOneWidget);

    await tester.tap(find.text('Symbols & Links'));
    await tester.pump();
    expect(
      find.text('All 13 Built-In Symbols (7 Fill + 7 Stroke)'),
      findsOneWidget,
    );

    // Tab 5: Format demo.
    await tester.tap(find.text('Format'));
    await tester.pump();
    expect(
      find.text(
        'Number Formatting, Specifier Playground & 59 Built-In Locales',
      ),
      findsOneWidget,
    );
    expect(find.text(r'+$1,234,567.89'), findsOneWidget);

    final decorators = find.byType(InputDecorator);
    expect(decorators, findsNWidgets(3));
    final specHeight = tester.getSize(decorators.at(0)).height;
    final valueHeight = tester.getSize(decorators.at(1)).height;
    final localeHeight = tester.getSize(decorators.at(2)).height;
    expect(valueHeight, closeTo(specHeight, 1.0));
    expect(localeHeight, closeTo(specHeight, 1.0));

    await tester.tap(find.text('SI prefix (.3s)'));
    await tester.pump();
    expect(find.text('1.23M'), findsWidgets);

    await tester.ensureVisible(find.text('fr-FR'));
    await tester.pump();
    await tester.tap(find.text('fr-FR'));
    await tester.pump();
    expect(find.text('1,23M'), findsWidgets);

    // Tab 6: Array demo.
    await tester.tap(find.text('Array'));
    await tester.pump();
    expect(
      find.text('Histograms, Quantile Statistics, Axis Ticks & Gaussian Blur'),
      findsOneWidget,
    );
    expect(find.text('Histogram & Binning Explorer'), findsOneWidget);

    await tester.tap(find.text('Sturges'));
    await tester.pump();
    await tester.tap(find.text('Custom'));
    await tester.pump();
    expect(find.textContaining('Target bins:'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('2D blur2'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();
    await tester.tap(find.text('2D blur2'));
    await tester.pump();
    expect(find.textContaining('24×16 scalar field'), findsOneWidget);

    // Tab 7: Contour demo.
    await tester.tap(find.text('Contour'));
    await tester.pump();
    expect(
      find.text('Marching-Squares Contours & 2D Kernel Density'),
      findsOneWidget,
    );
    expect(find.text('Scalar Field Contours'), findsOneWidget);
    expect(find.text('Volcano & Caldera'), findsOneWidget);

    await tester.tap(find.text('Turbo'));
    await tester.pump();
    await tester.tap(find.text('Twin Peaks'));
    await tester.pump();

    await tester.tap(find.text('2D Kernel Density'));
    await tester.pump();
    expect(find.textContaining('Bandwidth:'), findsOneWidget);
    expect(find.textContaining('Cell size:'), findsOneWidget);
    expect(find.text('Peak density'), findsOneWidget);

    // Tab 8: Quadtree demo.
    await tester.tap(find.text('Quadtree'));
    await tester.pump();
    expect(
      find.text(
        '2D Spatial Subdivision, Nearest-Neighbor & Pruned Range Queries',
      ),
      findsOneWidget,
    );
    expect(find.text('Points: 1200'), findsOneWidget);
    expect(find.textContaining('visited ·'), findsOneWidget);

    await tester.tap(find.text('Spiral'));
    await tester.pump();
    await tester.tap(find.text('Unbounded radius'));
    await tester.pump();
    expect(find.text('Radius: ∞'), findsOneWidget);

    // Tab 9: Hierarchy demo.
    await tester.tap(find.text('Hierarchy'));
    await tester.pump();
    expect(
      find.text('Treemap, Sunburst, Circle Packing & Tidy Tree Layouts'),
      findsOneWidget,
    );
    expect(find.text('Tiling algorithm'), findsOneWidget);

    await tester.tap(find.text('Binary'));
    await tester.pump();
    await tester.tap(find.text('Resquarify'));
    await tester.pump();

    await tester.tap(find.text('Sunburst'));
    await tester.pump();
    expect(find.text('Center hole'), findsOneWidget);

    await tester.tap(find.text('Circle Packing'));
    await tester.pump();
    expect(find.text('Depth highlight'), findsOneWidget);
    await tester.tap(find.text('Leaves'));
    await tester.pump();

    await tester.tap(find.text('Tidy Tree / Dendrogram'));
    await tester.pump();
    expect(find.text('Layout algorithm'), findsOneWidget);
    await tester.tap(find.text('Dendrogram (cluster)'));
    await tester.pump();
    await tester.tap(find.text('Radial (linkRadial)'));
    await tester.pump();

    // Tab 10: Chord demo.
    await tester.tap(find.text('Chord'));
    await tester.pump();
    expect(
      find.text('Circular Flow Diagrams & Directed Ribbons'),
      findsOneWidget,
    );
    expect(find.text('Undirected (chord)'), findsOneWidget);

    await tester.tap(find.text('Directed (ribbonArrow)'));
    await tester.pump();
    expect(find.textContaining('Arrowhead radius:'), findsOneWidget);

    await tester.tap(find.text('Transpose (chordTranspose)'));
    await tester.pump();

    await tester.tap(find.text('Circos (4)'));
    await tester.pump();
    await tester.ensureVisible(find.text('Black'));
    await tester.pump();
    expect(find.text('Black'), findsOneWidget);

    final chordCanvasFinder = find.descendant(
      of: find.byType(MouseRegion),
      matching: find.byType(CustomPaint),
    );
    final topBefore = tester.getTopLeft(chordCanvasFinder.first).dy;

    await tester.tap(find.text('Black'));
    await tester.pump();
    expect(find.textContaining('Black:'), findsOneWidget);
    expect(tester.getTopLeft(chordCanvasFinder.first).dy, topBefore);

    // Tab 11: Delaunay demo.
    await tester.ensureVisible(find.text('Delaunay'));
    await tester.pump();
    await tester.tap(find.text('Delaunay'));
    await tester.pump();
    expect(
      find.text('Delaunay Triangulation, Clipped Voronoi & Lloyd Relaxation'),
      findsOneWidget,
    );
    expect(find.text('Sites: 120'), findsOneWidget);

    await tester.tap(find.text("Lloyd's step"));
    await tester.pump();
    expect(find.text("Lloyd's step (1)"), findsOneWidget);

    await tester.tap(find.text('Circumcenters'));
    await tester.pump();
    await tester.tap(find.text('Viridis'));
    await tester.pump();

    // Tab 12: Time demo.
    await tester.ensureVisible(find.text('Time'));
    await tester.pump();
    await tester.tap(find.text('Time'));
    await tester.pump();
    expect(
      find.text('Calendar Time Intervals, Ticks & Local/UTC Timeline Explorer'),
      findsOneWidget,
    );
    expect(find.text('Target ticks: 8'), findsOneWidget);

    await tester.tap(find.text('3 Decades'));
    await tester.pump();
    await tester.tap(find.text('Local'));
    await tester.pump();
    await tester.ensureVisible(find.text('Step +1'));
    await tester.pump();
    await tester.tap(find.text('Step +1'));
    await tester.pump();

    // Tab 13: Time Format demo.
    await tester.ensureVisible(find.text('TimeFmt'));
    await tester.pump();
    await tester.tap(find.text('TimeFmt'));
    await tester.pump();
    expect(
      find.text(
        'Directive Playground, 34 Built-In Locales & Multi-Scale Tick Labels',
      ),
      findsOneWidget,
    );
    expect(find.text('6/15/2024, 2:37:22 PM'), findsWidgets);

    await tester.tap(find.text('ISO week (%G-W%V-%u)'));
    await tester.pump();
    expect(find.text('2024-W24-6'), findsWidgets);

    await tester.tap(find.text('fr-FR').first);
    await tester.pump();
    await tester.tap(find.text('Locale (%c)'));
    await tester.pump();
    expect(find.text('samedi 15 juin 2024 à 14:37:22'), findsWidgets);

    // Tab 14: Random demo.
    await tester.ensureVisible(find.text('Random'));
    await tester.pump();
    await tester.tap(find.text('Random'));
    await tester.pump();
    expect(
      find.text(
        'Probability Distributions, Seeded LCG & Live Histogram Sampler',
      ),
      findsOneWidget,
    );
    expect(find.text('Normal Histogram (n = 4000)'), findsOneWidget);

    await tester.tap(find.text('Gamma'));
    await tester.pump();
    expect(find.text('Gamma Histogram (n = 4000)'), findsOneWidget);

    await tester.tap(find.text('Poisson'));
    await tester.pump();
    expect(find.text('Poisson Histogram (n = 4000)'), findsOneWidget);
    expect(find.text('int (discrete)'), findsOneWidget);

    await tester.tap(find.text('Reseed'));
    await tester.pump();

    // Tab 15: Geo demo.
    await tester.ensureVisible(find.text('Geo'));
    await tester.pump();
    await tester.tap(find.text('Geo'));
    await tester.pump();
    expect(
      find.text('Interactive World Projections, 3D Globe & Spherical Geometry'),
      findsOneWidget,
    );
    expect(find.text('San Francisco → Tokyo'), findsOneWidget);

    await tester.tap(find.text('NaturalEarth1'));
    await tester.pump();
    await tester.tap(find.text('Tissot / Circles'));
    await tester.pump();
    expect(find.textContaining('Circle radius:'), findsOneWidget);

    await tester.ensureVisible(find.text('London'));
    await tester.pump();
    await tester.tap(find.text('London'));
    await tester.pump();
    expect(find.text('Tokyo → London'), findsOneWidget);

    // Tab 16: DSV demo.
    await tester.ensureVisible(find.text('DSV'));
    await tester.pump();
    await tester.tap(find.text('DSV'));
    await tester.pump();
    expect(find.text('DSV'), findsWidgets);

    // Tab 17: Scale demo.
    await tester.ensureVisible(find.text('Scale'));
    await tester.pump();
    await tester.tap(find.text('Scale'));
    await tester.pump();
    expect(
      find.text('Continuous, Time, Band & Color Scales Laboratory'),
      findsOneWidget,
    );
    expect(find.text('Linear'), findsOneWidget);

    await tester.tap(find.text('Log'));
    await tester.pump();
    await tester.tap(find.text('nice()'));
    await tester.pump();
    await tester.tap(find.text('Time / UTC'));
    await tester.pump();
    expect(find.text('scaleUtc'), findsOneWidget);
    await tester.tap(find.text('Band / Point'));
    await tester.pump();
    expect(find.text('scaleBand'), findsOneWidget);
    await tester.tap(find.text('Color Ramp'));
    await tester.pump();
    expect(find.text('Sequential'), findsOneWidget);
    await tester.tap(find.text('Diverging'));
    await tester.pump();
    await tester.tap(find.text('Quantize'));
    await tester.pump();

    // Tab 18: Dispatch demo.
    await tester.ensureVisible(find.text('Dispatch'));
    await tester.pump();
    await tester.tap(find.text('Dispatch'));
    await tester.pump();
    expect(find.text('Dispatch · a typed event bus'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dispatch.burst')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.textContaining('2000 deliveries'), findsOneWidget);

    // Tab 19: Timer demo.
    await tester.ensureVisible(find.text('Timer'));
    await tester.pump();
    await tester.tap(find.text('Timer'));
    await tester.pump(const Duration(milliseconds: 17));
    expect(find.text('Time, together'), findsOneWidget);

    // Tab 20: Ease demo.
    await tester.ensureVisible(find.text('Ease'));
    await tester.pump();
    await tester.tap(find.text('Ease'));
    await tester.pump();
    expect(find.text('Ease · a typed easing lab'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ease.family.bounce')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('easeBounceInOut'), findsOneWidget);

    // Tab 21: Force demo.
    await tester.ensureVisible(find.text('Force'));
    await tester.pump();
    await tester.tap(find.text('Force'));
    await tester.pump(const Duration(milliseconds: 17));
    expect(find.text('d3-force'), findsOneWidget);

    // Tab 22: Polygon demo.
    await tester.ensureVisible(find.text('Polygon'));
    await tester.pump();
    await tester.tap(find.text('Polygon'));
    await tester.pump();
    expect(find.text('Polygon playground'), findsOneWidget);

    // Tab 23: Axis demo.
    await tester.ensureVisible(find.text('Axis'));
    await tester.pump();
    await tester.tap(find.text('Axis'));
    await tester.pump();
    expect(
      find.text('4-Orientation Chart Axis Studio & Canvas Renderer'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('axis.scale.band')));
    await tester.pump();

    // Tab 24: Zoom demo.
    await tester.ensureVisible(find.text('Zoom'));
    await tester.pump();
    await tester.tap(find.text('Zoom'));
    await tester.pump();
    expect(find.text('Pan, Zoom & Smooth Flights'), findsOneWidget);
    expect(find.textContaining('k = 1.00×'), findsOneWidget);

    // Tab 25: Brush demo.
    await tester.ensureVisible(find.text('Brush'));
    await tester.pump();
    await tester.tap(find.text('Brush'));
    await tester.pump();
    expect(find.text('Brush & Explore'), findsOneWidget);

    // Tab 26: Drag demo.
    await tester.ensureVisible(find.text('Drag'));
    await tester.pump();
    await tester.tap(find.text('Drag'));
    await tester.pump();
    expect(find.text('Drag & Shape'), findsOneWidget);

    // Tab 27: Fetch demo.
    await tester.ensureVisible(find.text('Fetch'));
    await tester.pump();
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();
    expect(
      find.text('Typed HTTP Data Loader & Mock Playground'),
      findsOneWidget,
    );

    // Tab 28: Transition demo.
    await tester.ensureVisible(find.text('Transition'));
    await tester.pump();
    await tester.tap(find.text('Transition'));
    await tester.pump();
    expect(find.text('Transition · a choreography studio'), findsOneWidget);

    // Tab 29: Selection demo.
    await tester.ensureVisible(find.text('Selection'));
    await tester.pump();
    await tester.tap(find.text('Selection'));
    await tester.pump();
    expect(
      find.text('General Update Pattern (D3Node + D3ScenePainter)'),
      findsOneWidget,
    );

    // Return to static tab and verify zero background tickers remain active.
    await tester.ensureVisible(find.text('Color'));
    await tester.pump();
    await tester.tap(find.text('Color'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'switching between animated/clock tabs pauses inactive tabs with zero '
    'background tickers and no clock clobbering',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const D3DemoApp(initialTab: 28));
      await tester.pump();
      expect(find.text('Transition · a choreography studio'), findsOneWidget);

      // Start a transition, then switch down to Zoom (#24).
      await tester.tap(find.byKey(const ValueKey('transition.morph')));
      await tester.pump(const Duration(milliseconds: 32));

      await tester.ensureVisible(find.text('Zoom'));
      await tester.pump();
      await tester.tap(find.text('Zoom'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('zoom.fly.alpha')));
      await tester.pump(const Duration(milliseconds: 32));

      // Switch down from Zoom (#24) to Timer (#19): reverse index order must
      // not let Zoom clobber Timer's freshly installed FlutterTimerClock.
      await tester.ensureVisible(find.text('Timer'));
      await tester.pump();
      await tester.tap(find.text('Timer'));
      await tester.pump(const Duration(milliseconds: 17));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      // Switch to Force (#21), then Ease (#20), then back to static Color (#0).
      await tester.ensureVisible(find.text('Force'));
      await tester.pump();
      await tester.tap(find.text('Force'));
      await tester.pump(const Duration(milliseconds: 17));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.ensureVisible(find.text('Ease'));
      await tester.pump();
      await tester.tap(find.text('Ease'));
      await tester.pump(const Duration(milliseconds: 17));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.ensureVisible(find.text('Color'));
      await tester.pump();
      await tester.tap(find.text('Color'));
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('preserves active page button state across width breakpoint', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const D3DemoApp(initialTab: 9));
    expect(find.text('Tiling algorithm'), findsOneWidget);

    await tester.tap(find.text('Sunburst'));
    await tester.pump();
    expect(find.text('Center hole'), findsOneWidget);

    // Cross the 780 px breakpoint from wide (NavigationRail) to narrow.
    await tester.binding.setSurfaceSize(const Size(600, 800));
    await tester.pump();
    expect(find.text('Center hole'), findsOneWidget);

    // Cross back from narrow to wide.
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    await tester.pump();
    expect(find.text('Center hole'), findsOneWidget);
  });
}
