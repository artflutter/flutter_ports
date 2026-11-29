// Original code, not ported from Chart.js: the ApexCharts.js scatter page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/scatter_basic.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate scatter charts from ApexCharts.js": the scatter demos
/// of ApexCharts.js 4.7.0.
DocPageContent apexJsScatterMigrationPage() => migrationPage(
  chart: 'scatter',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/scatter-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        "An ApexCharts.js scatter chart has `chart: {type: 'scatter'}` and "
        'data items `[x, y]`. In the port, each series is a `ScatterDataset` '
        'of `DataPoint(x, y)` items on a linear x axis.',
      ),
    ),
    ...apexJsIntro,
  ],
  mapping: const [
    (Text("chart: {type: 'scatter'}"), DocText('`ScatterDataset`')),
    (Text('data: [[x, y]]'), DocText('`.points([DataPoint(x, y)])`')),
    (Text('markers: {size: 6}'), DocText('`pointRadius: .constant(6)`')),
    (Text('xaxis: {tickAmount: 10}'), DocText('`maxTicksLimit: 11`')),
    (
      Text("chart.zoom: {type: 'xy'}"),
      DocText('`ZoomOptions(mode: Mode.xy)` of the zoom plugin'),
    ),
  ],
  demos: [
    apexJsDemo(
      'apexjs-scatter-basic',
      folder: 'scatter-charts',
      file: 'scatter-basic',
      title: const Text('Basic Scatter'),
      notes: const [
        DocText(
          'A scatter series of ApexCharts.js has markers of 6 px radius with '
          'a white border of 1 px, 2 px larger on a hover.',
        ),
        DocText(
          "`zoom: {type: 'xy'}` zooms both axes: the replica merges "
          '`Mode.xy` into the zoom options of the kit. The toolbar buttons '
          'zoom the x axis.',
        ),
        DocText(
          'The x labels have one decimal: a tick `callback` with '
          '`toStringAsFixed(1)`.',
        ),
      ],
      replica: (_) => const ApexJsScatterBasic(),
    ),
  ],
);
