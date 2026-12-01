// Original code, not ported from D3: core data models for the D3 Gallery app.

import 'package:material_ui/material_ui.dart';

/// Official category taxonomy of the Observable D3 Gallery
/// (`https://observablehq.com/@d3/gallery`).
enum GalleryCategory(
  /// Stable URL query-parameter identifier (e.g. `bars`, `hierarchies`).
  final String id,

  /// Display title shown in the sidebar and section headers.
  final String title,

  /// Concise description displayed under the section header.
  final String description,

  /// Outlined icon for unselected navigation items.
  final IconData icon,

  /// Filled icon for selected navigation items.
  final IconData selectedIcon,
) {
  /// Dynamic transitions, storytelling sequences, and timed motion.
  animation(
    'animation',
    'Animation',
    'Dynamic transitions, storytelling sequences, and timed motion.',
    Icons.play_circle_outline,
    Icons.play_circle,
  ),

  /// Panning, zooming, brushing, dragging, and pointer-driven exploration.
  interaction(
    'interaction',
    'Interaction',
    'Panning, zooming, brushing, dragging, and pointer-driven exploration.',
    Icons.touch_app_outlined,
    Icons.touch_app,
  ),

  /// Distributions, contours, density estimation, and statistical layouts.
  analysis(
    'analysis',
    'Analysis',
    'Distributions, contours, density estimation, and statistical layouts.',
    Icons.analytics_outlined,
    Icons.analytics,
  ),

  /// Trees, treemaps, sunbursts, icicles, and circle packing.
  hierarchies(
    'hierarchies',
    'Hierarchies',
    'Trees, treemaps, sunbursts, icicles, and circle packing.',
    Icons.account_tree_outlined,
    Icons.account_tree,
  ),

  /// Force-directed graphs, chord diagrams, arc diagrams, and flows.
  networks(
    'networks',
    'Networks',
    'Force-directed graphs, chord diagrams, arc diagrams, and flows.',
    Icons.hub_outlined,
    Icons.hub,
  ),

  /// Bar charts, grouped and stacked bars, and diverging comparisons.
  bars(
    'bars',
    'Bars',
    'Categorical comparisons using vertical, horizontal, and stacked bars.',
    Icons.bar_chart_outlined,
    Icons.bar_chart,
  ),

  /// Time series, multi-line charts, slope charts, and candlesticks.
  lines(
    'lines',
    'Lines',
    'Sequential and time-series data plotted along continuous curves.',
    Icons.show_chart_outlined,
    Icons.show_chart,
  ),

  /// Area charts, stacked areas, streamgraphs, and horizon charts.
  areas(
    'areas',
    'Areas',
    'Filled regions emphasizing cumulative volume and composition over time.',
    Icons.area_chart_outlined,
    Icons.area_chart,
  ),

  /// Scatterplots, dot plots, bubble charts, beeswarms, and spike maps.
  dots(
    'dots',
    'Dots',
    'Scatterplots, dot plots, beeswarms, and proportional bubble charts.',
    Icons.scatter_plot_outlined,
    Icons.scatter_plot,
  ),

  /// Pie and donut charts, radial areas, and polar layouts.
  radial(
    'radial',
    'Radial',
    'Circular and polar layouts for part-to-whole and periodic data.',
    Icons.donut_large_outlined,
    Icons.donut_large,
  ),

  /// Axes, inline labels, legends, tooltips, and reference overlays.
  annotation(
    'annotation',
    'Annotation',
    'Direct labeling, axes, callouts, and visual context for charts.',
    Icons.label_outline,
    Icons.label,
  ),

  /// Geographic projections, globes, choropleths, and cartograms.
  maps(
    'maps',
    'Maps',
    'Geographic projections, spherical geometry, and graticules.',
    Icons.public_outlined,
    Icons.public,
  ),

  /// Visual essays and geometric algorithm explorations.
  essays(
    'essays',
    'Essays',
    'Interactive explanations of algorithms, perception, and comparison.',
    Icons.menu_book_outlined,
    Icons.menu_book,
  ),

  /// Creative coding, tessellations, simulations, and generative geometry.
  fun(
    'fun',
    'Just for fun',
    'Creative coding, tessellations, simulations, and generative geometry.',
    Icons.auto_awesome_outlined,
    Icons.auto_awesome,
  );

  /// Looks up a category by its URL [id], or returns `null` when unknown.
  static GalleryCategory? tryById(String? id) {
    if (id == null) return null;
    final normalized = id.trim().toLowerCase();
    for (final category in GalleryCategory.values) {
      if (category.id == normalized) return category;
    }
    return null;
  }
}

/// Metadata and builders for one visualization in the D3 Gallery.
@immutable
final class const GalleryChartEntry({
  /// Unique URL-safe slug (e.g. `'bar-chart'`, `'streamgraph'`).
  required final String slug,

  /// Display title shown on the gallery card and detail header.
  required final String title,

  /// Concise one-line description of what the visualization shows.
  required final String subtitle,

  /// Observable D3 Gallery category this visualization belongs to.
  required final GalleryCategory category,

  /// Upstream Observable notebook path (e.g. `'@d3/bar-chart/2'`).
  required final String observablePath,

  /// Asset path to the Dart source file of this chart, relative to the
  /// `apps/d3_gallery` package (e.g. `'lib/src/charts/bar_chart.dart'`).
  required final String sourceFile,

  /// Native D3 module ports used by this chart
  /// (e.g. `['d3-scale', 'd3-axis']`).
  required final List<String> modules,

  /// Builds the lightweight miniature preview painted inside the gallery card.
  required final WidgetBuilder thumbnailBuilder,

  /// Builds the full interactive visualization view.
  required final WidgetBuilder pageBuilder,
}) {
  /// Creates an immutable [GalleryChartEntry].
  this;

  /// Full reference URL on Observable (`https://observablehq.com/...`).
  String get observableUrl => 'https://observablehq.com/$observablePath';

  /// Whether this entry matches the free-text [query].
  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q)) return true;
    if (subtitle.toLowerCase().contains(q)) return true;
    if (slug.toLowerCase().contains(q)) return true;
    if (category.title.toLowerCase().contains(q)) return true;
    for (final module in modules) {
      if (module.toLowerCase().contains(q)) return true;
    }
    return false;
  }
}
