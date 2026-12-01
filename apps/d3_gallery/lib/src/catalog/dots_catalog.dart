// Original code, not ported from D3: catalog entries for Dots (11/11).

import 'package:d3_gallery/src/charts/dots/beeswarm_chart.dart';
import 'package:d3_gallery/src/charts/dots/beeswarm_mirrored_chart.dart';
import 'package:d3_gallery/src/charts/dots/bubble_chart.dart';
import 'package:d3_gallery/src/charts/dots/bubble_map_chart.dart';
import 'package:d3_gallery/src/charts/dots/dot_plot_chart.dart';
import 'package:d3_gallery/src/charts/dots/global_temperature_trends_chart.dart';
import 'package:d3_gallery/src/charts/dots/hertzsprung_russell_chart.dart';
import 'package:d3_gallery/src/charts/dots/scatterplot_chart.dart';
import 'package:d3_gallery/src/charts/dots/scatterplot_with_shapes_chart.dart';
import 'package:d3_gallery/src/charts/dots/spike_map_chart.dart';
import 'package:d3_gallery/src/charts/dots/splom_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 11 canonical Observable D3 Gallery **Dots** visualizations.
List<GalleryChartEntry> buildDotsCatalog() {
  late final GalleryChartEntry scatterplot;
  late final GalleryChartEntry scatterplotWithShapes;
  late final GalleryChartEntry splom;
  late final GalleryChartEntry dotPlot;
  late final GalleryChartEntry globalTempTrends;
  late final GalleryChartEntry bubbleMap;
  late final GalleryChartEntry spikeMap;
  late final GalleryChartEntry bubbleChart;
  late final GalleryChartEntry beeswarm;
  late final GalleryChartEntry beeswarmMirrored;
  late final GalleryChartEntry hertzsprungRussell;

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

  scatterplotWithShapes = GalleryChartEntry(
    slug: 'scatterplot-with-shapes',
    title: 'Scatterplot with shapes',
    subtitle:
        'Species encoded with both d3-shape symbols and Category10 colors.',
    category: GalleryCategory.dots,
    observablePath: '@d3/scatterplot-with-shapes',
    sourceFile: 'lib/src/charts/dots/scatterplot_with_shapes_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ScatterplotWithShapesThumbnail(),
    pageBuilder: (_) => ScatterplotWithShapesPage(entry: scatterplotWithShapes),
  );

  splom = GalleryChartEntry(
    slug: 'splom',
    title: 'Scatterplot matrix',
    subtitle:
        '4×4 Palmer Penguins pairwise scatterplot matrix with hover sync.',
    category: GalleryCategory.dots,
    observablePath: '@d3/splom/2',
    sourceFile: 'lib/src/charts/dots/splom_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const SplomThumbnail(),
    pageBuilder: (_) => SplomPage(entry: splom),
  );

  dotPlot = GalleryChartEntry(
    slug: 'dot-plot',
    title: 'Dot plot',
    subtitle: 'Cleveland range dot plot of state age-group population shares.',
    category: GalleryCategory.dots,
    observablePath: '@d3/dot-plot/2',
    sourceFile: 'lib/src/charts/dots/dot_plot_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const DotPlotThumbnail(),
    pageBuilder: (_) => DotPlotPage(entry: dotPlot),
  );

  globalTempTrends = GalleryChartEntry(
    slug: 'global-temperature-trends',
    title: 'Global temperature trends',
    subtitle: '1880–2024 NASA GISS surface anomalies colored with RdBu scale.',
    category: GalleryCategory.dots,
    observablePath: '@d3/global-temperature-trends',
    sourceFile: 'lib/src/charts/dots/global_temperature_trends_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const GlobalTempTrendsThumbnail(),
    pageBuilder: (_) => GlobalTempTrendsPage(entry: globalTempTrends),
  );

  bubbleMap = GalleryChartEntry(
    slug: 'bubble-map',
    title: 'Bubble map',
    subtitle:
        'Proportional U.S. metro population circles projected with Albers.',
    category: GalleryCategory.dots,
    observablePath: '@d3/bubble-map/2',
    sourceFile: 'lib/src/charts/dots/bubble_map_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-format'],
    thumbnailBuilder: (_) => const BubbleMapThumbnail(),
    pageBuilder: (_) => BubbleMapPage(entry: bubbleMap),
  );

  spikeMap = GalleryChartEntry(
    slug: 'spike-map',
    title: 'Spike map',
    subtitle: 'Linearly scaled U.S. population spikes on Albers USA map.',
    category: GalleryCategory.dots,
    observablePath: '@d3/spike-map/2',
    sourceFile: 'lib/src/charts/dots/spike_map_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-format'],
    thumbnailBuilder: (_) => const SpikeMapThumbnail(),
    pageBuilder: (_) => SpikeMapPage(entry: spikeMap),
  );

  bubbleChart = GalleryChartEntry(
    slug: 'bubble-chart',
    title: 'Bubble chart',
    subtitle: 'Flat circle-packed Flare bubbles laid out with d3.pack.',
    category: GalleryCategory.dots,
    observablePath: '@d3/bubble-chart/2',
    sourceFile: 'lib/src/charts/dots/bubble_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const BubbleChartThumbnail(),
    pageBuilder: (_) => BubbleChartPage(entry: bubbleChart),
  );

  beeswarm = GalleryChartEntry(
    slug: 'beeswarm',
    title: 'Beeswarm',
    subtitle:
        'Collision-dodged 1D car weight distribution above a linear axis.',
    category: GalleryCategory.dots,
    observablePath: '@d3/beeswarm/2',
    sourceFile: 'lib/src/charts/dots/beeswarm_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const BeeswarmThumbnail(),
    pageBuilder: (_) => BeeswarmPage(entry: beeswarm),
  );

  beeswarmMirrored = GalleryChartEntry(
    slug: 'beeswarm-mirrored',
    title: 'Mirrored beeswarm',
    subtitle:
        'Symmetric vertically centered beeswarm dodged around the midline.',
    category: GalleryCategory.dots,
    observablePath: '@d3/beeswarm-mirrored/2',
    sourceFile: 'lib/src/charts/dots/beeswarm_mirrored_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const BeeswarmMirroredThumbnail(),
    pageBuilder: (_) => BeeswarmMirroredPage(entry: beeswarmMirrored),
  );

  hertzsprungRussell = GalleryChartEntry(
    slug: 'hertzsprung-russell-diagram',
    title: 'Hertzsprung–Russell diagram',
    subtitle: 'Stellar luminosity vs B–V blackbody color on a dark starfield.',
    category: GalleryCategory.dots,
    observablePath: '@d3/hertzsprung-russell-diagram',
    sourceFile: 'lib/src/charts/dots/hertzsprung_russell_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const HertzsprungRussellThumbnail(),
    pageBuilder: (_) => HertzsprungRussellPage(entry: hertzsprungRussell),
  );

  return [
    scatterplot,
    scatterplotWithShapes,
    splom,
    dotPlot,
    globalTempTrends,
    bubbleMap,
    spikeMap,
    bubbleChart,
    beeswarm,
    beeswarmMirrored,
    hertzsprungRussell,
  ];
}
