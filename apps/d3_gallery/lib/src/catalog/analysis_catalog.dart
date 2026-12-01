// Original code, not ported from D3: Analysis category catalog entries.

import 'package:d3_gallery/src/charts/analysis/bollinger_bands_chart.dart';
import 'package:d3_gallery/src/charts/analysis/box_plot_chart.dart';
import 'package:d3_gallery/src/charts/analysis/contours_chart.dart';
import 'package:d3_gallery/src/charts/analysis/density_contours_chart.dart';
import 'package:d3_gallery/src/charts/analysis/hexbin_area_chart.dart';
import 'package:d3_gallery/src/charts/analysis/hexbin_chart.dart';
import 'package:d3_gallery/src/charts/analysis/hexbin_map_chart.dart';
import 'package:d3_gallery/src/charts/analysis/histogram_chart.dart';
import 'package:d3_gallery/src/charts/analysis/kernel_density_estimation_chart.dart';
import 'package:d3_gallery/src/charts/analysis/moving_average_chart.dart';
import 'package:d3_gallery/src/charts/analysis/normal_quantile_plot_chart.dart';
import 'package:d3_gallery/src/charts/analysis/parallel_sets_chart.dart';
import 'package:d3_gallery/src/charts/analysis/qq_plot_chart.dart';
import 'package:d3_gallery/src/charts/volcano_contours_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Builds all 14 Analysis category entries from the canonical Observable D3
/// Gallery (`https://observablehq.com/@d3/gallery`).
List<GalleryChartEntry> buildAnalysisCatalog() {
  late final GalleryChartEntry movingAverage;
  late final GalleryChartEntry bollingerBands;
  late final GalleryChartEntry boxPlot;
  late final GalleryChartEntry histogram;
  late final GalleryChartEntry kernelDensityEstimation;
  late final GalleryChartEntry densityContours;
  late final GalleryChartEntry volcanoContours;
  late final GalleryChartEntry contours;
  late final GalleryChartEntry hexbin;
  late final GalleryChartEntry hexbinArea;
  late final GalleryChartEntry hexbinMap;
  late final GalleryChartEntry qqPlot;
  late final GalleryChartEntry normalQuantilePlot;
  late final GalleryChartEntry parallelSets;

  movingAverage = GalleryChartEntry(
    slug: 'moving-average',
    title: 'Moving average',
    subtitle: 'Causal rolling N-day average over binned daily event counts.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/moving-average',
    sourceFile: 'lib/src/charts/analysis/moving_average_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-shape', 'd3-axis'],
    thumbnailBuilder: (_) => const MovingAverageThumbnail(),
    pageBuilder: (_) => MovingAveragePage(entry: movingAverage),
  );

  bollingerBands = GalleryChartEntry(
    slug: 'bollinger-bands',
    title: 'Bollinger bands',
    subtitle:
        'Price series framed by a rolling mean and ±K standard deviations.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/bollinger-bands/2',
    sourceFile: 'lib/src/charts/analysis/bollinger_bands_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-shape', 'd3-axis'],
    thumbnailBuilder: (_) => const BollingerBandsThumbnail(),
    pageBuilder: (_) => BollingerBandsPage(entry: bollingerBands),
  );

  boxPlot = GalleryChartEntry(
    slug: 'box-plot',
    title: 'Box plot',
    subtitle: 'Binned quartiles, 1.5×IQR whiskers, and outliers across carat.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/box-plot/2',
    sourceFile: 'lib/src/charts/analysis/box_plot_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const BoxPlotThumbnail(),
    pageBuilder: (_) => BoxPlotPage(entry: boxPlot),
  );

  histogram = GalleryChartEntry(
    slug: 'histogram',
    title: 'Histogram',
    subtitle: 'Frequency distribution of county unemployment with bin rules.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/histogram/2',
    sourceFile: 'lib/src/charts/analysis/histogram_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const HistogramThumbnail(),
    pageBuilder: (_) => HistogramPage(entry: histogram),
  );

  kernelDensityEstimation = GalleryChartEntry(
    slug: 'kernel-density-estimation',
    title: 'Kernel density estimation',
    subtitle:
        'Smooth Epanechnikov and Gaussian density estimates over a histogram.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/kernel-density-estimation',
    sourceFile: 'lib/src/charts/analysis/kernel_density_estimation_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-shape', 'd3-axis'],
    thumbnailBuilder: (_) => const KernelDensityEstimationThumbnail(),
    pageBuilder: (_) =>
        KernelDensityEstimationPage(entry: kernelDensityEstimation),
  );

  densityContours = GalleryChartEntry(
    slug: 'density-contours',
    title: 'Density contours',
    subtitle: '2D kernel density isolines over Old Faithful eruption pairs.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/density-contours',
    sourceFile: 'lib/src/charts/analysis/density_contours_chart.dart',
    modules: const ['d3-contour', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const DensityContoursThumbnail(),
    pageBuilder: (_) => DensityContoursPage(entry: densityContours),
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

  contours = GalleryChartEntry(
    slug: 'contours',
    title: 'Contours',
    subtitle: 'Log-spaced contours of the Goldstein–Price test surface.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/contours',
    sourceFile: 'lib/src/charts/analysis/contours_chart.dart',
    modules: const ['d3-contour', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ContoursThumbnail(),
    pageBuilder: (_) => ContoursPage(entry: contours),
  );

  hexbin = GalleryChartEntry(
    slug: 'hexbin',
    title: 'Hexbin',
    subtitle: 'Hexagonal binning of diamonds carat vs. price by point density.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/hexbin',
    sourceFile: 'lib/src/charts/analysis/hexbin_chart.dart',
    modules: const ['d3-scale', 'd3-scale-chromatic', 'd3-array', 'd3-axis'],
    thumbnailBuilder: (_) => const HexbinThumbnail(),
    pageBuilder: (_) => HexbinPage(entry: hexbin),
  );

  hexbinArea = GalleryChartEntry(
    slug: 'hexbin-area',
    title: 'Hexbin (area)',
    subtitle: 'Hexagonal bins encoding point density through scaled hex area.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/hexbin-area',
    sourceFile: 'lib/src/charts/analysis/hexbin_area_chart.dart',
    modules: const ['d3-scale', 'd3-scale-chromatic', 'd3-array', 'd3-axis'],
    thumbnailBuilder: (_) => const HexbinAreaThumbnail(),
    pageBuilder: (_) => HexbinAreaPage(entry: hexbinArea),
  );

  hexbinMap = GalleryChartEntry(
    slug: 'hexbin-map',
    title: 'Hexbin map',
    subtitle: 'Walmart openings aggregated into area- and year-encoded hexes.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/hexbin-map',
    sourceFile: 'lib/src/charts/analysis/hexbin_map_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-scale-chromatic', 'd3-array'],
    thumbnailBuilder: (_) => const HexbinMapThumbnail(),
    pageBuilder: (_) => HexbinMapPage(entry: hexbinMap),
  );

  qqPlot = GalleryChartEntry(
    slug: 'q-q-plot',
    title: 'Q–Q plot',
    subtitle: 'Empirical quantile–quantile comparison against a 45° diagonal.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/q-q-plot',
    sourceFile: 'lib/src/charts/analysis/qq_plot_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const QqPlotThumbnail(),
    pageBuilder: (_) => QqPlotPage(entry: qqPlot),
  );

  normalQuantilePlot = GalleryChartEntry(
    slug: 'normal-quantile-plot',
    title: 'Normal quantile plot',
    subtitle:
        'Sample observations plotted against theoretical normal z-scores.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/normal-quantile-plot',
    sourceFile: 'lib/src/charts/analysis/normal_quantile_plot_chart.dart',
    modules: const ['d3-array', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const NormalQuantilePlotThumbnail(),
    pageBuilder: (_) => NormalQuantilePlotPage(entry: normalQuantilePlot),
  );

  parallelSets = GalleryChartEntry(
    slug: 'parallel-sets',
    title: 'Parallel sets',
    subtitle:
        'Alluvial categorical ribbons of Titanic survival across dimensions.',
    category: GalleryCategory.analysis,
    observablePath: '@d3/parallel-sets',
    sourceFile: 'lib/src/charts/analysis/parallel_sets_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ParallelSetsThumbnail(),
    pageBuilder: (_) => ParallelSetsPage(entry: parallelSets),
  );

  return [
    movingAverage,
    bollingerBands,
    boxPlot,
    histogram,
    kernelDensityEstimation,
    densityContours,
    volcanoContours,
    contours,
    hexbin,
    hexbinArea,
    hexbinMap,
    qqPlot,
    normalQuantilePlot,
    parallelSets,
  ];
}
