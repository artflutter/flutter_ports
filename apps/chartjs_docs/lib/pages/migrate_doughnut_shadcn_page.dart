// Original code, not ported from Chart.js: the shadcn/ui pie page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/shadcn/pie_donut.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_donut_active.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_donut_text.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_interactive.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_label.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_label_custom.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_label_list.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_legend.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_separator_none.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_simple.dart';
import 'package:chartjs_docs/migrate/shadcn/pie_stacked.dart';
import 'package:chartjs_docs/pages/migrate_shadcn_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate doughnut and pie charts from shadcn/ui": the pie chart
/// demos of shadcn/ui.
DocPageContent shadcnPieMigrationPage() => migrationPage(
  chart: 'doughnut and pie',
  library: 'shadcn/ui',
  version: 'at commit $shadcnCommit',
  gallery: 'https://ui.shadcn.com/charts/pie#charts',
  icon: Icons.swap_horiz,
  kit: shadcnKit,
  frame: shadcnFrame,
  credit: shadcnCredit,
  intro: const [
    DocParagraph(
      DocText(
        'A shadcn/ui pie chart is a Recharts `PieChart` with one `<Pie>` for '
        'each ring. The port takes a `PieDataset`, or a `DoughnutDataset` '
        'for a ring with a hole. Each data item of Recharts is one value of '
        'the dataset, and its `fill` is one color of `backgroundColor`.',
      ),
    ),
    DocParagraph(
      DocText(
        "Recharts draws the sectors counterclockwise from 3 o'clock. Chart.js "
        'draws them clockwise from the top. The replicas give the sectors in '
        "the reverse order with `rotation: 90`, which starts at 3 o'clock: "
        'the picture is the same.',
      ),
    ),
    ...shadcnIntro,
  ],
  mapping: const [
    (
      Text('<PieChart>'),
      DocText('`ShadcnChart` with a `ChartConfig` of one or more datasets'),
    ),
    (
      Text('<Pie data={chartData} dataKey="visitors" nameKey="browser" />'),
      DocText('`PieDataset(data: [...])` and `labels: [...]`'),
    ),
    (
      Text('fill: "var(--color-chrome)" of each item'),
      DocText('`backgroundColor: .indexed([...])`'),
    ),
    (
      Text('outerRadius="80%", the default'),
      DocText('`radius: PercentRadius(80)`'),
    ),
    (
      Text('innerRadius={60}'),
      DocText('`cutout: PercentRadius(60)` of an outer radius of 100 px'),
    ),
    (
      Text('startAngle={0}, counterclockwise'),
      DocText('reversed data, `rotation: 90`'),
    ),
    (
      Text('className="mx-auto aspect-square max-h-[250px]"'),
      DocText('a `SizedBox` of 250 × 250 px in the middle of the card'),
    ),
    (
      Text('<ChartTooltipContent hideLabel />'),
      DocText('`shadcnPieTooltip`: the tooltip at the pointer'),
    ),
  ],
  demos: [
    shadcnDemo(
      'pie-simple',
      title: const Text('Pie Chart'),
      notes: const [
        DocText(
          'A `<Pie>` with the default `outerRadius` of 80 % is a `PieDataset` '
          'with `radius: PercentRadius(80)`. shadcn/ui hides the white stroke '
          'of the sectors: `borderWidth: 0`.',
        ),
        DocText(
          '`nameKey="browser"` gives the name of each row of the tooltip: '
          '`nameFromLabel: true` takes the label of the sector. The tooltip '
          'follows the pointer, because a pie has no index axis.',
        ),
      ],
      replica: (_) => const ShadcnPieSimple(),
    ),
    shadcnDemo(
      'pie-donut',
      title: const Text('Pie Chart - Donut'),
      notes: const [
        DocText(
          '`innerRadius={60}` cuts a hole of 60 px in the middle: a '
          '`DoughnutDataset` with a `cutout`. Chart.js reads a pixel '
          '`cutout` as a part of the largest radius, and applies that part '
          'to the outer radius. The outer radius is 100 px, so '
          '`PercentRadius(60)` gives the hole of 60 px.',
        ),
      ],
      replica: (_) => const ShadcnPieDonut(),
    ),
    shadcnDemo(
      'pie-separator-none',
      title: const Text('Pie Chart - Separator None'),
      notes: const [
        DocText(
          '`stroke="0"` draws no stroke between the sectors: `borderWidth: 0`. '
          'The default white stroke of Recharts is also transparent in a '
          '`ChartContainer`, so the two blocks look the same.',
        ),
      ],
      replica: (_) => const ShadcnPieSeparatorNone(),
    ),
    shadcnDemo(
      'pie-label',
      title: const Text('Pie Chart - Label'),
      notes: const [
        DocText(
          '`<Pie label />` writes the value of each sector 20 px out of the '
          'sector, with a line in the color of the sector. Chart.js has no '
          'such label: `shadcnPieLabels(lines: true)` of the shared code is an '
          'inline plugin that draws them after the datasets.',
        ),
        DocText(
          'The labels need room on the left and on the right. The replica '
          'keeps the pie radius of 100 px and gives the canvas more width.',
        ),
      ],
      replica: (_) => const ShadcnPieLabel(),
    ),
    shadcnDemo(
      'pie-label-list',
      title: const Text('Pie Chart - Label List'),
      notes: const [
        DocText(
          '`<LabelList dataKey="browser" />` in the `<Pie>` writes the name of '
          'each browser in the middle of its sector, in the background color: '
          '`shadcnPieLabels(at: .inside, color: Shadcn.background)`.',
        ),
        DocText(
          '`nameKey="visitors"` of the tooltip gives each row the name '
          'Visitors: `ShadcnTooltipContent(name: ...)`.',
        ),
      ],
      replica: (_) => const ShadcnPieLabelList(),
    ),
    shadcnDemo(
      'pie-label-custom',
      title: const Text('Pie Chart - Custom Label'),
      notes: const [
        DocText(
          'A `label` function with `labelLine={false}` writes the visitors '
          'outside each sector, with no line: `shadcnPieLabels` with no '
          '`lines`.',
        ),
      ],
      replica: (_) => const ShadcnPieLabelCustom(),
    ),
    shadcnDemo(
      'pie-legend',
      title: const Text('Pie Chart - Legend'),
      notes: const [
        DocText(
          '`<ChartLegend content={<ChartLegendContent nameKey="browser" />} />` '
          'is the legend of Chart.js under the pie, with the label of each '
          'sector: `shadcnLegend`. The data is in the reverse order, so '
          '`reverse: true` gives the legend the order of the block.',
        ),
        DocText(
          'The block has no tooltip: `TooltipOptions(enabled: false)`. The '
          'chart box is 300 px, and the legend takes a part of it.',
        ),
      ],
      replica: (_) => const ShadcnPieLegend(),
    ),
    shadcnDemo(
      'pie-donut-text',
      title: const Text('Pie Chart - Donut with Text'),
      notes: const [
        DocText(
          'The `<Label>` in the `<Pie>` writes the total and the word Visitors '
          'in the middle of the ring. In the port, an inline plugin draws the '
          'two texts after the datasets, at the center of the first arc.',
        ),
      ],
      replica: (_) => const ShadcnPieDonutText(),
    ),
    shadcnDemo(
      'pie-donut-active',
      title: const Text('Pie Chart - Donut Active'),
      notes: const [
        DocText(
          'The `shape` function draws the sector of `ACTIVE_INDEX` with an '
          '`outerRadius` 10 px larger. Chart.js has no option for one larger '
          'sector: an inline plugin sets the radius of that arc before the '
          'dataset draws, and puts it back after the draw. The animations '
          'and the hit test keep the radius of the chart.',
        ),
      ],
      replica: (_) => const ShadcnPieDonutActive(),
    ),
    shadcnDemo(
      'pie-stacked',
      title: const Text('Pie Chart - Stacked'),
      notes: const [
        DocText(
          'Two `<Pie>` elements make a pie of 60 px and a ring from 70 to 90 '
          'px. Chart.js gives the rings of a doughnut chart parts of one '
          'radius by `weight`. Three datasets share 90 px from the outside '
          'in: the ring (weight 20), a transparent gap (weight 10) and the '
          'pie (weight 60).',
        ),
        DocText(
          '`labelKey` gives the tooltip the name of the ring as its label: '
          '`labelFromDataset: true`. A tooltip `filter` leaves out the gap.',
        ),
      ],
      replica: (_) => const ShadcnPieStacked(),
    ),
    shadcnDemo(
      'pie-interactive',
      title: const Text('Pie Chart - Interactive'),
      notes: const [
        DocText(
          'The `Select` sets `activeMonth`, and `renderPieShape` draws the '
          'sector of that month 10 px larger, with a ring from 12 to 25 px '
          'outside it. An inline plugin of the config sets the radius of that '
          'arc before the dataset draws and draws the ring after it. The '
          'select gives a new config, and the chart updates.',
        ),
        DocText(
          'The `<Label>` shows the visitors of the month: a second inline '
          'plugin writes the text in the middle of the ring.',
        ),
      ],
      replica: (_) => const ShadcnPieInteractive(),
    ),
  ],
);
