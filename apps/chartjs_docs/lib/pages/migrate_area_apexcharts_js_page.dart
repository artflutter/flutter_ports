// Original code, not ported from Chart.js: the ApexCharts.js area page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/area_basic.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_datetime.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_github.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_irregular.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_missing.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_multi_axis.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_negative.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/area_stacked.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate area charts from ApexCharts.js": the area demos of
/// ApexCharts.js 4.7.0. The demo "Spline Area" is on the line page.
DocPageContent apexJsAreaMigrationPage() => migrationPage(
  chart: 'area',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/area-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        "An ApexCharts.js area chart has `chart: {type: 'area'}`. In the "
        'port, each series is a `LineDataset` with a `fill`. The default '
        'fill of ApexCharts.js is a vertical gradient. The demo "Spline Area" '
        'is on the page of the line charts.',
      ),
    ),
    ...apexJsIntro,
  ],
  mapping: const [
    (
      Text('new ApexCharts(el, options).render()'),
      DocText('`ChartView(config: ChartConfig(...))`'),
    ),
    (
      Text("chart: {type: 'area'}"),
      DocText('`LineDataset(fill: .toStart, ...)`'),
    ),
    (
      Text("fill: {type: 'gradient'}, the default"),
      DocText('`ChartGradient.linear` in a `ChartValue.resolver`'),
    ),
    (Text('stroke.width of an area: 4'), DocText('`borderWidth: 4`')),
    (
      Text("stroke: {curve: 'straight'}"),
      DocText('no option: the `tension` is 0'),
    ),
    (
      Text("labels with xaxis: {type: 'datetime'}"),
      DocText('`TimeAxis`, and `data: .points([DataPoint.time(date, y)])`'),
    ),
    (
      Text('title, subtitle'),
      DocText('`TitleOptions` and `SubtitleOptions` in `pluginOptions`'),
    ),
    (
      Text('yaxis: {opposite: true}'),
      DocText('`position: .right` of the value axis'),
    ),
    (Text('one series'), DocText('`LegendOptions(display: false)`: no legend')),
  ],
  demos: [
    apexJsDemo(
      'apexjs-area-basic',
      folder: 'area-charts',
      file: 'basic-area',
      title: const Text('Basic Area Chart'),
      notes: const [
        DocText(
          "`chart: {type: 'area'}` is a `LineDataset` with `fill: .toStart` "
          'and the gradient of `apexAreaFill`. The stroke of an area is 4 px '
          'wide.',
        ),
        DocText(
          "`labels` of dates with `xaxis: {type: 'datetime'}` is a `TimeAxis` "
          'of days: the data are points of a time and a price. '
          '`yaxis: {opposite: true}` puts the value axis on the right.',
        ),
        DocText(
          'The subtitle is a `SubtitleOptions` under the title. ApexCharts.js '
          'shows no legend for one series. The zoom of the demo is off, so '
          'the replica has no toolbar.',
        ),
      ],
      replica: (_) => const ApexJsAreaBasic(),
    ),
    apexJsDemo(
      'apexjs-area-negative',
      folder: 'area-charts',
      file: 'area-with-negative',
      title: const Text('Area with Negative Values'),
      notes: const [
        DocText(
          '`plotOptions.line.colors` with `threshold: 0` colors the area '
          'above 0 and the area below 0. In the port, the fill target has two '
          'colors: `FillTarget.toOrigin.split(above: ..., below: ...)`.',
        ),
        DocText(
          '`stroke: {width: 0}` is `borderWidth: 0`: the chart draws no '
          'line. The replica gives the two areas the opacity 0.65 of the top '
          'of the default gradient of ApexCharts.js.',
        ),
      ],
      replica: (_) => const ApexJsAreaNegative(),
    ),
    apexJsDemo(
      'apexjs-area-stacked',
      folder: 'area-charts',
      file: 'stacked-area',
      title: const Text('Stacked Area'),
      notes: const [
        DocText(
          '`chart: {stacked: true}` stacks the value axis: `stacked: true` of '
          '`apexJsValueAxis`. The first area fills to the bottom, and each '
          'next area fills to the line below it: `fill: .toPrevious`.',
        ),
        DocText(
          "`stroke: {curve: 'monotoneCubic'}` is "
          '`MonotoneCubicInterpolationMode()`. `fill.gradient` with '
          '`opacityFrom: 0.6` and `opacityTo: 0.8` is '
          '`apexAreaFill(color, from: 0.6, to: 0.8)`.',
        ),
        DocText(
          'The demo page replaces `Math.random` with a generator of seed 42. '
          'The replica has the values that this generator gives.',
        ),
      ],
      replica: (_) => const ApexJsAreaStacked(),
    ),
    apexJsDemo(
      'apexjs-area-missing',
      folder: 'area-charts',
      file: 'area-with-missing-data',
      title: const Text('Area with Missing / Null values'),
      notes: const [
        DocText(
          'A `null` value is a gap: `DataPoint.time(date, null)`. The line and '
          'the area stop at the gap, as in ApexCharts.js.',
        ),
        DocText(
          "`fill: {type: 'pattern'}` with `verticalLines` is a `ChartPattern` "
          'in `backgroundColor`: a tile of 5 x 6 px with a vertical line. '
          '`Picture.toImageSync` of `dart:ui` makes the tile when the library '
          'loads.',
        ),
        DocText(
          '`tooltip: {intersect: true, shared: false}` shows the point under '
          'the pointer: `NearestInteractionMode` with `intersect: true`. '
          '`chart.animations: {enabled: false}` is `ChartAnimation.none`.',
        ),
      ],
      replica: (_) => const ApexJsAreaMissing(),
    ),
    apexJsDemo(
      'apexjs-area-datetime',
      folder: 'area-charts',
      file: 'area-datetime',
      title: const Text('Area Chart - Datetime X-Axis'),
      notes: const [
        DocText(
          'The buttons of the page call `chart.zoomX(min, max)`. The replica '
          'gives the zoom range to the zoom plugin: `zoomTo` of the shared '
          '`ApexZoom`. At the start, the button 1Y is active, and the x axis '
          'starts at `xaxis.min`, 1 Mar 2012.',
        ),
        DocText(
          '`annotations.yaxis` and `annotations.xaxis` draw a dashed line with '
          'a label: `apexAnnotations` of the shared code, an inline plugin '
          'that draws after the datasets. The data is the data file of the '
          'apexcharts_flutter replica of this demo.',
        ),
        DocText(
          '`tickAmount: 6` gives at most 7 labels: `maxTicksLimit: 7`. '
          '`tooltip.x.format` is the `tooltipFormat` of the time axis.',
        ),
      ],
      replica: (_) => const ApexJsAreaDatetime(),
    ),
    apexJsDemo(
      'apexjs-area-github',
      folder: 'area-charts',
      file: 'area-github-style',
      title: const Text('Github Style'),
      notes: const [
        DocText(
          'The lower chart is a brush: `chart.brush` with the target '
          '`chartyear`, and `chart.selection` from 15 Feb 2016 to 14 Feb '
          '2017. The replica keeps the selection in the state of the widget. '
          'A drag on the lower chart moves the selection, or draws a new '
          'one. The upper chart then gets a new `ChartConfig` with the `min` '
          'and the `max` of its time axis.',
        ),
        DocText(
          'An inline plugin draws the selection rectangle after the datasets '
          'of the lower chart. `getValueForPixel` of its x scale turns the '
          'pointer into a time. The text of the commits is the sum of the '
          'commits in the selection: `getSeriesTotalXRange` of ApexCharts.js.',
        ),
        DocText(
          "`stroke: {width: 0}` and `fill: {type: 'solid', opacity: 1}` give "
          'an area with no line. `chart.background` is a `ColoredBox` behind '
          'each chart. The replica shows an icon in place of the image of '
          'the user, and the lower chart has no toolbar.',
        ),
      ],
      replica: (_) => const ApexJsAreaGithub(),
    ),
    apexJsDemo(
      'apexjs-area-irregular',
      folder: 'area-charts',
      file: 'timeseries-with-irregular-data',
      title: const Text('Irregular Timeseries'),
      notes: const [
        DocText(
          'The three series start and end on other days. Each one is a list '
          'of `DataPoint.time` items on one `TimeAxis` with `min` and `max`, '
          'from 1 Jan to 20 Jan 2014.',
        ),
        DocText(
          'The shared tooltip shows the series at the date under the pointer. '
          'The `IndexInteractionMode` of Chart.js joins the items at one '
          'index, and here one index is another date in each series. The '
          'replica gives a small subclass of `InteractionMode`: the nearest '
          'point in x, and the point of each other series at the same x.',
        ),
        DocText(
          '`yaxis.labels.formatter` is the tick `callback`, and the tooltip '
          'shows the values with the same function. `rotate: -15` with '
          '`rotateAlways` is `minRotation: 15` and `maxRotation: 15`.',
        ),
      ],
      replica: (_) => const ApexJsAreaIrregular(),
    ),
    apexJsDemo(
      'apexjs-area-multi-axis',
      folder: 'area-charts',
      file: 'multi-axis-with-seriesname-arrays',
      title: const Text('Multiple Y-Axis with Series Name Arrays'),
      notes: const [
        DocText(
          '`yaxis` with two objects is two `LinearAxis` objects in `scales`, '
          'the second with `position: .right` (`opposite: true`). '
          '`seriesName: [...]` of an axis is the `yAxis` of each dataset: the '
          'dataset names its axis by the axis object.',
        ),
        DocText(
          '`axisBorder`, `axisTicks`, `labels.style` and `title.style` with a '
          'color are the `border`, the `tickColor` of the grid, the tick '
          '`color` and the `AxisTitle` of each axis. Only the first axis '
          'draws the grid lines: `drawOnChartArea: false` on the second.',
        ),
        DocText(
          '`stroke.width` and `stroke.dashArray` with one item for each series '
          'are the `borderWidth` and the `borderDash` of each dataset.',
        ),
      ],
      replica: (_) => const ApexJsAreaMultiAxis(),
    ),
  ],
);
