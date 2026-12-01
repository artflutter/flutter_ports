// Original code, not ported from D3: catalog entries for Areas (11/11).

import 'package:d3_gallery/src/charts/areas/area_chart.dart';
import 'package:d3_gallery/src/charts/areas/area_missing_data_chart.dart';
import 'package:d3_gallery/src/charts/areas/band_chart.dart';
import 'package:d3_gallery/src/charts/areas/difference_chart.dart';
import 'package:d3_gallery/src/charts/areas/horizon_chart.dart';
import 'package:d3_gallery/src/charts/areas/normalized_stacked_area_chart.dart';
import 'package:d3_gallery/src/charts/areas/realtime_horizon_chart.dart';
import 'package:d3_gallery/src/charts/areas/ridgeline_plot_chart.dart';
import 'package:d3_gallery/src/charts/areas/stacked_area_chart.dart';
import 'package:d3_gallery/src/charts/areas/us_population_by_state_chart.dart';
import 'package:d3_gallery/src/charts/streamgraph_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 11 canonical Observable D3 Gallery **Areas** visualizations.
List<GalleryChartEntry> buildAreasCatalog() {
  late final GalleryChartEntry areaChart;
  late final GalleryChartEntry areaMissingData;
  late final GalleryChartEntry stackedArea;
  late final GalleryChartEntry normalizedStackedArea;
  late final GalleryChartEntry usPopulationByState;
  late final GalleryChartEntry streamgraph;
  late final GalleryChartEntry differenceChart;
  late final GalleryChartEntry bandChart;
  late final GalleryChartEntry ridgelinePlot;
  late final GalleryChartEntry horizonChart;
  late final GalleryChartEntry realtimeHorizon;

  areaChart = GalleryChartEntry(
    slug: 'area-chart',
    title: 'Area chart',
    subtitle: 'Filled time-series area with curve selector and crosshair.',
    category: GalleryCategory.areas,
    observablePath: '@d3/area-chart/2',
    sourceFile: 'lib/src/charts/areas/area_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const AreaChartThumbnail(),
    pageBuilder: (_) => AreaChartPage(entry: areaChart),
  );

  areaMissingData = GalleryChartEntry(
    slug: 'area-chart-missing-data',
    title: 'Area with missing data',
    subtitle: 'Area.defined gaps with optional shaded interpolation bridge.',
    category: GalleryCategory.areas,
    observablePath: '@d3/area-chart-missing-data/2',
    sourceFile: 'lib/src/charts/areas/area_missing_data_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const AreaMissingDataThumbnail(),
    pageBuilder: (_) => AreaMissingDataPage(entry: areaMissingData),
  );

  stackedArea = GalleryChartEntry(
    slug: 'stacked-area-chart',
    title: 'Stacked area chart',
    subtitle: 'U.S. unemployment by industry stacked with d3.stack and area.',
    category: GalleryCategory.areas,
    observablePath: '@d3/stacked-area-chart/2',
    sourceFile: 'lib/src/charts/areas/stacked_area_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StackedAreaThumbnail(),
    pageBuilder: (_) => StackedAreaPage(entry: stackedArea),
  );

  normalizedStackedArea = GalleryChartEntry(
    slug: 'normalized-stacked-area-chart',
    title: 'Normalized stacked area chart',
    subtitle: '100% proportional industry share over time (stackOffsetExpand).',
    category: GalleryCategory.areas,
    observablePath: '@d3/normalized-stacked-area-chart/2',
    sourceFile: 'lib/src/charts/areas/normalized_stacked_area_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const NormalizedStackedAreaThumbnail(),
    pageBuilder: (_) => NormalizedStackedAreaPage(entry: normalizedStackedArea),
  );

  usPopulationByState = GalleryChartEntry(
    slug: 'u-s-population-by-state-1790-1990',
    title: 'U.S. population by state, 1790–1990',
    subtitle: 'Two centuries of regional population growth and share shifts.',
    category: GalleryCategory.areas,
    observablePath: '@d3/u-s-population-by-state-1790-1990',
    sourceFile: 'lib/src/charts/areas/us_population_by_state_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const UsPopulationByStateThumbnail(),
    pageBuilder: (_) => UsPopulationByStatePage(entry: usPopulationByState),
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

  differenceChart = GalleryChartEntry(
    slug: 'difference-chart',
    title: 'Difference chart',
    subtitle: 'Two-city daily temperature comparison with clipped gain/loss.',
    category: GalleryCategory.areas,
    observablePath: '@d3/difference-chart/2',
    sourceFile: 'lib/src/charts/areas/difference_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const DifferenceChartThumbnail(),
    pageBuilder: (_) => DifferenceChartPage(entry: differenceChart),
  );

  bandChart = GalleryChartEntry(
    slug: 'band-chart',
    title: 'Band chart',
    subtitle: 'Daily low–high temperature envelope rendered with area y0/y1.',
    category: GalleryCategory.areas,
    observablePath: '@d3/band-chart/2',
    sourceFile: 'lib/src/charts/areas/band_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const BandChartThumbnail(),
    pageBuilder: (_) => BandChartPage(entry: bandChart),
  );

  ridgelinePlot = GalleryChartEntry(
    slug: 'ridgeline-plot',
    title: 'Ridgeline (joy) plot',
    subtitle:
        'Overlapping density curves across 16 profiles with overlap slider.',
    category: GalleryCategory.areas,
    observablePath: '@d3/ridgeline-plot',
    sourceFile: 'lib/src/charts/areas/ridgeline_plot_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis'],
    thumbnailBuilder: (_) => const RidgelinePlotThumbnail(),
    pageBuilder: (_) => RidgelinePlotPage(entry: ridgelinePlot),
  );

  horizonChart = GalleryChartEntry(
    slug: 'horizon-chart',
    title: 'Horizon chart',
    subtitle: 'Compact layered-band horizon rows with adjustable band count.',
    category: GalleryCategory.areas,
    observablePath: '@d3/horizon-chart/2',
    sourceFile: 'lib/src/charts/areas/horizon_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const HorizonChartThumbnail(),
    pageBuilder: (_) => HorizonChartPage(entry: horizonChart),
  );

  realtimeHorizon = GalleryChartEntry(
    slug: 'realtime-horizon-chart',
    title: 'Realtime horizon chart',
    subtitle: 'Live streaming multi-row horizon chart with play/pause control.',
    category: GalleryCategory.areas,
    observablePath: '@d3/realtime-horizon-chart',
    sourceFile: 'lib/src/charts/areas/realtime_horizon_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const RealtimeHorizonThumbnail(),
    pageBuilder: (_) => RealtimeHorizonPage(entry: realtimeHorizon),
  );

  return [
    areaChart,
    areaMissingData,
    stackedArea,
    normalizedStackedArea,
    usPopulationByState,
    streamgraph,
    differenceChart,
    bandChart,
    ridgelinePlot,
    horizonChart,
    realtimeHorizon,
  ];
}
