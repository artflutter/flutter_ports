// Original code, not ported from Chart.js: the ApexCharts.js polar area page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/apexcharts_js/polar_basic.dart';
import 'package:chartjs_docs/migrate/apexcharts_js/polar_monochrome.dart';
import 'package:chartjs_docs/pages/migrate_apexcharts_js_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate polar area charts from ApexCharts.js": the polar area
/// demos of ApexCharts.js 4.7.0.
DocPageContent apexJsPolarMigrationPage() => migrationPage(
  chart: 'polar area',
  library: 'ApexCharts.js',
  version: apexJsVersion,
  gallery: '$apexJsDemos/polar-area-charts/',
  icon: Icons.swap_horiz,
  kit: apexJsKit,
  frame: const ReplicaFrame(background: Colors.white),
  credit: apexJsCredit,
  intro: const [
    DocParagraph(
      DocText(
        "An ApexCharts.js polar area chart has `chart: {type: 'polarArea'}` "
        'and the values in `series`. In the port, the chart is one '
        '`PolarAreaDataset` with the values in `data`, and a '
        '`RadialLinearAxis` gives the rings and the spokes.',
      ),
    ),
    DocParagraph(
      DocText(
        'The replicas take the pie parts of the kit: the legend right of the '
        'chart, the tooltip in the color of the slice and the `responsive` '
        'box. The look is in the shared code at the end of the page.',
      ),
    ),
  ],
  mapping: const [
    (Text("chart: {type: 'polarArea'}"), DocText('`PolarAreaDataset`')),
    (Text('series: [14, 23, ...]'), DocText('`data: [14, 23, ...]`')),
    (Text('fill: {opacity: 0.8}'), DocText('the alpha of `backgroundColor`')),
    (
      Text('plotOptions.polarArea.rings'),
      DocText('`grid` of the `RadialLinearAxis`'),
    ),
    (
      Text('plotOptions.polarArea.spokes'),
      DocText('`angleLinesDisplay` and `angleLinesColor`'),
    ),
    (Text('yaxis: {show: false}'), DocText('`AxisTicks(display: false)`')),
  ],
  demos: [
    apexJsDemo(
      'apexjs-polar-basic',
      folder: 'polar-area-charts',
      file: 'basic-polar-area',
      title: const Text('Basic Polar Area'),
      notes: const [
        DocText(
          'ApexCharts.js draws rings and spokes of 1 px. Chart.js hides the '
          'angle lines of a polar area chart: `angleLinesDisplay: true` shows '
          'them. The labels of the scale have no box behind them: '
          '`showLabelBackdrop: false`. An `AxisGrid` of the axis replaces '
          'the grid of the polar area defaults, so it sets `circular: true` '
          'again.',
        ),
        DocText(
          'Nine slices take the five palette colors twice, with the fill at '
          '0.8 alpha and a white border of 2 px.',
        ),
      ],
      replica: (_) => const ApexJsPolarBasic(),
    ),
    apexJsDemo(
      'apexjs-polar-monochrome',
      folder: 'polar-area-charts',
      file: 'polar-area-monochrome',
      title: const Text('Polar Area Monochrome'),
      notes: const [
        DocText(
          '`theme.monochrome` with `shadeIntensity: 0.6` gives five shades of '
          '#008FFB: `apexJsMonochrome(5, intensity: 0.6)`. A border of the '
          'slice color (`stroke.colors: undefined`) is the same list in '
          '`borderColor`.',
        ),
        DocText(
          '`yaxis: {show: false}` and rings and spokes of 0 px hide the whole '
          'scale: `AxisGrid(display: false)` and `AxisTicks(display: false)`. '
          'The angle lines of a polar area chart are off by default.',
        ),
      ],
      replica: (_) => const ApexJsPolarMonochrome(),
    ),
  ],
);
