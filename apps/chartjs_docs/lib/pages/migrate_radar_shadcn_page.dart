// Original code, not ported from Chart.js: the shadcn/ui radar page.
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/shadcn/radar_default.dart';
import 'package:chartjs_docs/migrate/shadcn/radar_dots.dart';
import 'package:chartjs_docs/migrate/shadcn/radar_grid_circle.dart';
import 'package:chartjs_docs/migrate/shadcn/radar_lines_only.dart';
import 'package:chartjs_docs/migrate/shadcn/radar_multiple.dart';
import 'package:chartjs_docs/pages/migrate_shadcn_page.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:material_ui/material_ui.dart';

/// The page "Migrate radar charts from shadcn/ui": the radar chart demos of
/// shadcn/ui.
DocPageContent shadcnRadarMigrationPage() => migrationPage(
  chart: 'radar',
  library: 'shadcn/ui',
  version: 'at commit $shadcnCommit',
  gallery: 'https://ui.shadcn.com/charts/radar#charts',
  icon: Icons.swap_horiz,
  kit: shadcnKit,
  frame: shadcnFrame,
  credit: shadcnCredit,
  intro: const [
    DocParagraph(
      DocText(
        'A shadcn/ui radar chart is a Recharts `RadarChart` with a '
        '`PolarGrid`, a `PolarAngleAxis` and one `<Radar>` for each series. '
        'The port takes one `RadarDataset` for each `<Radar>`, the months in '
        '`ChartConfig.labels`, and a `RadialLinearAxis` for the grid and the '
        'names around the chart.',
      ),
    ),
    DocParagraph(
      DocText(
        'The tooltip of Recharts shows the month of the angle under the '
        'pointer. The kit has an interaction mode for it, `ShadcnRadarMode`: '
        'it picks the spoke nearest to the pointer and the point of each '
        'radar on that spoke.',
      ),
    ),
    ...shadcnIntro,
  ],
  mapping: const [
    (
      Text('<RadarChart data={chartData}>'),
      DocText('`ShadcnChart` with a `ChartConfig` of `RadarDataset`s'),
    ),
    (
      Text('<Radar dataKey="desktop" fill=... fillOpacity={0.6} />'),
      DocText("`shadcnRadar('Desktop', values, color)` of the kit"),
    ),
    (Text('<PolarAngleAxis dataKey="month" />'), DocText('`labels: months`')),
    (
      Text('<PolarGrid />'),
      DocText('`grid` and the angle lines of `RadialLinearAxis`'),
    ),
    (Text('gridType="circle"'), DocText('`AxisGrid(circular: true)`')),
    (Text('radialLines={false}'), DocText('`angleLinesDisplay: false`')),
    (Text('dot={{r: 4}}'), DocText('`pointRadius: .constant(4)`')),
  ],
  demos: [
    shadcnDemo(
      'radar-default',
      title: const Text('Radar Chart'),
      notes: const [
        DocText(
          'A `<Radar>` fills its shape at `fillOpacity` with no outline: the '
          'alpha of `backgroundColor` and `borderWidth: 0`. The radius axis '
          'of Recharts has no labels here, and its nice ticks give the rings '
          'at 80, 160, 240 and 320: `AxisTicks(display: false, stepSize: 80)` '
          'with `max: 320`.',
        ),
        DocText(
          'The polygon grid and the spokes are the default of a radar chart '
          'in Chart.js. The kit gives them the border color.',
        ),
      ],
      replica: (_) => const ShadcnRadarDefault(),
    ),
    shadcnDemo(
      'radar-dots',
      title: const Text('Radar Chart - Dots'),
      notes: const [
        DocText(
          '`dot={{r: 4, fillOpacity: 1}}` draws a point of 4 px at each '
          'month: `pointRadius: .constant(4)`, the `dots` parameter of '
          '`shadcnRadar`.',
        ),
      ],
      replica: (_) => const ShadcnRadarDots(),
    ),
    shadcnDemo(
      'radar-multiple',
      title: const Text('Radar Chart - Multiple'),
      notes: const [
        DocText(
          'Two `<Radar>` elements are two `RadarDataset`s. Recharts draws the '
          'second one over the first. Chart.js draws the first dataset on '
          'top: `order: -1` puts the mobile radar on top.',
        ),
        DocText(
          'The second `<Radar>` has no `fillOpacity`: it fills at full alpha. '
          'The tooltip has `indicator="line"`.',
        ),
      ],
      replica: (_) => const ShadcnRadarMultiple(),
    ),
    shadcnDemo(
      'radar-lines-only',
      title: const Text('Radar Chart - Lines Only'),
      notes: const [
        DocText(
          '`fillOpacity={0}` with a `stroke` of 2 px draws only the outline: '
          '`fill: FillTarget.none` and `borderWidth: 2`, the parameters '
          '`fillOpacity: 0` and `strokeWidth: 2` of `shadcnRadar`.',
        ),
        DocText(
          '`<PolarGrid radialLines={false} />` draws the rings with no '
          'spokes: `angleLinesDisplay: false`.',
        ),
      ],
      replica: (_) => const ShadcnRadarLinesOnly(),
    ),
    shadcnDemo(
      'radar-grid-circle',
      title: const Text('Radar Chart - Grid Circle'),
      notes: const [
        DocText(
          '`<PolarGrid gridType="circle" />` draws round rings: '
          '`AxisGrid(circular: true)`, the parameter `circle` of '
          '`shadcnRadarAxis`. The tooltip has `hideLabel`.',
        ),
      ],
      replica: (_) => const ShadcnRadarGridCircle(),
    ),
  ],
);
