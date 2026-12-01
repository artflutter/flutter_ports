// Original code, not ported from D3: entry point of the combined D3 demo app.

import 'package:d3_demo/device_pixel_scroll.dart';
import 'package:d3_demo/pages/array_page.dart';
import 'package:d3_demo/pages/axis_page.dart';
import 'package:d3_demo/pages/brush_page.dart';
import 'package:d3_demo/pages/chord_page.dart';
import 'package:d3_demo/pages/chromatic_page.dart';
import 'package:d3_demo/pages/color_page.dart';
import 'package:d3_demo/pages/contour_page.dart';
import 'package:d3_demo/pages/delaunay_page.dart';
import 'package:d3_demo/pages/dispatch_page.dart';
import 'package:d3_demo/pages/drag_page.dart';
import 'package:d3_demo/pages/dsv_page.dart';
import 'package:d3_demo/pages/ease_page.dart';
import 'package:d3_demo/pages/fetch_page.dart';
import 'package:d3_demo/pages/force_page.dart';
import 'package:d3_demo/pages/format_page.dart';
import 'package:d3_demo/pages/geo_page.dart';
import 'package:d3_demo/pages/hierarchy_page.dart';
import 'package:d3_demo/pages/interpolate_page.dart';
import 'package:d3_demo/pages/path_page.dart';
import 'package:d3_demo/pages/polygon_page.dart';
import 'package:d3_demo/pages/quadtree_page.dart';
import 'package:d3_demo/pages/random_page.dart';
import 'package:d3_demo/pages/scale_page.dart';
import 'package:d3_demo/pages/selection_page.dart';
import 'package:d3_demo/pages/shape_page.dart';
import 'package:d3_demo/pages/time_format_page.dart';
import 'package:d3_demo/pages/time_page.dart';
import 'package:d3_demo/pages/timer_page.dart';
import 'package:d3_demo/pages/transition_page.dart';
import 'package:d3_demo/pages/zoom_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final tab = switch (Uri.base.queryParameters['tab']) {
    'interpolate' => 1,
    'chromatic' => 2,
    'path' => 3,
    'shape' => 4,
    'format' => 5,
    'array' => 6,
    'contour' => 7,
    'quadtree' => 8,
    'hierarchy' => 9,
    'chord' => 10,
    'delaunay' => 11,
    'time' => 12,
    'time-format' => 13,
    'random' => 14,
    'geo' => 15,
    'dsv' => 16,
    'scale' => 17,
    'dispatch' => 18,
    'timer' => 19,
    'ease' => 20,
    'force' => 21,
    'polygon' => 22,
    'axis' => 23,
    'zoom' => 24,
    'drag' => 26,
    'brush' => 25,
    'fetch' => 27,
    'transition' => 28,
    'selection' => 29,
    _ => 0,
  };
  runApp(D3DemoApp(initialTab: tab));
}

/// Interactive showcase for the native Dart and Flutter D3 module ports.
class const D3DemoApp({
  /// Initial destination index (`0` = Color, `1` = Interpolate,
  /// `2` = Chromatic, `3` = Path, `4` = Shape, `5` = Format, `6` = Array,
  /// `7` = Contour, `8` = Quadtree, `9` = Hierarchy, `10` = Chord,
  /// `11` = Delaunay, `12` = Time, `13` = Time Format, `14` = Random,
  /// `15` = Geo, `16` = DSV, `17` = Scale, `18` = Dispatch, `19` = Timer,
  /// `20` = Ease, `21` = Force, `22` = Polygon, `23` = Axis, `24` = Zoom,
  /// `25` = Brush, `26` = Drag, `27` = Fetch, `28` = Transition,
  /// `29` = Selection).
  final int initialTab = 0,
  super.key,
}) extends StatefulWidget {
  /// Creates the demo app starting on [initialTab] (`0..29`).
  this;

  @override
  State<D3DemoApp> createState() => _D3DemoAppState();
}

class _D3DemoAppState() extends State<D3DemoApp> {
  final GlobalKey _bodyKey = GlobalKey();
  late int _index = widget.initialTab.clamp(0, 29);

  // The pages that were shown once. The stack builds a page at its first
  // visit and keeps it after that.
  late final Set<int> _visited = {_index};
  ThemeMode _themeMode = ThemeMode.light;

