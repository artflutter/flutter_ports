// Original code, not ported from Chart.js: the ApexCharts.js mixed page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/mixed_line_area.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/mixed_line_column.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/mixed_line_scatter.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate mixed charts from ApexCharts.js": the mixed demos of
/// ApexCharts.js 4.7.0.
DocPageContent apexJsMixedMigrationPage() => migrationPage(
  chart: 'mixed',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/mixed-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        'An ApexCharts.js mixed chart gives each series a `type`: '
        "`'column'`, `'line'` or `'area'`. In the port, the class of each "
        'dataset gives its type: `BarDataset` for a column, `LineDataset` for '
        'a line, and a `LineDataset` with a `fill` for an area. The class of '
        'the first dataset gives the type of the chart.',
      ),
    ),
    ...apexJsIntro,
  ],
  mapping: const [
    (Text("{type: 'column'}"), DocText('`BarDataset`')),
    (Text("{type: 'line'}"), DocText('`LineDataset`')),
    (Text("{type: 'area'}"), DocText('`LineDataset(fill: .toStart)`')),
    (
      Text('yaxis: [{...}, {opposite: true}]'),
      DocText('two `LinearAxis(.y)`, the second with `position: .right`'),
    ),
    (Text('series on the second y axis'), DocText('`yAxis:` of the dataset')),
    (
      Text('dataLabels.enabledOnSeries: [1]'),
      DocText('`apexJsLineLabelsOn({1})`'),
    ),
    (Text('stroke: {width: [0, 4]}'), DocText('`borderWidth` of each dataset')),
  ],
  demos: [
    apexJsDemo(
      'apexjs-mixed-line-column',
      folder: 'mixed-charts',
      file: 'line-column',
      title: const Text('Line Column'),
      notes: const [
        DocText(
          'The columns go first: the first dataset gives the type of the '
          'chart, so the chart is a bar chart with category bands, and the '
          'line points sit in the middle of the bands, as in ApexCharts.js.',
        ),
        DocText(
          'The two y axes are two `LinearAxis` objects. Each dataset names its '
          'axis in `yAxis`. Only the left axis draws the grid lines.',
        ),
        DocText(
          '`dataLabels.enabledOnSeries: [1]` writes the values of the line '
          'only: the label plugin of the kit takes the dataset indexes.',
        ),
      ],
      replica: (_) => const ApexJsMixedLineColumn(),
    ),
    apexJsDemo(
      'apexjs-mixed-line-area',
      folder: 'mixed-charts',
      file: 'line-area',
      title: const Text('Line Area'),
      notes: const [
        DocText(
          "`type: 'area'` is a `LineDataset` with `fill: .toStart`. The solid "
          'fill of `opacity: 0.35` is the alpha of its `backgroundColor`.',
        ),
        DocText(
          'The tooltip `y.formatter` writes the points: the `value` function '
          'of `apexTooltip`.',
        ),
      ],
      replica: (_) => const ApexJsMixedLineArea(),
    ),
    apexJsDemo(
      'apexjs-mixed-line-scatter',
      folder: 'mixed-charts',
      file: 'line-scatter',
      title: const Text('Line Scatter'),
      notes: const [
        DocText(
          "`type: 'scatter'` is a `ScatterDataset` of `DataPoint(x, y)` "
          'items. As the first dataset, it makes a scatter chart with a '
          'linear x axis, and the `LineDataset` draws its points on that '
          'axis.',
        ),
        DocText(
          '`markers: {size: [6, 0]}` gives each dataset its point radius. '
          '`xaxis: {min: 0, max: 12, tickAmount: 12}` is a `LinearAxis` with '
          '`min`, `max` and a `stepSize` of 1.',
        ),
      ],
      replica: (_) => const ApexJsMixedLineScatter(),
    ),
  ],
);
