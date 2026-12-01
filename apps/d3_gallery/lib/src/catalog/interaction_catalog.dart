// Original code, not ported from D3: Interaction category catalog entries.

import 'package:d3_gallery/src/charts/interaction/brushable_scatterplot_chart.dart';
import 'package:d3_gallery/src/charts/interaction/brushable_scatterplot_matrix_chart.dart';
import 'package:d3_gallery/src/charts/interaction/index_chart.dart';
import 'package:d3_gallery/src/charts/interaction/pannable_chart.dart';
import 'package:d3_gallery/src/charts/interaction/seamless_zoomable_map_tiles_chart.dart';
import 'package:d3_gallery/src/charts/interaction/sequences_sunburst_chart.dart';
import 'package:d3_gallery/src/charts/interaction/versor_dragging_chart.dart';
import 'package:d3_gallery/src/charts/interaction/zoomable_area_chart.dart';
import 'package:d3_gallery/src/charts/interaction/zoomable_bar_chart.dart';
import 'package:d3_gallery/src/charts/zoomable_scatterplot_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Builds all 9 canonical Interaction category entries from the Observable D3
/// Gallery plus the bonus Zoomable scatterplot example.
List<GalleryChartEntry> buildInteractionCatalog() {
  late final GalleryChartEntry versorDragging;
  late final GalleryChartEntry indexChart;
  late final GalleryChartEntry sequencesSunburst;
  late final GalleryChartEntry brushableScatterplot;
  late final GalleryChartEntry brushableScatterplotMatrix;
  late final GalleryChartEntry pannableChart;
  late final GalleryChartEntry zoomableAreaChart;
  late final GalleryChartEntry zoomableBarChart;
  late final GalleryChartEntry seamlessZoomableMapTiles;
  late final GalleryChartEntry zoomableScatterplot;

  versorDragging = GalleryChartEntry(
    slug: 'versor-dragging',
    title: 'Versor dragging',
    subtitle:
        'Quaternion spherical globe dragging with smooth 3-axis rotation.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/versor-dragging',
    sourceFile: 'lib/src/charts/interaction/versor_dragging_chart.dart',
    modules: const ['d3-geo', 'd3-path'],
    thumbnailBuilder: (_) => const VersorDraggingThumbnail(),
    pageBuilder: (_) => VersorDraggingPage(entry: versorDragging),
  );

  indexChart = GalleryChartEntry(
    slug: 'index-chart',
    title: 'Index chart',
    subtitle: 'Multi-stock returns dynamically normalized to 1× at the cursor.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/index-chart/2',
    sourceFile: 'lib/src/charts/interaction/index_chart.dart',
    modules: const ['d3-scale', 'd3-shape', 'd3-array', 'd3-axis'],
    thumbnailBuilder: (_) => const IndexChartThumbnail(),
    pageBuilder: (_) => IndexChartPage(entry: indexChart),
  );

  sequencesSunburst = GalleryChartEntry(
    slug: 'sequences-sunburst',
    title: 'Sequences sunburst',
    subtitle: 'Interactive clickstream sunburst with live breadcrumb trail.',
    category: GalleryCategory.interaction,
    observablePath: '@kerryrodden/sequences-sunburst',
    sourceFile: 'lib/src/charts/interaction/sequences_sunburst_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-scale'],
    thumbnailBuilder: (_) => const SequencesSunburstThumbnail(),
    pageBuilder: (_) => SequencesSunburstPage(entry: sequencesSunburst),
  );

  brushableScatterplot = GalleryChartEntry(
    slug: 'brushable-scatterplot',
    title: 'Brushable scatterplot',
    subtitle: '2D rectangular brush selection with live summary statistics.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/brushable-scatterplot',
    sourceFile: 'lib/src/charts/interaction/brushable_scatterplot_chart.dart',
    modules: const ['d3-brush', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const BrushableScatterplotThumbnail(),
    pageBuilder: (_) => BrushableScatterplotPage(entry: brushableScatterplot),
  );

  brushableScatterplotMatrix = GalleryChartEntry(
    slug: 'brushable-scatterplot-matrix',
    title: 'Brushable scatterplot matrix',
    subtitle: 'Coordinated 4×4 penguins SPLOM with live cross-cell brushing.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/brushable-scatterplot-matrix',
    sourceFile:
        'lib/src/charts/interaction/brushable_scatterplot_matrix_chart.dart',
    modules: const ['d3-brush', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const BrushableScatterplotMatrixThumbnail(),
    pageBuilder: (_) =>
        BrushableScatterplotMatrixPage(entry: brushableScatterplotMatrix),
  );

  pannableChart = GalleryChartEntry(
    slug: 'pannable-chart',
    title: 'Pannable chart',
    subtitle: 'Horizontally scrollable wide time-series with a pinned Y axis.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/pannable-chart',
    sourceFile: 'lib/src/charts/interaction/pannable_chart.dart',
    modules: const ['d3-scale', 'd3-shape', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const PannableChartThumbnail(),
    pageBuilder: (_) => PannableChartPage(entry: pannableChart),
  );

  zoomableAreaChart = GalleryChartEntry(
    slug: 'zoomable-area-chart',
    title: 'Zoomable area chart',
    subtitle: 'Time-series area chart with X-axis zoom and pan rescaling.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/zoomable-area-chart',
    sourceFile: 'lib/src/charts/interaction/zoomable_area_chart.dart',
    modules: const ['d3-zoom', 'd3-scale', 'd3-shape', 'd3-axis'],
    thumbnailBuilder: (_) => const ZoomableAreaChartThumbnail(),
    pageBuilder: (_) => ZoomableAreaChartPage(entry: zoomableAreaChart),
  );

  zoomableBarChart = GalleryChartEntry(
    slug: 'zoomable-bar-chart',
    title: 'Zoomable bar chart',
    subtitle:
        'Alphabet frequency bars with horizontal zoom and band rescaling.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/zoomable-bar-chart',
    sourceFile: 'lib/src/charts/interaction/zoomable_bar_chart.dart',
    modules: const ['d3-zoom', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const ZoomableBarChartThumbnail(),
    pageBuilder: (_) => ZoomableBarChartPage(entry: zoomableBarChart),
  );

  seamlessZoomableMapTiles = GalleryChartEntry(
    slug: 'seamless-zoomable-map-tiles',
    title: 'Seamless zoomable map tiles',
    subtitle: 'Web Mercator XYZ map tiles with seamless multi-zoom panning.',
    category: GalleryCategory.interaction,
    observablePath: '@d3/seamless-zoomable-map-tiles',
    sourceFile:
        'lib/src/charts/interaction/seamless_zoomable_map_tiles_chart.dart',
    modules: const ['d3-zoom', 'd3-geo', 'd3-interpolate'],
    thumbnailBuilder: (_) => const SeamlessZoomableMapTilesThumbnail(),
    pageBuilder: (_) =>
        SeamlessZoomableMapTilesPage(entry: seamlessZoomableMapTiles),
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

  return [
    versorDragging,
    indexChart,
    sequencesSunburst,
    brushableScatterplot,
    brushableScatterplotMatrix,
    pannableChart,
    zoomableAreaChart,
    zoomableBarChart,
    seamlessZoomableMapTiles,
    zoomableScatterplot,
  ];
}
