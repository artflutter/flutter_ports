// Original code, not ported from Chart.js: the ApexCharts.js bubble page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/bubble_3d.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/bubble_simple.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate bubble charts from ApexCharts.js": the bubble demos of
/// ApexCharts.js 4.7.0.
DocPageContent apexJsBubbleMigrationPage() => migrationPage(
  chart: 'bubble',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/bubble-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        "An ApexCharts.js bubble chart has `chart: {type: 'bubble'}` and "
        'data items `[x, y, z]`. In the port, each series is a '
        '`BubbleDataset` of `DataPoint.bubble(x, y, r)` items. ApexCharts.js '
        'scales z to a radius by the height of the plot: the replicas '
        'compute the radius in pixels.',
      ),
    ),
    ...apexJsIntro,
  ],
  mapping: const [
    (
      Text("chart: {type: 'bubble'}"),
      DocText('`BubbleDataset` for each series'),
    ),
    (
      Text('data: [[x, y, z]]'),
      DocText('`data: [DataPoint.bubble(x, y, radius)]`'),
    ),
    (
      Text('plotOptions.bubble.zScaling: true'),
      DocText('radius = z × plot height / (16 × z range)'),
    ),
    (Text('fill: {opacity: 0.8}'), DocText('the alpha of `backgroundColor`')),
    (Text('yaxis: {max: 70}'), DocText('`max: 70` of the value axis')),
    (
      Text('tooltip of a bubble'),
      DocText('`NearestInteractionMode` with `intersect: true`'),
    ),
  ],
  demos: [
    apexJsDemo(
      'apexjs-bubble-simple',
      folder: 'bubble-charts',
      file: 'simple-bubble',
      title: const Text('Simple Bubble Chart'),
      notes: const [
        DocText(
          'ApexCharts.js gives a bubble the radius z × plot height / (16 × z '
          'range), with the z range over all series. Chart.js takes the '
          'radius in pixels: the replica computes it with the plot height of '
          'the demo, about 260 px.',
        ),
        DocText(
          'The demo page replaces `Math.random` with a generator of seed 42. '
          'The replica has the values that this generator gives. '
          '`tickAmount: 12` gives at most 13 labels: `maxTicksLimit: 13`.',
        ),
      ],
      replica: (_) => const ApexJsBubbleSimple(),
    ),
    apexJsDemo(
      'apexjs-bubble-3d',
      folder: 'bubble-charts',
      file: '3d-bubble',
      title: const Text('3D Bubble Chart'),
      notes: const [
        DocText(
          "`fill: {type: 'gradient'}` of a bubble chart is a vertical "
          'gradient over each bubble: a light color at 0.4 alpha on the top, '
          'the series color at 0.8 alpha at the bottom. A resolver makes a '
          '`ChartGradient.linear` for each bubble from the scales and the '
          'radius of the data.',
        ),
        DocText(
          "`theme: {palette: 'palette2'}` gives the four colors. The legend "
          'shows the palette color of each series: a `generateLabels` '
          'function, because the fill of a bubble is a gradient.',
        ),
      ],
      replica: (_) => const ApexJsBubble3d(),
    ),
  ],
);
