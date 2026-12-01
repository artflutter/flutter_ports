// Original code, not ported from D3: central catalog of D3 Gallery examples.

import 'package:d3_gallery/src/catalog/bars_catalog.dart';
import 'package:d3_gallery/src/catalog/radial_catalog.dart';
import 'package:d3_gallery/src/charts/bar_chart_race_chart.dart';
import 'package:d3_gallery/src/charts/dots/scatterplot_chart.dart';
import 'package:d3_gallery/src/charts/essays/d3_pack_enclose_chart.dart';
import 'package:d3_gallery/src/charts/force_graph_chart.dart';
import 'package:d3_gallery/src/charts/inline_labels_chart.dart';
import 'package:d3_gallery/src/charts/line_chart.dart';
import 'package:d3_gallery/src/charts/streamgraph_chart.dart';
import 'package:d3_gallery/src/charts/treemap_chart.dart';
import 'package:d3_gallery/src/charts/volcano_contours_chart.dart';
import 'package:d3_gallery/src/charts/voronoi_chart.dart';
import 'package:d3_gallery/src/charts/world_map_chart.dart';
import 'package:d3_gallery/src/charts/zoomable_scatterplot_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Ordered registry of visualizations in the D3 Gallery, covering all 14
/// categories of `https://observablehq.com/@d3/gallery`.
final List<GalleryChartEntry> galleryCatalog = _buildCatalog();

/// Looks up a [GalleryChartEntry] by its URL [slug], or returns `null`.
GalleryChartEntry? galleryEntryBySlug(String? slug) {
  if (slug == null) return null;
  final normalized = slug.trim().toLowerCase();
  for (final entry in galleryCatalog) {
    if (entry.slug == normalized) return entry;
  }
  return null;
}

