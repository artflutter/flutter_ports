// Original code, not ported from D3: Animation category catalog entries.

import 'package:d3_gallery/src/charts/animation/animated_treemap_chart.dart';
import 'package:d3_gallery/src/charts/animation/arc_tween_chart.dart';
import 'package:d3_gallery/src/charts/animation/collapsible_tree_chart.dart';
import 'package:d3_gallery/src/charts/animation/connected_scatterplot_chart.dart';
import 'package:d3_gallery/src/charts/animation/hierarchical_bar_chart.dart';
import 'package:d3_gallery/src/charts/animation/icelandic_population_chart.dart';
import 'package:d3_gallery/src/charts/animation/orthographic_to_equirectangular_chart.dart';
import 'package:d3_gallery/src/charts/animation/pie_chart_update_chart.dart';
import 'package:d3_gallery/src/charts/animation/scatterplot_tour_chart.dart';
import 'package:d3_gallery/src/charts/animation/smooth_zooming_chart.dart';
import 'package:d3_gallery/src/charts/animation/sortable_bar_chart.dart';
import 'package:d3_gallery/src/charts/animation/stacked_to_grouped_bars_chart.dart';
import 'package:d3_gallery/src/charts/animation/streamgraph_transitions_chart.dart';
import 'package:d3_gallery/src/charts/animation/temporal_force_directed_graph_chart.dart';
import 'package:d3_gallery/src/charts/animation/walmarts_growth_chart.dart';
import 'package:d3_gallery/src/charts/animation/wealth_health_of_nations_chart.dart';
import 'package:d3_gallery/src/charts/animation/world_tour_chart.dart';
import 'package:d3_gallery/src/charts/animation/zoom_to_bounding_box_chart.dart';
import 'package:d3_gallery/src/charts/animation/zoomable_circle_packing_chart.dart';
import 'package:d3_gallery/src/charts/animation/zoomable_icicle_chart.dart';
import 'package:d3_gallery/src/charts/animation/zoomable_sunburst_chart.dart';
import 'package:d3_gallery/src/charts/animation/zoomable_treemap_chart.dart';
import 'package:d3_gallery/src/charts/bar_chart_race_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Builds all 23 Animation category entries from the canonical Observable D3
/// Gallery (`https://observablehq.com/@d3/gallery`).
List<GalleryChartEntry> buildAnimationCatalog() {
  late final GalleryChartEntry animatedTreemap;
  late final GalleryChartEntry temporalForceGraph;
  late final GalleryChartEntry connectedScatterplot;
  late final GalleryChartEntry wealthHealthOfNations;
  late final GalleryChartEntry scatterplotTour;
  late final GalleryChartEntry barChartRace;
  late final GalleryChartEntry stackedToGroupedBars;
  late final GalleryChartEntry streamgraphTransitions;
  late final GalleryChartEntry smoothZooming;
  late final GalleryChartEntry zoomToBoundingBox;
  late final GalleryChartEntry orthographicToEquirectangular;
  late final GalleryChartEntry worldTour;
  late final GalleryChartEntry walmartsGrowth;
  late final GalleryChartEntry hierarchicalBarChart;
  late final GalleryChartEntry zoomableTreemap;
  late final GalleryChartEntry zoomableCirclePacking;
  late final GalleryChartEntry collapsibleTree;
  late final GalleryChartEntry zoomableIcicle;
  late final GalleryChartEntry zoomableSunburst;
  late final GalleryChartEntry sortableBarChart;
  late final GalleryChartEntry icelandicPopulation;
  late final GalleryChartEntry pieChartUpdate;
  late final GalleryChartEntry arcTween;

  animatedTreemap = GalleryChartEntry(
    slug: 'animated-treemap',
    title: 'Animated treemap',
    subtitle: 'Decadal US state populations smoothly morphing across regions.',
    category: GalleryCategory.animation,
    observablePath: '@d3/animated-treemap',
    sourceFile: 'lib/src/charts/animation/animated_treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-ease', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const AnimatedTreemapThumbnail(),
    pageBuilder: (_) => AnimatedTreemapPage(entry: animatedTreemap),
  );

  temporalForceGraph = GalleryChartEntry(
    slug: 'temporal-force-directed-graph',
    title: 'Temporal force-directed graph',
    subtitle:
        'Evolving network where nodes and links enter and exit over time.',
    category: GalleryCategory.animation,
    observablePath: '@d3/temporal-force-directed-graph',
    sourceFile:
        'lib/src/charts/animation/temporal_force_directed_graph_chart.dart',
    modules: const ['d3-force', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const TemporalForceDirectedGraphThumbnail(),
    pageBuilder: (_) =>
        TemporalForceDirectedGraphPage(entry: temporalForceGraph),
  );

  connectedScatterplot = GalleryChartEntry(
    slug: 'connected-scatterplot',
    title: 'Connected scatterplot',
    subtitle: 'Animated path reveal of US driving miles vs. gas prices.',
    category: GalleryCategory.animation,
    observablePath: '@d3/connected-scatterplot/2',
    sourceFile: 'lib/src/charts/animation/connected_scatterplot_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-ease'],
    thumbnailBuilder: (_) => const ConnectedScatterplotThumbnail(),
    pageBuilder: (_) => ConnectedScatterplotPage(entry: connectedScatterplot),
  );

  wealthHealthOfNations = GalleryChartEntry(
    slug: 'the-wealth-health-of-nations',
    title: 'The wealth & health of nations',
    subtitle: 'Hans Rosling animated Gapminder bubble trajectory (1800–2009).',
    category: GalleryCategory.animation,
    observablePath: '@mbostock/the-wealth-health-of-nations',
    sourceFile: 'lib/src/charts/animation/wealth_health_of_nations_chart.dart',
    modules: const ['d3-scale', 'd3-array', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const WealthHealthOfNationsThumbnail(),
    pageBuilder: (_) => WealthHealthOfNationsPage(entry: wealthHealthOfNations),
  );

  scatterplotTour = GalleryChartEntry(
    slug: 'scatterplot-tour',
    title: 'Scatterplot tour',
    subtitle: 'Smooth zoom-and-pan camera tour visiting clustered groups.',
    category: GalleryCategory.animation,
    observablePath: '@d3/scatterplot-tour',
    sourceFile: 'lib/src/charts/animation/scatterplot_tour_chart.dart',
    modules: const ['d3-interpolate', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const ScatterplotTourThumbnail(),
    pageBuilder: (_) => ScatterplotTourPage(entry: scatterplotTour),
  );

  barChartRace = GalleryChartEntry(
    slug: 'bar-chart-race',
    title: 'Bar chart race',
    subtitle:
        'Animated ranking transition over time with smooth rank interpolation.',
    category: GalleryCategory.animation,
    observablePath: '@d3/bar-chart-race',
    sourceFile: 'lib/src/charts/bar_chart_race_chart.dart',
    modules: const ['d3-ease', 'd3-interpolate', 'd3-scale', 'd3-format'],
    thumbnailBuilder: (_) => const BarChartRaceThumbnail(),
    pageBuilder: (_) => BarChartRacePage(entry: barChartRace),
  );

  stackedToGroupedBars = GalleryChartEntry(
    slug: 'stacked-to-grouped-bars',
    title: 'Stacked-to-grouped bars',
    subtitle:
        'Two-stage staggered transition between stacked and grouped bars.',
    category: GalleryCategory.animation,
    observablePath: '@d3/stacked-to-grouped-bars',
    sourceFile: 'lib/src/charts/animation/stacked_to_grouped_bars_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-ease'],
    thumbnailBuilder: (_) => const StackedToGroupedBarsThumbnail(),
    pageBuilder: (_) => StackedToGroupedBarsPage(entry: stackedToGroupedBars),
  );

  streamgraphTransitions = GalleryChartEntry(
    slug: 'streamgraph-transitions',
    title: 'Streamgraph transitions',
    subtitle: 'Wiggle-offset streamgraph smoothly morphing between waves.',
    category: GalleryCategory.animation,
    observablePath: '@d3/streamgraph-transitions',
    sourceFile: 'lib/src/charts/animation/streamgraph_transitions_chart.dart',
    modules: const ['d3-shape', 'd3-ease', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StreamgraphTransitionsThumbnail(),
    pageBuilder: (_) =>
        StreamgraphTransitionsPage(entry: streamgraphTransitions),
  );

  smoothZooming = GalleryChartEntry(
    slug: 'smooth-zooming',
    title: 'Smooth zooming',
    subtitle: 'van Wijk & Nuij optimal zoom-and-pan flights across points.',
    category: GalleryCategory.animation,
    observablePath: '@d3/smooth-zooming',
    sourceFile: 'lib/src/charts/animation/smooth_zooming_chart.dart',
    modules: const ['d3-interpolate', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const SmoothZoomingThumbnail(),
    pageBuilder: (_) => SmoothZoomingPage(entry: smoothZooming),
  );

  zoomToBoundingBox = GalleryChartEntry(
    slug: 'zoom-to-bounding-box',
    title: 'Zoom to bounding box',
    subtitle: 'Click any US state to smoothly frame its projected bounds.',
    category: GalleryCategory.animation,
    observablePath: '@d3/zoom-to-bounding-box',
    sourceFile: 'lib/src/charts/animation/zoom_to_bounding_box_chart.dart',
    modules: const ['d3-geo', 'd3-ease'],
    thumbnailBuilder: (_) => const ZoomToBoundingBoxThumbnail(),
    pageBuilder: (_) => ZoomToBoundingBoxPage(entry: zoomToBoundingBox),
  );

  orthographicToEquirectangular = GalleryChartEntry(
    slug: 'orthographic-to-equirectangular',
    title: 'Orthographic to equirectangular',
    subtitle: 'Continuous projection morph between globe and flat world map.',
    category: GalleryCategory.animation,
    observablePath: '@d3/orthographic-to-equirectangular',
    sourceFile:
        'lib/src/charts/animation/orthographic_to_equirectangular_chart.dart',
    modules: const ['d3-geo', 'd3-ease'],
    thumbnailBuilder: (_) => const OrthographicToEquirectangularThumbnail(),
    pageBuilder: (_) =>
        OrthographicToEquirectangularPage(entry: orthographicToEquirectangular),
  );

  worldTour = GalleryChartEntry(
    slug: 'world-tour',
    title: 'World tour',
    subtitle:
        'Versor-interpolated orthographic globe visiting world countries.',
    category: GalleryCategory.animation,
    observablePath: '@d3/world-tour',
    sourceFile: 'lib/src/charts/animation/world_tour_chart.dart',
    modules: const ['d3-geo', 'd3-ease'],
    thumbnailBuilder: (_) => const WorldTourThumbnail(),
    pageBuilder: (_) => WorldTourPage(entry: worldTour),
  );

  walmartsGrowth = GalleryChartEntry(
    slug: 'walmarts-growth',
    title: 'Walmart’s growth',
    subtitle: 'Chronological US map of store openings with expanding ripples.',
    category: GalleryCategory.animation,
    observablePath: '@d3/walmarts-growth',
    sourceFile: 'lib/src/charts/animation/walmarts_growth_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-ease'],
    thumbnailBuilder: (_) => const WalmartsGrowthThumbnail(),
    pageBuilder: (_) => WalmartsGrowthPage(entry: walmartsGrowth),
  );

  hierarchicalBarChart = GalleryChartEntry(
    slug: 'hierarchical-bar-chart',
    title: 'Hierarchical bar chart',
    subtitle: 'Drill-down horizontal bars with animated subtree transitions.',
    category: GalleryCategory.animation,
    observablePath: '@d3/hierarchical-bar-chart',
    sourceFile: 'lib/src/charts/animation/hierarchical_bar_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale', 'd3-axis', 'd3-ease'],
    thumbnailBuilder: (_) => const HierarchicalBarChartThumbnail(),
    pageBuilder: (_) => HierarchicalBarChartPage(entry: hierarchicalBarChart),
  );

  zoomableTreemap = GalleryChartEntry(
    slug: 'zoomable-treemap',
    title: 'Zoomable treemap',
    subtitle: 'Click nested groups to zoom into subtrees and climb via header.',
    category: GalleryCategory.animation,
    observablePath: '@d3/zoomable-treemap',
    sourceFile: 'lib/src/charts/animation/zoomable_treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-ease', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ZoomableTreemapThumbnail(),
    pageBuilder: (_) => ZoomableTreemapPage(entry: zoomableTreemap),
  );

  zoomableCirclePacking = GalleryChartEntry(
    slug: 'zoomable-circle-packing',
    title: 'Zoomable circle packing',
    subtitle: 'Click nested circles for smooth interpolateZoom camera flights.',
    category: GalleryCategory.animation,
    observablePath: '@d3/zoomable-circle-packing',
    sourceFile: 'lib/src/charts/animation/zoomable_circle_packing_chart.dart',
    modules: const ['d3-hierarchy', 'd3-interpolate', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ZoomableCirclePackingThumbnail(),
    pageBuilder: (_) => ZoomableCirclePackingPage(entry: zoomableCirclePacking),
  );

  collapsibleTree = GalleryChartEntry(
    slug: 'collapsible-tree',
    title: 'Collapsible tree',
    subtitle: 'Interactive tree expanding and collapsing subtrees smoothly.',
    category: GalleryCategory.animation,
    observablePath: '@d3/collapsible-tree',
    sourceFile: 'lib/src/charts/animation/collapsible_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-ease'],
    thumbnailBuilder: (_) => const CollapsibleTreeThumbnail(),
    pageBuilder: (_) => CollapsibleTreePage(entry: collapsibleTree),
  );

  zoomableIcicle = GalleryChartEntry(
    slug: 'zoomable-icicle',
    title: 'Zoomable icicle',
    subtitle: 'Horizontal partition diagram zooming smoothly into any branch.',
    category: GalleryCategory.animation,
    observablePath: '@d3/zoomable-icicle',
    sourceFile: 'lib/src/charts/animation/zoomable_icicle_chart.dart',
    modules: const ['d3-hierarchy', 'd3-ease', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ZoomableIcicleThumbnail(),
    pageBuilder: (_) => ZoomableIciclePage(entry: zoomableIcicle),
  );

  zoomableSunburst = GalleryChartEntry(
    slug: 'zoomable-sunburst',
    title: 'Zoomable sunburst',
    subtitle: 'Two-ring radial partition tweening angles and radii on click.',
    category: GalleryCategory.animation,
    observablePath: '@d3/zoomable-sunburst',
    sourceFile: 'lib/src/charts/animation/zoomable_sunburst_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-ease'],
    thumbnailBuilder: (_) => const ZoomableSunburstThumbnail(),
    pageBuilder: (_) => ZoomableSunburstPage(entry: zoomableSunburst),
  );

  sortableBarChart = GalleryChartEntry(
    slug: 'sortable-bar-chart',
    title: 'Sortable bar chart',
    subtitle: 'Staggered animated reordering of letter frequency bars.',
    category: GalleryCategory.animation,
    observablePath: '@d3/bar-chart-transitions/2',
    sourceFile: 'lib/src/charts/animation/sortable_bar_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-ease'],
    thumbnailBuilder: (_) => const SortableBarChartThumbnail(),
    pageBuilder: (_) => SortableBarChartPage(entry: sortableBarChart),
  );

  icelandicPopulation = GalleryChartEntry(
    slug: 'icelandic-population-by-age-1841-2019',
    title: 'Icelandic population by age, 1841–2019',
    subtitle: 'Animated cohort-colored age distribution across 178 years.',
    category: GalleryCategory.animation,
    observablePath: '@d3/icelandic-population-by-age-1841-2019',
    sourceFile: 'lib/src/charts/animation/icelandic_population_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const IcelandicPopulationThumbnail(),
    pageBuilder: (_) => IcelandicPopulationPage(entry: icelandicPopulation),
  );

  pieChartUpdate = GalleryChartEntry(
    slug: 'pie-chart-update',
    title: 'Pie chart update',
    subtitle: 'Smooth angular arc tweening across changing categorical slices.',
    category: GalleryCategory.animation,
    observablePath: '@d3/pie-chart-update',
    sourceFile: 'lib/src/charts/animation/pie_chart_update_chart.dart',
    modules: const ['d3-shape', 'd3-ease', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const PieChartUpdateThumbnail(),
    pageBuilder: (_) => PieChartUpdatePage(entry: pieChartUpdate),
  );

  arcTween = GalleryChartEntry(
    slug: 'arc-tween',
    title: 'Arc tween',
    subtitle: 'Classic radial gauge smoothly interpolating arc end angles.',
    category: GalleryCategory.animation,
    observablePath: '@d3/arc-tween',
    sourceFile: 'lib/src/charts/animation/arc_tween_chart.dart',
    modules: const ['d3-shape', 'd3-ease'],
    thumbnailBuilder: (_) => const ArcTweenThumbnail(),
    pageBuilder: (_) => ArcTweenPage(entry: arcTween),
  );

  return [
    animatedTreemap,
    temporalForceGraph,
    connectedScatterplot,
    wealthHealthOfNations,
    scatterplotTour,
    barChartRace,
    stackedToGroupedBars,
    streamgraphTransitions,
    smoothZooming,
    zoomToBoundingBox,
    orthographicToEquirectangular,
    worldTour,
    walmartsGrowth,
    hierarchicalBarChart,
    zoomableTreemap,
    zoomableCirclePacking,
    collapsibleTree,
    zoomableIcicle,
    zoomableSunburst,
    sortableBarChart,
    icelandicPopulation,
    pieChartUpdate,
    arcTween,
  ];
}
