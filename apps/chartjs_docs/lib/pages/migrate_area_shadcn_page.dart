// Original code, not ported from Chart.js: the shadcn/ui area page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/shadcn/area_axes.dart';
import 'package:chartjs_docs/migrate/shadcn/area_default.dart';
import 'package:chartjs_docs/migrate/shadcn/area_gradient.dart';
import 'package:chartjs_docs/migrate/shadcn/area_icons.dart';
import 'package:chartjs_docs/migrate/shadcn/area_interactive.dart';
import 'package:chartjs_docs/migrate/shadcn/area_legend.dart';
import 'package:chartjs_docs/migrate/shadcn/area_linear.dart';
import 'package:chartjs_docs/migrate/shadcn/area_stacked.dart';
import 'package:chartjs_docs/migrate/shadcn/area_stacked_expand.dart';
import 'package:chartjs_docs/migrate/shadcn/area_step.dart';
import 'package:chartjs_docs/pages/migrate_shadcn_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate area charts from shadcn/ui": the area chart demos of
/// shadcn/ui.
DocPageContent shadcnAreaMigrationPage() => migrationPage(
  chart: 'area',
  library: 'shadcn/ui',
  version: 'at commit $shadcnCommit',
  gallery: 'https://ui.shadcn.com/charts/area#charts',
  icon: Icons.swap_horiz,
  kit: shadcnKit,
  frame: shadcnFrame,
  credit: shadcnCredit,
  intro: const [
    DocParagraph(
      DocText(
        'A shadcn/ui area chart is a Recharts `AreaChart` in a '
        '`ChartContainer`. Each `<Area>` becomes a `LineDataset` with a '
        '`fill`. The fill goes to the origin, or to the dataset below in a '
        'stack. `fillOpacity` is the alpha of the `backgroundColor`.',
      ),
    ),
    ...shadcnIntro,
  ],
  mapping: const [
    (
      Text('<ChartContainer config={chartConfig}>'),
      DocText('`ShadcnChart`: a `ChartView` with the tooltip widget'),
    ),
    (
      Text('<AreaChart data={chartData}>'),
      DocText('`ChartConfig( labels: ...)`'),
    ),
    (
      Text('<Area dataKey="desktop" fill="..." stroke="..." />'),
      DocText(
        '`LineDataset(label: ..., data: ..., fill: .toOrigin, '
        'backgroundColor: ..., borderColor: ...)`',
      ),
    ),
    (
      Text('fillOpacity={0.4}'),
      DocText('the alpha of the `backgroundColor`: `0x66` is 0.4'),
    ),
    (Text('the stroke of 1 px'), DocText('`borderWidth: 1`')),
    (
      Text('type="natural"'),
      DocText('`cubicInterpolationMode: NaturalCurve()`'),
    ),
    (
      Text('<CartesianGrid vertical={false} />'),
      DocText('the grid of the value axis, no grid on the category axis'),
    ),
    (
      Text('margin={{left: 12, right: 12}}'),
      DocText('`padding: EdgeInsets.symmetric(horizontal: 12)`'),
    ),
    (
      Text('<ChartTooltip content={<ChartTooltipContent />} />'),
      DocText(
        '`TooltipOptions(enabled: false, external: ...)` in '
        '`pluginOptions` and a widget',
      ),
    ),
    (Text('aspect-video'), DocText('`aspectRatio: 16 / 9`')),
  ],
  demos: [
    shadcnDemo(
      'area-default',
      title: const Text('Area Chart'),
      notes: const [
        DocText(
          'An `<Area>` is a line with a fill: `fill: .toOrigin` fills to 0, '
          'the bottom of the value axis. `fillOpacity={0.4}` is the alpha of '
          'the `backgroundColor`.',
        ),
        DocText(
          'Recharts draws the stroke of an area 1 px wide: `borderWidth: 1`. '
          'An area has no dots: `pointRadius: .constant(0)`. The active dot '
          'on a hover is 4 px: `pointHoverRadius: .constant(4)`.',
        ),
        DocText(
          '`indicator="line"` gives the tooltip a bar before the name. With '
          'one row, the label goes next to the bar.',
        ),
      ],
      replica: (_) => const ShadcnAreaDefault(),
    ),
    shadcnDemo(
      'area-linear',
      title: const Text('Area Chart - Linear'),
      notes: const [
        DocText(
          '`type="linear"` needs no option. The `tension` of Chart.js is 0. '
          'Thus the area has straight edges from one month to the next.',
        ),
        DocText(
          '`hideLabel` hides the month in the tooltip. The default indicator '
          'is the dot.',
        ),
      ],
      replica: (_) => const ShadcnAreaLinear(),
    ),
    shadcnDemo(
      'area-step',
      title: const Text('Area Chart - Step'),
      notes: const [
        DocText(
          '`type="step"` is `stepped: SteppedLine.middle`: the step is '
          'halfway between two months. The fill follows the steps.',
        ),
        DocText(
          'The series has the icon `Activity` of lucide in `chartConfig`. The '
          'tooltip shows the icon in place of the dot: `icons` of '
          '`ShadcnTooltipContent`, by series name. Flutter has no lucide '
          'icons. The replica takes `Icons.monitor_heart`, a pulse line in a '
          'heart.',
        ),
      ],
      replica: (_) => const ShadcnAreaStep(),
    ),
    shadcnDemo(
      'area-stacked',
      title: const Text('Area Chart - Stacked'),
      notes: const [
        DocText(
          '`stackId="a"` stacks the areas: `stacked: true` on the value axis. '
          'The first area fills to 0 (`fill: .toOrigin`), and the next area '
          'fills to the line of the area below it (`fill: .toPrevious`).',
        ),
        DocText(
          'Do not use `fill: .toStacked` with a curve. For that fill, Chart.js '
          'builds the line below from straight segments, and thin gaps show '
          'between the curves.',
        ),
        DocText(
          'Recharts draws the areas in the order of the JSX, from the bottom '
          'of the stack. The datasets have the same order, so the tooltip '
          'lists Mobile first, as in Recharts.',
        ),
      ],
      replica: (_) => const ShadcnAreaStacked(),
    ),
    shadcnDemo(
      'area-legend',
      title: const Text('Area Chart - Legend'),
      notes: const [
        DocText(
          '`ChartLegendContent` is the legend of Chart.js under the chart: '
          '`shadcnAreaLegend` of the shared code, with an 8 px square of 2 px '
          'corners before each name.',
        ),
        DocText(
          'The square of shadcn/ui has the stroke color of the area. The '
          'default legend of Chart.js fills the square with the '
          '`backgroundColor`, here the light fill. A `generateLabels` '
          'function calls the default function and puts the stroke color '
          'into each square.',
        ),
      ],
      replica: (_) => const ShadcnAreaLegend(),
    ),
    shadcnDemo(
      'area-stacked-expand',
      title: const Text('Area Chart - Stacked Expanded'),
      notes: const [
        DocText(
          '`stackOffset="expand"` shows the share of each series in the total '
          'of its month, from 0 to 1. Chart.js has no such option. The '
          'replica gives each dataset the shares, and the value axis goes '
          'from 0 to 1.',
        ),
        DocText(
          'The tooltip of Recharts shows the values of the data, not the '
          'shares. The `value` function of `ShadcnTooltipContent` reads the '
          'value of the data at the index of the item.',
        ),
        DocText(
          '`fillOpacity={0.1}` of the bottom area is the alpha 0.1 of its '
          '`backgroundColor`. `margin={{top: 12}}` is the top of `padding`.',
        ),
      ],
      replica: (_) => const ShadcnAreaStackedExpand(),
    ),
    shadcnDemo(
      'area-axes',
      title: const Text('Area Chart - Axes'),
      notes: const [
        DocText(
          '`<YAxis tickCount={3} />` shows the value axis with three ticks. '
          '`rechartsRange(values, ticks: 3)` of the shared code gives the '
          'range and the step of Recharts. `tickLine={false}` is `drawTicks: '
          'false`, and `axisLine={false}` is `border: AxisBorder(display: '
          'false)`.',
        ),
        DocText(
          'Recharts gives a `YAxis` 60 px, and `margin={{left: -20}}` moves '
          'it 20 px out of the chart. The `afterFit` function of the axis '
          'sets its width to 40 px.',
        ),
      ],
      replica: (_) => const ShadcnAreaAxes(),
    ),
    shadcnDemo(
      'area-gradient',
      title: const Text('Area Chart - Gradient'),
      notes: const [
        DocText(
          'The SVG `<linearGradient>` of an area is a `ChartGradient.linear` '
          'in `backgroundColor`. Its coordinates are pixels of the canvas, so '
          'a resolver reads the pixels of the top and the bottom of the area '
          'from the y scale: `.resolver((context) => ...)`.',
        ),
        DocText(
          '`fillOpacity={0.4}` multiplies the alpha of the two stops: 0.8 '
          'becomes 0.32, and 0.1 becomes 0.04. The `stops` 0.05 and 0.95 are '
          'the offsets 5 % and 95 %.',
        ),
      ],
      replica: (_) => const ShadcnAreaGradient(),
    ),
    shadcnDemo(
      'area-icons',
      title: const Text('Area Chart - Icons'),
      notes: const [
        DocText(
          'Each series has an `icon` in `chartConfig`. The legend and the '
          'tooltip show the icon in place of the color square. In the legend, '
          'the icon is a point style: `ShadcnIconStyle` of the shared code '
          'draws the glyph of a Material icon, and `usePointStyle: true` '
          'shows it.',
        ),
        DocText(
          '`shadcnIconItems` gives each legend item its icon by series name. '
          'In the tooltip, the `icons` map of `ShadcnTooltipContent` does the '
          'same. `TrendingDown` and `TrendingUp` of lucide are '
          '`Icons.trending_down` and `Icons.trending_up`.',
        ),
      ],
      replica: (_) => const ShadcnAreaIcons(),
    ),
    shadcnDemo(
      'area-interactive',
      title: const Text('Area Chart - Interactive'),
      notes: const [
        DocText(
          'The `Select` of the time range is a state of the widget. A new '
          'value builds a new `ChartConfig` with the days of the range. The '
          '`Select` shows from 640 px, as `hidden sm:flex` does. On a narrow '
          'screen, the chart shows the last 3 months.',
        ),
        DocText(
          'This block sets no `fillOpacity`. Recharts then takes 0.6, so the '
          'stops of the gradients are 0.48 and 0.06. The x axis skips labels '
          'with `autoSkipPadding: 32`, the `minTickGap={32}` of Recharts.',
        ),
      ],
      replica: (_) => const ShadcnAreaInteractive(),
    ),
  ],
);