List<GalleryChartEntry> _buildCatalog() {
  late final GalleryChartEntry barChartRace;
  late final GalleryChartEntry zoomableScatterplot;
  late final GalleryChartEntry volcanoContours;
  late final GalleryChartEntry treemap;
  late final GalleryChartEntry forceGraph;
  late final GalleryChartEntry lineChart;
  late final GalleryChartEntry streamgraph;
  late final GalleryChartEntry scatterplot;
  late final GalleryChartEntry inlineLabels;
  late final GalleryChartEntry worldMap;
  late final GalleryChartEntry packEnclose;
  late final GalleryChartEntry voronoi;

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

  zoomableScatterplot = GalleryChartEntry(
    slug: 'zoomable-scatterplot',
    title: 'Zoomable scatterplot',
    subtitle:
        'Pan and zoom 2D points with live rescaled X/Y axes and gridlines.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/zoomable-scatterplot',
    sourceFile: 'lib/src/charts/zoomable_scatterplot_chart.dart',
    modules: const ['d3-zoom', 'd3-scale', 'd3-axis', 'd3-random'],
    thumbnailBuilder: (_) => const ZoomableScatterplotThumbnail(),
    pageBuilder: (_) => ZoomableScatterplotPage(entry: zoomableScatterplot),
  );

  volcanoContours = GalleryChartEntry(
    slug: 'volcano-contours',
    title: 'Volcano contours',
    subtitle: 'Marching-squares elevation isolines with perceptual colormaps.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/volcano-contours/2',
    sourceFile: 'lib/src/charts/volcano_contours_chart.dart',
    modules: const ['d3-contour', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const VolcanoContoursThumbnail(),
    pageBuilder: (_) => VolcanoContoursPage(entry: volcanoContours),
  );

  treemap = GalleryChartEntry(
    slug: 'treemap',
    title: 'Treemap',
    subtitle:
        'Nested area-proportional rectangles with switchable tiling layouts.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/treemap/2',
    sourceFile: 'lib/src/charts/treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const TreemapThumbnail(),
    pageBuilder: (_) => TreemapPage(entry: treemap),
  );

  forceGraph = GalleryChartEntry(
    slug: 'force-directed-graph',
    title: 'Force-directed graph',
    subtitle:
        'Interactive physics network with draggable nodes and charge tuning.',
    category: GalleryCategory.networks,
    observablePath: '@d3/force-directed-graph/2',
    sourceFile: 'lib/src/charts/force_graph_chart.dart',
    modules: const ['d3-force', 'd3-timer', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ForceGraphThumbnail(),
    pageBuilder: (_) => ForceGraphPage(entry: forceGraph),
  );

  lineChart = GalleryChartEntry(
    slug: 'line-chart',
    title: 'Line chart',
    subtitle:
        'UTC time-series curve with interactive d3-array bisector crosshair.',
    category: GalleryCategory.lines,
    observablePath: '@d3/line-chart/2',
    sourceFile: 'lib/src/charts/line_chart.dart',
    modules: const [
      'd3-shape',
      'd3-scale',
      'd3-axis',
      'd3-array',
      'd3-time-format',
    ],
    thumbnailBuilder: (_) => const LineChartThumbnail(),
    pageBuilder: (_) => LineChartPage(entry: lineChart),
  );

  streamgraph = GalleryChartEntry(
    slug: 'streamgraph',
    title: 'Streamgraph',
    subtitle:
        'Layered wavy area stack with wiggle, silhouette, and 100% offsets.',
    category: GalleryCategory.areas,
    observablePath: '@d3/streamgraph/2',
    sourceFile: 'lib/src/charts/streamgraph_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StreamgraphThumbnail(),
    pageBuilder: (_) => StreamgraphPage(entry: streamgraph),
  );

  scatterplot = GalleryChartEntry(
    slug: 'scatterplot',
    title: 'Scatterplot',
    subtitle: 'Car fuel economy vs. horsepower with labeled points and hover.',
    category: GalleryCategory.dots,
    observablePath: '@d3/scatterplot/2',
    sourceFile: 'lib/src/charts/dots/scatterplot_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const ScatterplotThumbnail(),
    pageBuilder: (_) => ScatterplotPage(entry: scatterplot),
  );

  inlineLabels = GalleryChartEntry(
    slug: 'inline-labels',
    title: 'Inline labels',
    subtitle:
        'Multi-series line chart with direct inline value pills and tags.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/inline-labels/2',
    sourceFile: 'lib/src/charts/inline_labels_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const InlineLabelsThumbnail(),
    pageBuilder: (_) => InlineLabelsPage(entry: inlineLabels),
  );

  worldMap = GalleryChartEntry(
    slug: 'world-map',
    title: 'World map',
    subtitle:
        'Interactive spherical projections with rotatable orthographic globe.',
    category: GalleryCategory.maps,
    observablePath: '@d3/world-map',
    sourceFile: 'lib/src/charts/world_map_chart.dart',
    modules: const ['d3-geo', 'd3-path'],
    thumbnailBuilder: (_) => const WorldMapThumbnail(),
    pageBuilder: (_) => WorldMapPage(entry: worldMap),
  );

  packEnclose = GalleryChartEntry(
    slug: 'd3-packenclose',
    title: 'd3.packEnclose',
    subtitle: 'Interactive smallest enclosing circle via Welzl algorithm.',
    category: GalleryCategory.essays,
    observablePath: '@d3/d3-packenclose',
    sourceFile: 'lib/src/charts/essays/d3_pack_enclose_chart.dart',
    modules: const ['d3-hierarchy', 'd3-random'],
    thumbnailBuilder: (_) => const PackEncloseThumbnail(),
    pageBuilder: (_) => PackEnclosePage(entry: packEnclose),
  );

  voronoi = GalleryChartEntry(
    slug: 'voronoi-diagram',
    title: 'Voronoi diagram',
    subtitle:
        'Pointer-tracked nearest-site tessellation and Delaunay triangulation.',
    category: GalleryCategory.fun,
    observablePath: '@d3/delaunay-find',
    sourceFile: 'lib/src/charts/voronoi_chart.dart',
    modules: const ['d3-delaunay', 'd3-random', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const VoronoiThumbnail(),
    pageBuilder: (_) => VoronoiPage(entry: voronoi),
  );

  return List<GalleryChartEntry>.unmodifiable([
    barChartRace,
    zoomableScatterplot,
    volcanoContours,
    treemap,
    forceGraph,
    ...buildBarsCatalog(),
    lineChart,
    streamgraph,
    scatterplot,
    ...buildRadialCatalog(),
    inlineLabels,
    worldMap,
    packEnclose,
    voronoi,
  ]);
}
