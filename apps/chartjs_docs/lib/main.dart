// Original code, not ported from Chart.js: the entry of the docs site.

import 'package:chartjs_docs/examples/line_examples.dart';
import 'package:chartjs_docs/pages/area_chart_page.dart';
import 'package:chartjs_docs/pages/bar_chart_page.dart';
import 'package:chartjs_docs/pages/bubble_chart_page.dart';
import 'package:chartjs_docs/pages/doughnut_chart_page.dart';
import 'package:chartjs_docs/pages/line_chart_page.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_page.dart';
import 'package:chartjs_docs/pages/migrate_area_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_area_shadcn_page.dart';
import 'package:chartjs_docs/pages/migrate_area_syncfusion_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_apexcharts_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_fl_chart_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_graphic_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_shadcn_page.dart';
import 'package:chartjs_docs/pages/migrate_bar_syncfusion_page.dart';
import 'package:chartjs_docs/pages/migrate_bubble_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_bubble_syncfusion_page.dart';
import 'package:chartjs_docs/pages/migrate_doughnut_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_doughnut_shadcn_page.dart';
import 'package:chartjs_docs/pages/migrate_doughnut_syncfusion_page.dart';
import 'package:chartjs_docs/pages/migrate_fl_chart_page.dart';
import 'package:chartjs_docs/pages/migrate_graphic_page.dart';
import 'package:chartjs_docs/pages/migrate_mixed_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_polar_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_radar_shadcn_page.dart';
import 'package:chartjs_docs/pages/migrate_scatter_apexcharts_js_page.dart';
import 'package:chartjs_docs/pages/migrate_shadcn_page.dart';
import 'package:chartjs_docs/pages/migrate_syncfusion_page.dart';
import 'package:chartjs_docs/pages/mixed_chart_page.dart';
import 'package:chartjs_docs/pages/polar_chart_page.dart';
import 'package:chartjs_docs/pages/radar_chart_page.dart';
import 'package:chartjs_docs/pages/scatter_chart_page.dart';
import 'package:chartjs_docs/pages/zoom_plugin_page.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/docs_theme.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  registerCharts();
  runApp(DocsApp(sources: CodeSources.assets()));
}

