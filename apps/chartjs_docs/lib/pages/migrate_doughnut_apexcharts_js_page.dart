// Original code, not ported from Chart.js: the ApexCharts.js pie page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/pie_donut.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_donut_update.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_gradient_donut.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_monochrome.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_pattern_donut.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_semi_donut.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/pie_simple.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate doughnut and pie charts from ApexCharts.js": the pie
/// and donut demos of ApexCharts.js 4.7.0.
DocPageContent apexJsPieMigrationPage() => migrationPage(
  chart: 'doughnut and pie',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/pie-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        "An ApexCharts.js pie has `chart: {type: 'pie'}` or `'donut'`, the "
        'values in `series` and the names in `labels`. In the port, the chart '
        'is one `PieDataset` or `DoughnutDataset` with the values in `data` '
        'and the names in `ChartConfig.labels`. The colors go to the slices '
        'by index.',
      ),
    ),
    DocParagraph(
      DocText(
        'The replicas copy the pie defaults of ApexCharts.js: the five colors '
        'of `palette1`, a white border of 2 px, the percent on each slice, the '
        'legend right of the pie and a tooltip in the color of the slice. The '
        'look is in the shared code at the end of the page.',
      ),
    ),
  ],
  mapping: const [
    (Text("chart: {type: 'pie'}"), DocText('`PieDataset`')),
    (Text("chart: {type: 'donut'}"), DocText('`DoughnutDataset`')),
    (Text('series: [44, 55, ...]'), DocText('`data: [44, 55, ...]`')),
    (Text('labels: [...]'), DocText('`ChartConfig.labels`')),
    (
      Text("plotOptions.pie.donut.size: '65%'"),
      DocText('`cutout: PercentRadius(65)`'),
    ),
    (
      Text('plotOptions.pie.startAngle / endAngle'),
      DocText('`rotation` and `circumference`, in degrees'),
    ),
    (
      Text('dataLabels on the slices'),
      DocText('an inline plugin (`apexJsPieLabels`)'),
    ),
    (
      Text("legend: {position: 'right'}"),
      DocText('`LegendOptions(position: .right, align: .start)`'),
    ),
  ],
  demos: [
    apexJsDemo(
      'apexjs-pie-simple',
      folder: 'pie-charts',
      file: 'simple-pie',
      title: const Text('Simple Pie Chart'),
      notes: const [
        DocText(
          'A pie of ApexCharts.js has a white border of 2 px and no offset on '
          'hover: `hoverOffset: 0`. The radius is the plot size divided by '
          '2.05: `radius: PercentRadius(97.5)`.',
        ),
        DocText(
          'Chart.js draws no text on a slice. An inline plugin of the kit '
          'writes the percent of each slice of more than 10° at 80 % of the '
          'radius, with the black shadow of ApexCharts.js.',
        ),
        DocText(
          'The `responsive` option makes the chart 200 px wide with the legend '
          'under it below 480 px. A `LayoutBuilder` gives the config the '
          'narrow form.',
        ),
      ],
      replica: (_) => const ApexJsPieSimple(),
    ),
    apexJsDemo(
      'apexjs-pie-donut',
      folder: 'pie-charts',
      file: 'simple-donut',
      title: const Text('Simple Donut'),
      notes: const [
        DocText(
          "`chart: {type: 'donut'}` is a `DoughnutDataset`. The hole of "
          "ApexCharts.js is 65 % of the radius (`donut.size: '65%'`): "
          '`cutout: PercentRadius(65)`. The percent of a slice is in the '
          'middle of the ring.',
        ),
        DocText(
          'The demo has no `labels`: ApexCharts.js names the slices series-1 '
          'to series-5. The replica gives these names in `ChartConfig.labels`.',
        ),
      ],
      replica: (_) => const ApexJsPieDonut(),
    ),
    apexJsDemo(
      'apexjs-pie-monochrome',
      folder: 'pie-charts',
      file: 'monochrome-pie',
      title: const Text('Monochrome Pie'),
      notes: const [
        DocText(
          '`theme: {monochrome: {enabled: true}}` gives each slice a shade of '
          '#008FFB: each shade is 65 / 6 % nearer to white than the shade '
          'before it. `apexJsMonochrome` of the kit makes the six colors.',
        ),
        DocText(
          'The `dataLabels.formatter` returns two lines: the day and the '
          'percent. The `text` function of the label plugin returns the same '
          'lines, 5 px further in (`offset: -5`). The legend is off: '
          '`LegendOptions(display: false)`.',
        ),
      ],
      replica: (_) => const ApexJsPieMonochrome(),
    ),
    apexJsDemo(
      'apexjs-pie-gradient-donut',
      folder: 'pie-charts',
      file: 'gradient-donut',
      title: const Text('Gradient Donut'),
      notes: const [
        DocText(
          "`fill: {type: 'gradient'}` of a donut is a radial gradient around "
          'the center: the slice color to 80 % of the radius, then 35 % '
          'lighter at the edge. A resolver of `backgroundColor` makes a '
          '`ChartGradient.radial` for each slice from the chart area.',
        ),
        DocText(
          '`startAngle: -90` starts the first slice at 9 o clock: '
          '`rotation: -90`. The `legend.formatter` adds the value to the '
          'name. The legend items of the kit give the text and the solid '
          'color of each slice.',
        ),
      ],
      replica: (_) => const ApexJsPieGradientDonut(),
    ),
    apexJsDemo(
      'apexjs-pie-semi-donut',
      folder: 'pie-charts',
      file: 'semi-donut',
      title: const Text('Semi Donut'),
      notes: const [
        DocText(
          '`startAngle: -90` and `endAngle: 90` draw half a ring from 9 o '
          'clock to 3 o clock: `rotation: -90` and `circumference: 180`.',
        ),
        DocText(
          'ApexCharts.js keeps the space of the whole circle, and '
          '`grid.padding.bottom: -100` cuts the empty half. Chart.js fits '
          'half a ring into a low chart area by itself: the replica is 170 px '
          'high, with the 10 px of `offsetY` as top padding.',
        ),
      ],
      replica: (_) => const ApexJsPieSemiDonut(),
    ),
    apexJsDemo(
      'apexjs-pie-pattern-donut',
      folder: 'pie-charts',
      file: 'donut-with-pattern',
      title: const Text('Donut with Pattern'),
      notes: const [
        DocText(
          "`fill: {type: 'pattern'}` fills each slice with a pattern of 6 x 6 "
          'px in the slice color. The replica draws each tile into an image, '
          'and a `ChartPattern` repeats it.',
        ),
        DocText(
          '`chart.dropShadow` puts a shadow under the slices. An inline plugin '
          'sets the shadow of the canvas before the datasets draw and removes '
          'it after them.',
        ),
        DocText(
          '`donut.labels` with `total.showAlways` writes Total and the sum in '
          'the hole, or the name and the value of the hovered slice. A second '
          'inline plugin reads `getActiveElements` and writes the two lines.',
        ),
      ],
      replica: (_) => const ApexJsPiePatternDonut(),
    ),
    apexJsDemo(
      'apexjs-pie-donut-update',
      folder: 'pie-charts',
      file: 'donut-update',
      title: const Text('Donut Update'),
      notes: const [
        DocText(
          'The buttons call `chart.updateSeries` with a new array. In the '
          'replica, each button gives the state a new list, and the build '
          'gives the `ChartView` a new config. The chart animates from the old '
          'slices to the new ones.',
        ),
        DocText(
          'A new slice takes the next palette color: the five colors repeat. '
          'Under 480 px the legend is off, as in the `responsive` option.',
        ),
      ],
      replica: (_) => const ApexJsPieDonutUpdate(),
    ),
  ],
);
