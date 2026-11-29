// Original code, not ported from Chart.js: the area page "From Syncfusion".
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/syncfusion/default_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/empty_points_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/range_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/spline_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/stacked_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/stacked_area_100.dart';
import 'package:chartjs_docs/migrate/syncfusion/step_area.dart';
import 'package:chartjs_docs/migrate/syncfusion/vertical_gradient.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

const String _demos =
    'https://flutter.syncfusion.com/#/cartesian-charts/chart-types/';
const String _areas = '${_demos}area/';
const String _gradients =
    'https://flutter.syncfusion.com/#/cartesian-charts/series-features/gradient/';

/// The page "Migrate area charts from Syncfusion": the area chart demos of
/// the Syncfusion Flutter gallery.
DocPageContent syncfusionAreaMigrationPage() => migrationPage(
  chart: 'area',
  library: 'Syncfusion',
  version: '35.1.43',
  gallery: '${_areas}default-area-chart',
  icon: Icons.swap_horiz,
  frame: const ReplicaFrame(background: Colors.white),
  kit: const CodeRegion(
    'lib/migrate/syncfusion/sf_area_kit.dart',
    'sf-area-kit',
  ),
  credit: const Text(
    'The demos come from the Syncfusion Flutter gallery. The replicas are '
    'new code, and they use no Syncfusion code.',
  ),
  intro: const [
    DocParagraph(
      DocText(
        '`SfCartesianChart` takes an `AreaSeries`, a `SplineAreaSeries` or a '
        '`StepAreaSeries`. In the port, each one is a `LineDataset` with a '
        '`fill`: the curve and the steps are options of the line. The '
        'replicas set the colors of the Syncfusion light Material 3 theme. '
        'The area parts are in `sf_area_kit.dart` at the end of the page, '
        'and the axes and the title come from the kit of the bar page.',
      ),
    ),
  ],
  mapping: const [
    (Text('SfCartesianChart'), DocText('`ChartView(config: ChartConfig())`')),
    (
      Text('AreaSeries'),
      DocText('`LineDataset(fill: .toStart, ...)`: `sfArea` of the kit'),
    ),
    (
      Text('dataSource, xValueMapper, yValueMapper'),
      DocText('`data: .points([DataPoint.time(x, y)])`'),
    ),
    (
      Text('opacity, color.withValues(alpha: ...)'),
      DocText('the alpha of the `backgroundColor`'),
    ),
    (
      Text('borderColor, borderWidth'),
      DocText('`borderColor` and `borderWidth`: no border by default'),
    ),
    (Text('DateTimeAxis'), DocText('`TimeAxis`: `sfDateAxis` of the kit')),
    (Text('NumericAxis'), DocText('`LinearAxis`: `sfValueAxis`')),
    (Text("labelFormat: '{value}M'"), DocText('a tick `callback`')),
    (
      Text('TooltipBehavior(enable: true)'),
      DocText('`sfAreaTooltip`: the point nearest to the pointer'),
    ),
    (
      Text('Legend(isVisible: true)'),
      DocText('`sfLegend(SfAreaIcon())`: the area icon of Syncfusion'),
    ),
  ],
  demos: [
    ReplicaDemo(
      id: 'sf-area-default',
      title: const Text('Default area chart'),
      original: '${_areas}default-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/default_area.dart',
        'sf-default-area',
      ),
      notes: const [
        DocText(
          '`AreaSeries` with `opacity: 0.7` is a `LineDataset` with '
          '`fill: .toStart` and its color at 0.7 alpha. Its `borderColor` is '
          'transparent by default, so the line has no border: '
          '`borderWidth: 0`.',
        ),
        DocText(
          '`DateTimeAxis` with `interval: 1` and `intervalType: years` is a '
          '`TimeAxis` with `unit: .year`. Syncfusion picks the range 2 to 4 '
          'of the value axis by itself. The replica sets `min` and `max`.',
        ),
        DocText(
          'The tooltip shows the series name, then the year and the value of '
          'the point nearest to the pointer, as `TooltipBehavior` does.',
        ),
      ],
      replica: (_) => const SfDefaultArea(),
    ),
    ReplicaDemo(
      id: 'sf-area-spline',
      title: const Text('Spline area chart'),
      original: '${_demos}spline-area/spline-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/spline_area.dart',
        'sf-spline-area',
      ),
      notes: const [
        DocText(
          '`SplineAreaSeries` is a `LineDataset` with a fill and a curve. The '
          'default `splineType` of Syncfusion is the natural spline: '
          '`cubicInterpolationMode: NaturalCurve()`, the class of the '
          'shadcn/ui replicas.',
        ),
        DocText(
          'The demo gives the fill its color at 0.6 alpha and a '
          '`borderColor`. Syncfusion then draws a border of 2 px, the '
          'default `borderWidth`.',
        ),
        DocText(
          'The x values are numbers: a `LinearAxis` with `stepSize: 1`, and '
          '`DataPoint(year, value)` items.',
        ),
      ],
      replica: (_) => const SfSplineArea(),
    ),
    ReplicaDemo(
      id: 'sf-area-step',
      title: const Text('Step area chart'),
      original: '${_demos}step-area/step-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/step_area.dart',
        'sf-step-area',
      ),
      notes: const [
        DocText(
          '`StepAreaSeries` is a `LineDataset` with a fill and '
          '`stepped: SteppedLine.after`: the line keeps the value of a '
          'point up to the next point, and steps there.',
        ),
        DocText(
          "`labelFormat: '{value}°C'` with `interval: 2` and `maximum: 16` "
          'is a tick `callback`, `stepSize: 2` and `max: 16`. The '
          '`DateTimeAxis` shows the day of each date.',
        ),
      ],
      replica: (_) => const SfStepArea(),
    ),
    ReplicaDemo(
      id: 'sf-area-stacked',
      title: const Text('Stacked area chart'),
      original: '${_demos}stacked-charts/stacked-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/stacked_area.dart',
        'sf-stacked-area',
      ),
      notes: const [
        DocText(
          '`StackedAreaSeries` is a `LineDataset` on a value axis with '
          '`stacked: StackMode.on`. The first area fills to 0, and each next '
          'area fills to the stack below it: `fill: .toStacked`. The lines '
          'are straight, so the edge of the fill is the line below.',
        ),
        DocText(
          "`TooltipBehavior(header: '', canShowMarker: false)` shows only the "
          'year and the value: `sfAreaTooltip(header: false, ...)`.',
        ),
      ],
      replica: (_) => const SfStackedArea(),
    ),
    ReplicaDemo(
      id: 'sf-area-stacked-100',
      title: const Text('100% stacked area chart'),
      original: '${_demos}100%25-stacked-charts/100%25-stacked-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/stacked_area_100.dart',
        'sf-stacked-area-100',
      ),
      notes: const [
        DocText(
          '`StackedArea100Series` shows the share of each series in the total '
          'of its year. Chart.js has no such option. The replica gives each '
          'dataset the shares in percent, on a stacked axis from 0 to 100.',
        ),
        DocText(
          'The tooltip shows the value of the data, not the share. Its text '
          'function reads the data at the index of the item.',
        ),
      ],
      replica: (_) => const SfStackedArea100(),
    ),
    ReplicaDemo(
      id: 'sf-area-vertical-gradient',
      title: const Text('Vertical gradient'),
      original: '${_gradients}vertical-gradient',
      region: const CodeRegion(
        'lib/migrate/syncfusion/vertical_gradient.dart',
        'sf-vertical-gradient',
      ),
      notes: const [
        DocText(
          'The `gradient` of a series is a `ChartGradient.linear` in '
          '`backgroundColor`. Its coordinates are pixels of the canvas: a '
          'resolver reads the pixels of the bottom of the plot and of the top '
          'value from the y scale. `begin: bottomCenter` puts the first color '
          'at the bottom, and `stops` are the `stops` of the gradient.',
        ),
        DocText(
          '`TrackballBehavior` shows the values of all series at the year '
          'under the pointer: `IndexInteractionMode`, a shared tooltip and an '
          'inline plugin that draws the line of the trackball.',
        ),
        DocText(
          '`labelPlacement: LabelPlacement.onTicks` is `offset: false` of the '
          '`CategoryAxis`, and `labelRotation: -45` is a rotation of 45 '
          'degrees.',
        ),
      ],
      replica: (_) => const SfVerticalGradient(),
    ),
    ReplicaDemo(
      id: 'sf-area-empty-points',
      title: const Text('Area with empty points'),
      original: '${_areas}area-with-empty-points',
      region: const CodeRegion(
        'lib/migrate/syncfusion/empty_points_area.dart',
        'sf-empty-points-area',
      ),
      notes: const [
        DocText(
          'A data item with no y value is an empty point. Syncfusion leaves a '
          'gap there, as Chart.js does for a `null` value: '
          '`DataPoint(2005, null)`. The line and the area stop at the gap.',
        ),
        DocText(
          '`numberFormat: NumberFormat.compact()` writes 220M for 220000000: '
          '`sfCompactTick` of the bar kit as the tick `callback`.',
        ),
      ],
      replica: (_) => const SfEmptyPointsArea(),
    ),
    ReplicaDemo(
      id: 'sf-area-range',
      title: const Text('Range area chart'),
      original: '${_demos}range-area/range-area-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/range_area.dart',
        'sf-range-area',
      ),
      notes: const [
        DocText(
          '`RangeAreaSeries` with `highValueMapper` and `lowValueMapper` is '
          'two `LineDataset`s: one edge, and the other edge with '
          '`fill: .toPrevious`. The fill is the range between them. '
          '`borderDrawMode: excludeSides` draws the border on the two edges '
          'only, as the two lines do.',
        ),
        DocText(
          'The legend shows the series once: a legend `filter` hides the '
          'first edge. The tooltip shows the high and the low of the date '
          'with one decimal place (`decimalPlaces: 1`).',
        ),
        DocText(
          'The demo draws a new random walk with `Random.secure` at each '
          'start. The replica takes the same walk with a fixed seed.',
        ),
      ],
      replica: (_) => const SfRangeArea(),
    ),
  ],
);