/// The pages of the site, in navigation order. Each chart type is a group:
/// its docs page, then its migration pages. The first page is the home page
/// and the page of an unknown route.
final List<DocPageLink> docPages = [
  const DocPageLink(
    route: '/charts/line',
    group: 'Line chart',
    navLabel: Text('Line chart'),
    icon: Icons.show_chart,
    build: lineChartPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/fl_chart',
    group: 'Line chart',
    navLabel: Text('From fl_chart'),
    icon: Icons.swap_horiz,
    build: flChartMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/graphic',
    group: 'Line chart',
    navLabel: Text('From Graphic'),
    icon: Icons.swap_horiz,
    build: graphicMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/syncfusion',
    group: 'Line chart',
    navLabel: Text('From Syncfusion'),
    icon: Icons.swap_horiz,
    build: syncfusionMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/apexcharts',
    group: 'Line chart',
    navLabel: Text('From apexcharts_flutter'),
    icon: Icons.swap_horiz,
    build: apexChartsMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/apexcharts_js',
    group: 'Line chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/line/migrate/shadcn',
    group: 'Line chart',
    navLabel: Text('From shadcn/ui'),
    icon: Icons.swap_horiz,
    build: shadcnMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar',
    group: 'Bar chart',
    navLabel: Text('Bar chart'),
    icon: Icons.bar_chart,
    build: barChartPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/fl_chart',
    group: 'Bar chart',
    navLabel: Text('From fl_chart'),
    icon: Icons.swap_horiz,
    build: flChartBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/graphic',
    group: 'Bar chart',
    navLabel: Text('From Graphic'),
    icon: Icons.swap_horiz,
    build: graphicBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/syncfusion',
    group: 'Bar chart',
    navLabel: Text('From Syncfusion'),
    icon: Icons.swap_horiz,
    build: syncfusionBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/apexcharts',
    group: 'Bar chart',
    navLabel: Text('From apexcharts_flutter'),
    icon: Icons.swap_horiz,
    build: apexChartsBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/apexcharts_js',
    group: 'Bar chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bar/migrate/shadcn',
    group: 'Bar chart',
    navLabel: Text('From shadcn/ui'),
    icon: Icons.swap_horiz,
    build: shadcnBarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/area',
    group: 'Area chart',
    navLabel: Text('Area chart'),
    icon: Icons.area_chart,
    build: areaChartPage,
  ),
  const DocPageLink(
    route: '/charts/area/migrate/syncfusion',
    group: 'Area chart',
    navLabel: Text('From Syncfusion'),
    icon: Icons.swap_horiz,
    build: syncfusionAreaMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/area/migrate/apexcharts_js',
    group: 'Area chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsAreaMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/area/migrate/shadcn',
    group: 'Area chart',
    navLabel: Text('From shadcn/ui'),
    icon: Icons.swap_horiz,
    build: shadcnAreaMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bubble',
    group: 'Bubble chart',
    navLabel: Text('Bubble chart'),
    icon: Icons.bubble_chart,
    build: bubbleChartPage,
  ),
  const DocPageLink(
    route: '/charts/bubble/migrate/syncfusion',
    group: 'Bubble chart',
    navLabel: Text('From Syncfusion'),
    icon: Icons.swap_horiz,
    build: syncfusionBubbleMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/bubble/migrate/apexcharts_js',
    group: 'Bubble chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsBubbleMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/doughnut',
    group: 'Doughnut and pie chart',
    navLabel: Text('Doughnut and pie chart'),
    icon: Icons.donut_large,
    build: doughnutChartPage,
  ),
  const DocPageLink(
    route: '/charts/doughnut/migrate/shadcn',
    group: 'Doughnut and pie chart',
    navLabel: Text('From shadcn/ui'),
    icon: Icons.swap_horiz,
    build: shadcnPieMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/doughnut/migrate/apexcharts_js',
    group: 'Doughnut and pie chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsPieMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/doughnut/migrate/syncfusion',
    group: 'Doughnut and pie chart',
    navLabel: Text('From Syncfusion'),
    icon: Icons.swap_horiz,
    build: syncfusionPieMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/mixed',
    group: 'Mixed chart',
    navLabel: Text('Mixed chart'),
    icon: Icons.insights,
    build: mixedChartPage,
  ),
  const DocPageLink(
    route: '/charts/mixed/migrate/apexcharts_js',
    group: 'Mixed chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsMixedMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/polar',
    group: 'Polar area chart',
    navLabel: Text('Polar area chart'),
    icon: Icons.pie_chart_outline,
    build: polarChartPage,
  ),
  const DocPageLink(
    route: '/charts/polar/migrate/apexcharts_js',
    group: 'Polar area chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsPolarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/radar',
    group: 'Radar chart',
    navLabel: Text('Radar chart'),
    icon: Icons.radar,
    build: radarChartPage,
  ),
  const DocPageLink(
    route: '/charts/radar/migrate/shadcn',
    group: 'Radar chart',
    navLabel: Text('From shadcn/ui'),
    icon: Icons.swap_horiz,
    build: shadcnRadarMigrationPage,
  ),
  const DocPageLink(
    route: '/charts/scatter',
    group: 'Scatter chart',
    navLabel: Text('Scatter chart'),
    icon: Icons.scatter_plot,
    build: scatterChartPage,
  ),
  const DocPageLink(
    route: '/charts/scatter/migrate/apexcharts_js',
    group: 'Scatter chart',
    navLabel: Text('From ApexCharts.js'),
    icon: Icons.swap_horiz,
    build: apexJsScatterMigrationPage,
  ),
  const DocPageLink(
    route: '/plugins/zoom',
    group: 'Awesome plugins',
    navLabel: Text('Zoom and pan'),
    icon: Icons.zoom_in,
    build: zoomPluginPage,
  ),
];

/// The old addresses of the pages that moved, so that a saved link still
/// opens its page.
const Map<String, String> movedRoutes = {
  '/migrate/fl_chart': '/charts/line/migrate/fl_chart',
  '/migrate/graphic': '/charts/line/migrate/graphic',
  '/migrate/syncfusion': '/charts/line/migrate/syncfusion',
};

/// The documentation site.
class const DocsApp({
  /// The source files of the code panels.
  required final CodeSources sources,

  /// The first route, or the route of the browser address.
  final String? initialRoute,
  super.key,
}) extends StatelessWidget {
  /// Creates the site with the source files [sources].
  this;

  Route<void> _route(RouteSettings settings) {
    final name = movedRoutes[settings.name] ?? settings.name;
    final page = docPages.firstWhere(
      (page) => page.route == name,
      orElse: () => docPages.first,
    );
    final content = page.build();
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: page.route),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => Title(
        title: '${content.tabTitle} · Chart.js for Flutter',
        color: DocColors.primary,
        child: DocPage(
          key: ValueKey(page.route),
          content: content,
          sources: sources,
          pages: docPages,
          route: page.route,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chart.js for Flutter',
    debugShowCheckedModeBanner: false,
    theme: docsTheme(),
    initialRoute: initialRoute,
    onGenerateRoute: _route,
    // The address `#/charts/bar` opens that page alone, with no page below
    // it.
    onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
  );
}
