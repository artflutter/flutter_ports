// Original code, not ported from Chart.js: the bubble page "From Syncfusion".
// Each note is one long text, split over lines of the source.

import 'package:chartjs_docs/migrate/syncfusion/colored_bubble.dart';
import 'package:chartjs_docs/migrate/syncfusion/default_bubble.dart';
import 'package:chartjs_docs/migrate/syncfusion/gradient_bubble.dart';
import 'package:chartjs_docs/migrate/syncfusion/multiple_bubble.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/replica_block.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

const String _bubbles =
    'https://flutter.syncfusion.com/#/cartesian-charts/chart-types/bubble/';

/// The page "Migrate bubble charts from Syncfusion": the bubble chart demos
/// of the Syncfusion Flutter gallery.
DocPageContent syncfusionBubbleMigrationPage() => migrationPage(
  chart: 'bubble',
  library: 'Syncfusion',
  version: '35.1.43',
  gallery: '${_bubbles}default-bubble-chart',
  icon: Icons.swap_horiz,
  frame: const ReplicaFrame(background: Colors.white),
  kit: const CodeRegion(
    'lib/migrate/syncfusion/sf_bubble_kit.dart',
    'sf-bubble-kit',
  ),
  credit: const Text(
    'The demos come from the Syncfusion Flutter gallery. The replicas are '
    'new code, and they use no Syncfusion code.',
  ),
  intro: const [
    DocParagraph(
      DocText(
        '`SfCartesianChart` takes a `BubbleSeries` with a `sizeValueMapper`. '
        'In the port, each series is a `BubbleDataset` of '
        '`DataPoint.bubble(x, y, r)` items. Syncfusion scales the size of '
        'each bubble to a radius: `sfBubbleRadius` of the kit at the end of '
        'the page gives the same radius in pixels.',
      ),
    ),
  ],
  mapping: const [
    (Text('SfCartesianChart'), DocText('`ChartView(config: ChartConfig())`')),
    (Text('BubbleSeries'), DocText('`BubbleDataset`: `sfBubbles` of the kit')),
    (
      Text('xValueMapper, yValueMapper, sizeValueMapper'),
      DocText('`data: [DataPoint.bubble(x, y, radius)]`'),
    ),
    (
      Text('minimumRadius: 3, maximumRadius: 10'),
      DocText('`sfBubbleRadius(size, maxSize)`: 2 × (3 + 7 × size / max)'),
    ),
    (Text('opacity: 0.7'), DocText('the alpha of the `backgroundColor`')),
    (
      Text('TooltipBehavior(format: ...)'),
      DocText('`sfBubbleTooltip(text: ...)`: the lines of the bubble'),
    ),
  ],
  demos: [
    ReplicaDemo(
      id: 'sf-bubble-default',
      title: const Text('Default bubble chart'),
      original: '${_bubbles}default-bubble-chart',
      region: const CodeRegion(
        'lib/migrate/syncfusion/default_bubble.dart',
        'sf-default-bubble',
      ),
      notes: const [
        DocText(
          '`sizeValueMapper` gives the size of a bubble. Syncfusion scales it '
          'from `minimumRadius` 3 to `maximumRadius` 10 by the largest size, '
          'and draws a circle of twice that radius. Chart.js takes the radius '
          'in pixels: `sfBubbleRadius` computes it.',
        ),
        DocText(
          'The tooltip `format` with `point.x`, `point.y` and `point.size` is '
          'a label callback that writes the four lines of the bubble.',
        ),
      ],
      replica: (_) => const SfDefaultBubble(),
    ),
    ReplicaDemo(
      id: 'sf-bubble-multiple',
      title: const Text('Bubble with multiple series'),
      original: '${_bubbles}bubble-with-multiple-series',
      region: const CodeRegion(
        'lib/migrate/syncfusion/multiple_bubble.dart',
        'sf-multiple-bubble',
      ),
      notes: const [
        DocText(
          'Each `BubbleSeries` is a `BubbleDataset` with a color of the '
          'palette. Syncfusion scales the sizes of each series by the largest '
          'size of that series, so the replica computes the radii for each '
          'series.',
        ),
        DocText(
          'Syncfusion draws each series over the series before it. Chart.js '
          'draws the first dataset on top: `order: -i` gives the order of '
          'Syncfusion, and `reverse: true` of the legend keeps the order of '
          'the series in the legend.',
        ),
      ],
      replica: (_) => const SfMultipleBubble(),
    ),
    ReplicaDemo(
      id: 'sf-bubble-colors',
      title: const Text('Bubble with various colors'),
      original: '${_bubbles}bubble-with-various-colors',
      region: const CodeRegion(
        'lib/migrate/syncfusion/colored_bubble.dart',
        'sf-colored-bubble',
      ),
      notes: const [
        DocText(
          '`pointColorMapper` gives each bubble its color: '
          '`backgroundColor: .indexed([...])`, one paint for each data '
          'index.',
        ),
        DocText(
          'The x axis is a `CategoryAxis` of the country names. The x value '
          'of a `DataPoint.bubble` is the index of its label. '
          '`labelIntersectAction: rotate45` turns the labels 45 degrees when '
          'they do not fit: `maxRotation: 45`.',
        ),
        DocText(
          'With `minimum: 650000`, Syncfusion counts the ticks from the '
          'minimum: 650K, 750K and on. Chart.js puts its ticks at the '
          'multiples of the step. An `afterBuildTicks` hook gives the axis '
          'the ticks of Syncfusion.',
        ),
      ],
      replica: (_) => const SfColoredBubble(),
    ),
    ReplicaDemo(
      id: 'sf-bubble-gradient',
      title: const Text('Bubble filled with gradient'),
      original: '${_bubbles}bubble-filled-with-gradient',
      region: const CodeRegion(
        'lib/migrate/syncfusion/gradient_bubble.dart',
        'sf-gradient-bubble',
      ),
      notes: const [
        DocText(
          'Syncfusion gives each bubble the `gradient` over its own circle. '
          'In the port, a `ChartValue.resolver` makes a `ChartGradient.linear` '
          'for each bubble: it reads the center of the bubble from the x and '
          'the y scale, and the radius from the data.',
        ),
        DocText(
          r'A name with `\n` is a label of two lines: a `List<String>` in '
          '`labels`. `minimumRadius: 5` is the `min` of `sfBubbleRadius`.',
        ),
      ],
      replica: (_) => const SfGradientBubble(),
    ),
  ],
);
