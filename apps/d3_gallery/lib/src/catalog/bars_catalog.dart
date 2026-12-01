// Original code, not ported from D3: catalog entries for Bars (14/14).

import 'package:d3_gallery/src/charts/bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/calendar_chart.dart';
import 'package:d3_gallery/src/charts/bars/diverging_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/diverging_stacked_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/electric_usage_2019_chart.dart';
import 'package:d3_gallery/src/charts/bars/grouped_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/horizontal_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/impact_of_vaccines_chart.dart';
import 'package:d3_gallery/src/charts/bars/marimekko_chart.dart';
import 'package:d3_gallery/src/charts/bars/revenue_by_music_format_chart.dart';
import 'package:d3_gallery/src/charts/bars/stacked_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/stacked_horizontal_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/stacked_normalized_horizontal_bar_chart.dart';
import 'package:d3_gallery/src/charts/bars/world_history_timeline_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 14 canonical Observable D3 Gallery **Bars** visualizations.
List<GalleryChartEntry> buildBarsCatalog() {
  late final GalleryChartEntry barChart;
  late final GalleryChartEntry horizontalBar;
  late final GalleryChartEntry divergingBar;
  late final GalleryChartEntry stackedBar;
  late final GalleryChartEntry stackedHorizontalBar;
  late final GalleryChartEntry stackedNormalizedHorizontalBar;
  late final GalleryChartEntry groupedBar;
  late final GalleryChartEntry divergingStackedBar;
  late final GalleryChartEntry marimekko;
  late final GalleryChartEntry worldHistoryTimeline;
  late final GalleryChartEntry calendar;
  late final GalleryChartEntry impactOfVaccines;
  late final GalleryChartEntry electricUsage2019;
  late final GalleryChartEntry revenueByMusicFormat;

  barChart = GalleryChartEntry(
    slug: 'bar-chart',
    title: 'Bar chart',
    subtitle: 'Relative frequency of English letters with sortable band scale.',
    category: GalleryCategory.bars,
    observablePath: '@d3/bar-chart/2',
    sourceFile: 'lib/src/charts/bar_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const BarChartThumbnail(),
    pageBuilder: (_) => BarChartPage(entry: barChart),
  );

  horizontalBar = GalleryChartEntry(
    slug: 'horizontal-bar-chart',
    title: 'Horizontal bar chart',
    subtitle: 'Horizontal letter frequency bars with direct end labels.',
    category: GalleryCategory.bars,
    observablePath: '@d3/horizontal-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/horizontal_bar_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const HorizontalBarThumbnail(),
    pageBuilder: (_) => HorizontalBarPage(entry: horizontalBar),
  );

  divergingBar = GalleryChartEntry(
    slug: 'diverging-bar-chart',
    title: 'Diverging bar chart',
    subtitle:
        'State population change around zero in relative or absolute view.',
    category: GalleryCategory.bars,
    observablePath: '@d3/diverging-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/diverging_bar_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const DivergingBarThumbnail(),
    pageBuilder: (_) => DivergingBarPage(entry: divergingBar),
  );

  stackedBar = GalleryChartEntry(
    slug: 'stacked-bar-chart',
    title: 'Stacked bar chart',
    subtitle: 'U.S. state population stacked by age group with spectral scale.',
    category: GalleryCategory.bars,
    observablePath: '@d3/stacked-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/stacked_bar_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StackedBarThumbnail(),
    pageBuilder: (_) => StackedBarPage(entry: stackedBar),
  );

  stackedHorizontalBar = GalleryChartEntry(
    slug: 'stacked-horizontal-bar-chart',
    title: 'Stacked horizontal bar chart',
    subtitle: 'Horizontal stacked age-group population bars across states.',
    category: GalleryCategory.bars,
    observablePath: '@d3/stacked-horizontal-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/stacked_horizontal_bar_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StackedHorizontalBarThumbnail(),
    pageBuilder: (_) => StackedHorizontalBarPage(entry: stackedHorizontalBar),
  );

  stackedNormalizedHorizontalBar = GalleryChartEntry(
    slug: 'stacked-normalized-horizontal-bar',
    title: 'Stacked normalized horizontal bar chart',
    subtitle:
        '100% proportional horizontal composition using stackOffsetExpand.',
    category: GalleryCategory.bars,
    observablePath: '@d3/stacked-normalized-horizontal-bar/2',
    sourceFile:
        'lib/src/charts/bars/stacked_normalized_horizontal_bar_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const StackedNormalizedHorizontalBarThumbnail(),
    pageBuilder: (_) => StackedNormalizedHorizontalBarPage(
      entry: stackedNormalizedHorizontalBar,
    ),
  );

  groupedBar = GalleryChartEntry(
    slug: 'grouped-bar-chart',
    title: 'Grouped bar chart',
    subtitle: 'Side-by-side nested band scales comparing state age groups.',
    category: GalleryCategory.bars,
    observablePath: '@d3/grouped-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/grouped_bar_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const GroupedBarThumbnail(),
    pageBuilder: (_) => GroupedBarPage(entry: groupedBar),
  );

  divergingStackedBar = GalleryChartEntry(
    slug: 'diverging-stacked-bar-chart',
    title: 'Diverging stacked bar chart',
    subtitle: 'Survey sentiment stacked left and right of a central 0% axis.',
    category: GalleryCategory.bars,
    observablePath: '@d3/diverging-stacked-bar-chart/2',
    sourceFile: 'lib/src/charts/bars/diverging_stacked_bar_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const DivergingStackedBarThumbnail(),
    pageBuilder: (_) => DivergingStackedBarPage(entry: divergingStackedBar),
  );

  marimekko = GalleryChartEntry(
    slug: 'marimekko-chart',
    title: 'Marimekko chart',
    subtitle:
        'Variable-width mosaic bars computed with slice-and-dice treemap.',
    category: GalleryCategory.bars,
    observablePath: '@d3/marimekko-chart',
    sourceFile: 'lib/src/charts/bars/marimekko_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const MarimekkoThumbnail(),
    pageBuilder: (_) => MarimekkoPage(entry: marimekko),
  );

  worldHistoryTimeline = GalleryChartEntry(
    slug: 'world-history-timeline',
    title: 'World history timeline',
    subtitle:
        'Civilizations from 3500 BCE to 2000 CE packed into regional lanes.',
    category: GalleryCategory.bars,
    observablePath: '@tezzutezzu/world-history-timeline',
    sourceFile: 'lib/src/charts/bars/world_history_timeline_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const WorldHistoryTimelineThumbnail(),
    pageBuilder: (_) => WorldHistoryTimelinePage(entry: worldHistoryTimeline),
  );

  calendar = GalleryChartEntry(
    slug: 'calendar',
    title: 'Calendar',
    subtitle:
        'Multi-year daily stock-change heatmap with diverging PiYG scale.',
    category: GalleryCategory.bars,
    observablePath: '@d3/calendar/2',
    sourceFile: 'lib/src/charts/bars/calendar_chart.dart',
    modules: const ['d3-time', 'd3-scale', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const CalendarThumbnail(),
    pageBuilder: (_) => CalendarPage(entry: calendar),
  );

  impactOfVaccines = GalleryChartEntry(
    slug: 'the-impact-of-vaccines',
    title: 'The impact of vaccines',
    subtitle: 'Measles incidence by U.S. state (1928–2002) with 1963 marker.',
    category: GalleryCategory.bars,
    observablePath: '@d3/the-impact-of-vaccines',
    sourceFile: 'lib/src/charts/bars/impact_of_vaccines_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ImpactOfVaccinesThumbnail(),
    pageBuilder: (_) => ImpactOfVaccinesPage(entry: impactOfVaccines),
  );

  electricUsage2019 = GalleryChartEntry(
    slug: 'electric-usage-2019',
    title: 'Electricity usage, 2019',
    subtitle: 'Hourly × daily electricity demand heatmap across 365 days.',
    category: GalleryCategory.bars,
    observablePath: '@mbostock/electric-usage-2019',
    sourceFile: 'lib/src/charts/bars/electric_usage_2019_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ElectricUsage2019Thumbnail(),
    pageBuilder: (_) => ElectricUsage2019Page(entry: electricUsage2019),
  );

  revenueByMusicFormat = GalleryChartEntry(
    slug: 'revenue-by-music-format-1973-2018',
    title: 'Revenue by music format, 1973–2018',
    subtitle: 'RIAA inflation-adjusted music sales stacked across 46 years.',
    category: GalleryCategory.bars,
    observablePath: '@d3/revenue-by-music-format-1973-2018',
    sourceFile: 'lib/src/charts/bars/revenue_by_music_format_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const RevenueByMusicFormatThumbnail(),
    pageBuilder: (_) => RevenueByMusicFormatPage(entry: revenueByMusicFormat),
  );

  return [
    barChart,
    horizontalBar,
    divergingBar,
    stackedBar,
    stackedHorizontalBar,
    stackedNormalizedHorizontalBar,
    groupedBar,
    divergingStackedBar,
    marimekko,
    worldHistoryTimeline,
    calendar,
    impactOfVaccines,
    electricUsage2019,
    revenueByMusicFormat,
  ];
}
