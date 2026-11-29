// Original code, not ported from Chart.js: the pie page "From Syncfusion".
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/syncfusion/default_doughnut.dart';
import 'package:chartjs_docs/migrate/syncfusion/default_pie.dart';
import 'package:chartjs_docs/migrate/syncfusion/rounded_doughnut.dart';
import 'package:chartjs_docs/migrate/syncfusion/semi_doughnut.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

const String _pies =
    'https://flutter.syncfusion.com/#/circular-charts/chart-types/pie/';

const String _doughnuts =
    'https://flutter.syncfusion.com/#/circular-charts/chart-types/doughnut/';

/// The page "Migrate doughnut and pie charts from Syncfusion": the pie and
/// doughnut demos of the Syncfusion Flutter gallery.
DocPageContent syncfusionPieMigrationPage() => migrationPage(
  chart: 'doughnut and pie',
  library: 'Syncfusion',
  version: '35.1.43',
  gallery: '${_pies}default-pie-chart',
  icon: Icons.swap_horiz,
  frame: const ReplicaFrame(background: Colors.white),
  kit: const CodeRegion('lib/migrate/syncfusion/sf_pie_kit.dart', 'sf-pie-kit'),
  credit: const Text(
    'The demos come from the Syncfusion Flutter gallery. The replicas are '
    'new code, and they use no Syncfusion code.',
  ),
  intro: const [
    DocParagraph(
      DocText(
        '`SfCircularChart` takes one `PieSeries` or `DoughnutSeries` with an '
        '`xValueMapper` and a `yValueMapper`. In the port, the chart is one '
        '`PieDataset` or `DoughnutDataset`: the x values go to '
        '`ChartConfig.labels`, the y values to `data`, and the palette colors '
        'to the slices by index.',
      ),
    ),
    DocParagraph(
      DocText(
        'Chart.js draws no data labels and has no exploded slice. The kit at '
        'the end of the page has two inline plugins for them, and a legend '
        'that goes right of a wide chart, as `LegendPosition.auto`.',
      ),
    ),
  ],
  mapping: const [
    (Text('SfCircularChart'), DocText('`ChartView(config: ChartConfig())`')),
    (Text('PieSeries'), DocText('`PieDataset`')),
    (Text('DoughnutSeries'), DocText('`DoughnutDataset`')),
    (Text("radius: '80%'"), DocText('`radius: PercentRadius(80)`')),
    (Text("innerRadius: '60%'"), DocText('`cutout: PercentRadius(60)`')),
    (
      Text('startAngle / endAngle'),
      DocText('`rotation` and `circumference`, in degrees from 12 o clock'),
    ),
    (
      Text('explode: true, explodeIndex'),
      DocText('`sfExplode(index)`: an inline plugin'),
    ),
    (
      Text('DataLabelSettings(isVisible: true)'),
      DocText('`sfPieLabels(text)`: an inline plugin'),
    ),
    (Text('onPointTap'), DocText('`onClick` with the hit elements')),
  ],
  demos: [
    ReplicaDemo(
      id: 'sf-pie-default',
      title: const Text('Default pie chart'),
      original: '${_pies}default-pie-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/default_pie.dart',
        'sf-default-pie',
      ),
      notes: const [
        DocText(
          '`startAngle: 90` starts the first slice at 3 o clock: '
          '`rotation: 90`. A circular series has a radius of 80 % of the plot.',
        ),
        DocText(
          '`explodeIndex` moves one slice out by 10 % of the radius. Chart.js '
          'takes one `offset` for all slices: `sfExplode` moves the arc during '
          'the draw. `onPointTap` is `onClick`: a tap on a slice sets the '
          'index in the state, and the new config explodes that slice.',
        ),
        DocText(
          'An inside data label is black or white by the brightness of the '
          'slice color, as Syncfusion picks it.',
        ),
      ],
      replica: (_) => const SfDefaultPie(),
    ),
    ReplicaDemo(
      id: 'sf-doughnut-default',
      title: const Text('Default doughnut chart'),
      original: '${_doughnuts}default-doughnut-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/default_doughnut.dart',
        'sf-default-doughnut',
      ),
      notes: const [
        DocText(
          'A `DoughnutSeries` has a hole of 50 % of the radius by default: '
          '`cutout: PercentRadius(50)`. It starts at 12 o clock, as Chart.js.',
        ),
        DocText(
          'The tooltip `format` `point.x : point.y%` is the label callback of '
          '`sfPieTooltip`. The tap explodes a slice, as in the default pie. '
          'The replica gives no label to the three small slices, which have no '
          'room in the ring: `minAngle: 20`.',
        ),
      ],
      replica: (_) => const SfDefaultDoughnut(),
    ),
    ReplicaDemo(
      id: 'sf-doughnut-rounded',
      title: const Text('Rounded corners'),
      original: '${_doughnuts}doughnut-with-rounded-corners',
      region: const CodeRegion(
        'lib/migrate/syncfusion/rounded_doughnut.dart',
        'sf-rounded-doughnut',
      ),
      notes: const [
        DocText(
          '`cornerStyle: CornerStyle.bothCurve` rounds both ends of each '
          'slice. Chart.js rounds the corners of an arc by `borderRadius` '
          'and limits a corner to half the width of the ring: '
          '`borderRadius: 100` gives round ends.',
        ),
        DocText('`animationDuration: 0` is `ChartAnimation.none`.'),
      ],
      replica: (_) => const SfRoundedDoughnut(),
    ),
    ReplicaDemo(
      id: 'sf-doughnut-semi',
      title: const Text('Semi-doughnut chart'),
      original: '${_doughnuts}semi-doughnut-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/semi_doughnut.dart',
        'sf-semi-doughnut',
      ),
      notes: const [
        DocText(
          '`startAngle: 270` and `endAngle: 90` draw the upper half from 9 o '
          'clock: `rotation: -90` and `circumference: 180`. Syncfusion gives '
          'the radius as a part of the whole circle. Chart.js fits the half '
          'ring into the plot with twice that radius, so the replica takes '
          'half of 59 %.',
        ),
        DocText(
          '`labelPosition: ChartDataLabelPosition.outside` puts each label '
          'outside the ring, at the end of a connector line in the slice '
          'color: `sfPieLabels(outside: true)`. The settings panel of the '
          'demo, with the start and end angles, has no replica.',
        ),
      ],
      replica: (_) => const SfSemiDoughnut(),
    ),
  ],
);
