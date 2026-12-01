// Original code, not ported from D3: catalog entries for Lines (15/15).

import 'package:d3_gallery/src/charts/line_chart.dart';
import 'package:d3_gallery/src/charts/lines/cancer_survival_rates_chart.dart';
import 'package:d3_gallery/src/charts/lines/candlestick_chart.dart';
import 'package:d3_gallery/src/charts/lines/change_line_chart.dart';
import 'package:d3_gallery/src/charts/lines/gradient_encoding_chart.dart';
import 'package:d3_gallery/src/charts/lines/inequality_in_american_cities_chart.dart';
import 'package:d3_gallery/src/charts/lines/line_missing_data_chart.dart';
import 'package:d3_gallery/src/charts/lines/mareys_trains_chart.dart';
import 'package:d3_gallery/src/charts/lines/multi_line_chart.dart';
import 'package:d3_gallery/src/charts/lines/new_zealand_tourists_chart.dart';
import 'package:d3_gallery/src/charts/lines/parallel_coordinates_chart.dart';
import 'package:d3_gallery/src/charts/lines/sea_ice_extent_chart.dart';
import 'package:d3_gallery/src/charts/lines/slope_chart.dart';
import 'package:d3_gallery/src/charts/lines/threshold_encoding_chart.dart';
import 'package:d3_gallery/src/charts/lines/variable_color_line_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 15 canonical Observable D3 Gallery **Lines** visualizations.
List<GalleryChartEntry> buildLinesCatalog() {
  late final GalleryChartEntry lineChart;
  late final GalleryChartEntry lineMissingData;
  late final GalleryChartEntry multiLine;
  late final GalleryChartEntry changeLine;
  late final GalleryChartEntry slopeChart;
  late final GalleryChartEntry cancerSurvivalRates;
  late final GalleryChartEntry mareysTrains;
  late final GalleryChartEntry candlestick;
  late final GalleryChartEntry variableColorLine;
  late final GalleryChartEntry gradientEncoding;
  late final GalleryChartEntry thresholdEncoding;
  late final GalleryChartEntry parallelCoordinates;
  late final GalleryChartEntry inequalityCities;
  late final GalleryChartEntry newZealandTourists;
  late final GalleryChartEntry seaIceExtent;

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

  lineMissingData = GalleryChartEntry(
    slug: 'line-chart-missing-data',
    title: 'Line with missing data',
    subtitle: 'Line.defined gaps with optional dashed linear interpolation.',
    category: GalleryCategory.lines,
    observablePath: '@d3/line-chart-missing-data/2',
    sourceFile: 'lib/src/charts/lines/line_missing_data_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const LineMissingDataThumbnail(),
    pageBuilder: (_) => LineMissingDataPage(entry: lineMissingData),
  );

  multiLine = GalleryChartEntry(
    slug: 'multi-line-chart',
    title: 'Multi-line chart',
    subtitle: '18 U.S. metro unemployment curves with hover series focus.',
    category: GalleryCategory.lines,
    observablePath: '@d3/multi-line-chart/2',
    sourceFile: 'lib/src/charts/lines/multi_line_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const MultiLineThumbnail(),
    pageBuilder: (_) => MultiLinePage(entry: multiLine),
  );

  changeLine = GalleryChartEntry(
    slug: 'change-line-chart',
    title: 'Change line chart',
    subtitle: 'Log-scaled percentage return relative to an adjustable date.',
    category: GalleryCategory.lines,
    observablePath: '@d3/change-line-chart/2',
    sourceFile: 'lib/src/charts/lines/change_line_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const ChangeLineThumbnail(),
    pageBuilder: (_) => ChangeLinePage(entry: changeLine),
  );

  slopeChart = GalleryChartEntry(
    slug: 'slope-chart',
    title: 'Slope chart',
    subtitle: 'OECD receipts (% GDP, 1970 vs 1979) with collision-dodged tags.',
    category: GalleryCategory.lines,
    observablePath: '@d3/slope-chart/3',
    sourceFile: 'lib/src/charts/lines/slope_chart.dart',
    modules: const ['d3-scale', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const SlopeChartThumbnail(),
    pageBuilder: (_) => SlopeChartPage(entry: slopeChart),
  );

  cancerSurvivalRates = GalleryChartEntry(
    slug: 'cancer-survival-rates',
    title: 'Slope chart II',
    subtitle: 'Multi-horizon 5/10/15/20-year cancer survival slopegraph.',
    category: GalleryCategory.lines,
    observablePath: '@d3/cancer-survival-rates/2',
    sourceFile: 'lib/src/charts/lines/cancer_survival_rates_chart.dart',
    modules: const ['d3-scale', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const CancerSurvivalRatesThumbnail(),
    pageBuilder: (_) => CancerSurvivalRatesPage(entry: cancerSurvivalRates),
  );

  mareysTrains = GalleryChartEntry(
    slug: 'mareys-trains',
    title: 'Marey’s trains',
    subtitle: 'Caltrain schedule diagram plotting station distance vs time.',
    category: GalleryCategory.lines,
    observablePath: '@d3/mareys-trains',
    sourceFile: 'lib/src/charts/lines/mareys_trains_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-time-format'],
    thumbnailBuilder: (_) => const MareysTrainsThumbnail(),
    pageBuilder: (_) => MareysTrainsPage(entry: mareysTrains),
  );

  candlestick = GalleryChartEntry(
    slug: 'candlestick-chart',
    title: 'Candlestick chart',
    subtitle: 'OHLC sessions with up/down candles, wicks, and SMA overlays.',
    category: GalleryCategory.lines,
    observablePath: '@d3/candlestick-chart/2',
    sourceFile: 'lib/src/charts/lines/candlestick_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const CandlestickThumbnail(),
    pageBuilder: (_) => CandlestickPage(entry: candlestick),
  );

  variableColorLine = GalleryChartEntry(
    slug: 'variable-color-line',
    title: 'Variable-color line',
    subtitle: 'Piecewise horizontal gradient encoding daily weather states.',
    category: GalleryCategory.lines,
    observablePath: '@d3/variable-color-line',
    sourceFile: 'lib/src/charts/lines/variable_color_line_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const VariableColorLineThumbnail(),
    pageBuilder: (_) => VariableColorLinePage(entry: variableColorLine),
  );

  gradientEncoding = GalleryChartEntry(
    slug: 'gradient-encoding',
    title: 'Gradient encoding',
    subtitle: 'Temperature curve shaded with vertical sequential colormaps.',
    category: GalleryCategory.lines,
    observablePath: '@d3/gradient-encoding',
    sourceFile: 'lib/src/charts/lines/gradient_encoding_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const GradientEncodingThumbnail(),
    pageBuilder: (_) => GradientEncodingPage(entry: gradientEncoding),
  );

  thresholdEncoding = GalleryChartEntry(
    slug: 'threshold-encoding',
    title: 'Threshold encoding',
    subtitle:
        'Sharp two-tone line split at an interactive temperature threshold.',
    category: GalleryCategory.lines,
    observablePath: '@d3/threshold-encoding',
    sourceFile: 'lib/src/charts/lines/threshold_encoding_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-array'],
    thumbnailBuilder: (_) => const ThresholdEncodingThumbnail(),
    pageBuilder: (_) => ThresholdEncodingPage(entry: thresholdEncoding),
  );

  parallelCoordinates = GalleryChartEntry(
    slug: 'parallel-coordinates',
    title: 'Parallel coordinates',
    subtitle: 'Multi-dimensional car specs plotted across 7 vertical axes.',
    category: GalleryCategory.lines,
    observablePath: '@d3/parallel-coordinates',
    sourceFile: 'lib/src/charts/lines/parallel_coordinates_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ParallelCoordinatesThumbnail(),
    pageBuilder: (_) => ParallelCoordinatesPage(entry: parallelCoordinates),
  );

  inequalityCities = GalleryChartEntry(
    slug: 'inequality-in-american-cities',
    title: 'Inequality in American cities',
    subtitle: 'Curved arrow trajectories of metro population vs inequality.',
    category: GalleryCategory.lines,
    observablePath: '@d3/inequality-in-american-cities',
    sourceFile: 'lib/src/charts/lines/inequality_in_american_cities_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const InequalityCitiesThumbnail(),
    pageBuilder: (_) => InequalityCitiesPage(entry: inequalityCities),
  );

  newZealandTourists = GalleryChartEntry(
    slug: 'new-zealand-tourists-1921-2018',
    title: 'New Zealand tourists, 1921–2018',
    subtitle: 'Century-long monthly arrivals with Linear vs Log scale toggle.',
    category: GalleryCategory.lines,
    observablePath: '@d3/new-zealand-tourists-1921-2018',
    sourceFile: 'lib/src/charts/lines/new_zealand_tourists_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const NewZealandTouristsThumbnail(),
    pageBuilder: (_) => NewZealandTouristsPage(entry: newZealandTourists),
  );

  seaIceExtent = GalleryChartEntry(
    slug: 'sea-ice-extent-1978-2017',
    title: 'Sea ice extent, 1978–2017',
    subtitle: '40 seasonal Arctic ice cycles colored by year with scrubber.',
    category: GalleryCategory.lines,
    observablePath: '@d3/sea-ice-extent-1978-2017',
    sourceFile: 'lib/src/charts/lines/sea_ice_extent_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const SeaIceExtentThumbnail(),
    pageBuilder: (_) => SeaIceExtentPage(entry: seaIceExtent),
  );

  return [
    lineChart,
    lineMissingData,
    multiLine,
    changeLine,
    slopeChart,
    cancerSurvivalRates,
    mareysTrains,
    candlestick,
    variableColorLine,
    gradientEncoding,
    thresholdEncoding,
    parallelCoordinates,
    inequalityCities,
    newZealandTourists,
    seaIceExtent,
  ];
}
