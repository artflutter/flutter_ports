// Original code, not ported from D3: catalog entries for Radial (5/5).

import 'package:d3_gallery/src/charts/donut_chart.dart';
import 'package:d3_gallery/src/charts/radial/pie_chart.dart';
import 'package:d3_gallery/src/charts/radial/radial_area_chart.dart';
import 'package:d3_gallery/src/charts/radial/radial_stacked_bar_chart.dart';
import 'package:d3_gallery/src/charts/radial/radial_stacked_bar_sorted_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 5 canonical Observable D3 Gallery **Radial** visualizations.
List<GalleryChartEntry> buildRadialCatalog() {
  late final GalleryChartEntry pieChart;
  late final GalleryChartEntry donutChart;
  late final GalleryChartEntry radialArea;
  late final GalleryChartEntry radialStackedBar;
  late final GalleryChartEntry radialStackedBarSorted;

  pieChart = GalleryChartEntry(
    slug: 'pie-chart',
    title: 'Pie chart',
    subtitle: 'U.S. population by age group rendered with d3.pie and d3.arc.',
    category: GalleryCategory.radial,
    observablePath: '@d3/pie-chart/2',
    sourceFile: 'lib/src/charts/radial/pie_chart.dart',
    modules: const ['d3-shape', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const PieChartThumbnail(),
    pageBuilder: (_) => PieChartPage(entry: pieChart),
  );

  donutChart = GalleryChartEntry(
    slug: 'donut-chart',
    title: 'Donut chart',
    subtitle:
        'Population by age bracket with live inner-radius and pad tuning.',
    category: GalleryCategory.radial,
    observablePath: '@d3/donut-chart/2',
    sourceFile: 'lib/src/charts/donut_chart.dart',
    modules: const ['d3-shape', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const DonutChartThumbnail(),
    pageBuilder: (_) => DonutChartPage(entry: donutChart),
  );

  radialArea = GalleryChartEntry(
    slug: 'radial-area-chart',
    title: 'Radial area chart',
    subtitle: 'Daily temperature range and mean plotted in polar coordinates.',
    category: GalleryCategory.radial,
    observablePath: '@d3/radial-area-chart/2',
    sourceFile: 'lib/src/charts/radial/radial_area_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-time-format'],
    thumbnailBuilder: (_) => const RadialAreaThumbnail(),
    pageBuilder: (_) => RadialAreaPage(entry: radialArea),
  );

  radialStackedBar = GalleryChartEntry(
    slug: 'radial-stacked-bar-chart',
    title: 'Radial stacked bar chart',
    subtitle: 'U.S. state age demographics stacked radially via scaleRadial.',
    category: GalleryCategory.radial,
    observablePath: '@d3/radial-stacked-bar-chart/2',
    sourceFile: 'lib/src/charts/radial/radial_stacked_bar_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const RadialStackedBarThumbnail(),
    pageBuilder: (_) => RadialStackedBarPage(entry: radialStackedBar),
  );

  radialStackedBarSorted = GalleryChartEntry(
    slug: 'radial-stacked-bar-chart-sorted',
    title: 'Radial stacked bar chart (sorted)',
    subtitle: 'States ordered by total or age-group population in polar bands.',
    category: GalleryCategory.radial,
    observablePath: '@d3/radial-stacked-bar-chart/3',
    sourceFile: 'lib/src/charts/radial/radial_stacked_bar_sorted_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const RadialStackedBarSortedThumbnail(),
    pageBuilder: (_) =>
        RadialStackedBarSortedPage(entry: radialStackedBarSorted),
  );

  return [
    pieChart,
    donutChart,
    radialArea,
    radialStackedBar,
    radialStackedBarSorted,
  ];
}