  static const _destinations = <(String, String, IconData, IconData)>[
    ('Color', 'd3-color', Icons.palette_outlined, Icons.palette),
    (
      'Interpolate',
      'd3-interpolate',
      Icons.animation_outlined,
      Icons.animation,
    ),
    (
      'Chromatic',
      'd3-scale-chromatic',
      Icons.gradient_outlined,
      Icons.gradient,
    ),
    ('Path', 'd3-path', Icons.timeline_outlined, Icons.timeline),
    ('Shape', 'd3-shape', Icons.pie_chart_outline, Icons.pie_chart),
    ('Format', 'd3-format', Icons.pin_outlined, Icons.pin),
    ('Array', 'd3-array', Icons.bar_chart_outlined, Icons.bar_chart),
    ('Contour', 'd3-contour', Icons.terrain_outlined, Icons.terrain),
    ('Quadtree', 'd3-quadtree', Icons.grid_4x4_outlined, Icons.grid_4x4),
    (
      'Hierarchy',
      'd3-hierarchy',
      Icons.account_tree_outlined,
      Icons.account_tree,
    ),
    ('Chord', 'd3-chord', Icons.donut_large_outlined, Icons.donut_large),
    ('Delaunay', 'd3-delaunay', Icons.hub_outlined, Icons.hub),
    ('Time', 'd3-time', Icons.schedule_outlined, Icons.schedule),
    ('TimeFmt', 'd3-time-format', Icons.event_note_outlined, Icons.event_note),
    ('Random', 'd3-random', Icons.casino_outlined, Icons.casino),
    ('Geo', 'd3-geo', Icons.public_outlined, Icons.public),
    ('DSV', 'd3-dsv', Icons.table_chart_outlined, Icons.table_chart),
    ('Scale', 'd3-scale', Icons.linear_scale_outlined, Icons.linear_scale),
    ('Dispatch', 'd3-dispatch', Icons.bolt_outlined, Icons.bolt),
    ('Timer', 'd3-timer', Icons.timer_outlined, Icons.timer),
    ('Ease', 'd3-ease', Icons.show_chart_outlined, Icons.show_chart),
    ('Force', 'd3-force', Icons.scatter_plot_outlined, Icons.scatter_plot),
    ('Polygon', 'd3-polygon', Icons.polyline_outlined, Icons.polyline),
    ('Axis', 'd3-axis', Icons.straighten_outlined, Icons.straighten),
    ('Zoom', 'd3-zoom', Icons.zoom_in_outlined, Icons.zoom_in),
    ('Brush', 'd3-brush', Icons.crop_free_outlined, Icons.crop_free),
    ('Drag', 'd3-drag', Icons.touch_app_outlined, Icons.touch_app),
    ('Fetch', 'd3-fetch', Icons.cloud_download_outlined, Icons.cloud_download),
    (
      'Transition',
      'd3-transition',
      Icons.play_circle_outline,
      Icons.play_circle,
    ),
    ('Selection', 'd3-selection', Icons.select_all_outlined, Icons.select_all),
  ];

  static const _pages = <Widget>[
    ColorDemoPage(),
    InterpolateDemoPage(),
    ChromaticDemoPage(),
    PathDemoPage(),
    ShapeDemoPage(),
    FormatDemoPage(),
    ArrayDemoPage(),
    ContourDemoPage(),
    QuadtreeDemoPage(),
    HierarchyDemoPage(),
    ChordDemoPage(),
    DelaunayDemoPage(),
    TimeDemoPage(),
    TimeFormatDemoPage(),
    RandomDemoPage(),
    GeoDemoPage(),
    DsvDemoPage(),
    ScaleDemoPage(),
    DispatchDemoPage(),
    TimerDemoPage(),
    EaseDemoPage(),
    ForceDemoPage(),
    PolygonDemoPage(),
    AxisDemoPage(),
    ZoomDemoPage(),
    BrushDemoPage(),
    DragDemoPage(),
    FetchDemoPage(),
    TransitionDemoPage(),
    SelectionDemoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6D28D9)),
    );
    final darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8B5CF6),
        brightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      title: 'D3 for Flutter',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;
          final body = IndexedStack(
            key: _bodyKey,
            index: _index,
            children: [
              // A hidden page keeps its state but stops its animations: the
              // IndexedStack gives its hidden children no TickerMode.
              for (final (i, page) in _pages.indexed)
                TickerMode(
                  enabled: i == _index,
                  child: _visited.contains(i)
                      ? DevicePixelScroll(child: page)
                      : const SizedBox.shrink(),
                ),
            ],
          );
          final (_, pkg, _, _) = _destinations[_index];

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  const Text('D3 for Flutter'),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      pkg,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: _themeMode == ThemeMode.dark
                      ? 'Switch to light theme'
                      : 'Switch to dark theme',
                  icon: Icon(
                    _themeMode == ThemeMode.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _themeMode = _themeMode == ThemeMode.dark
                          ? ThemeMode.light
                          : ThemeMode.dark;
                    });
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: wide
                ? Row(
                    children: [
                      LayoutBuilder(
                        builder: (context, railConstraints) =>
                            SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: railConstraints.maxHeight,
                                ),
                                child: IntrinsicHeight(
                                  child: NavigationRail(
                                    selectedIndex: _index,
                                    labelType: NavigationRailLabelType.all,
                                    onDestinationSelected: (i) => setState(
                                      () => _visited.add(_index = i),
                                    ),
                                    destinations: [
                                      for (final (label, _, icon, active)
                                          in _destinations)
                                        NavigationRailDestination(
                                          icon: Icon(icon),
                                          selectedIcon: Icon(active),
                                          label: Text(label),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  )
                : body,
            bottomNavigationBar: wide
                ? null
                : NavigationBar(
                    selectedIndex: _index,
                    onDestinationSelected: (i) =>
                        setState(() => _visited.add(_index = i)),
                    destinations: [
                      for (final (label, _, icon, active) in _destinations)
                        NavigationDestination(
                          icon: Icon(icon),
                          selectedIcon: Icon(active),
                          label: label,
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
