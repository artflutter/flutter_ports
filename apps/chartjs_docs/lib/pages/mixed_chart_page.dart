// Ported from Chart.js v4.6.1 docs/charts/mixed.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/mixed_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

/// The content of the mixed chart page.
DocPageContent mixedChartPage() => const DocPageContent(
  tabTitle: 'Mixed Chart Types',
  title: Text('Mixed Chart Types'),
  navLabel: Text('Mixed chart'),
  icon: Icons.insights,
  intro: [
    DocParagraph(
      DocText(
        'A mixed chart combines two or more chart types. A common example is '
        'a bar chart that also has a line dataset.',
      ),
    ),
    DocParagraph(
      DocText(
        'In the port, the class of each dataset gives its type: a '
        '`BarDataset` draws bars and a `LineDataset` draws a line. '
        '`ChartConfig` has no `type` parameter. The class of the first '
        'dataset gives the type of the chart.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A bar dataset and a line dataset in one chart',
      variants: [
        ExampleVariant(
          name: 'Mixed',
          label: Text('Mixed'),
          config: mixedChart,
          region: CodeRegion('$mixedExamples/basic.dart', 'mixed-basic'),
        ),
      ],
    ),
    DocParagraph(
      DocText(
        'The chart applies the defaults of a chart type only to the datasets '
        'of that type. It does not merge them at the chart level. Each '
        'dataset takes the defaults of its own class, and the scales take '
        'the axis types of the datasets.',
      ),
    ),
  ],
  sections: [
    DocSection(
      id: 'drawing-order',
      title: Text('Drawing order'),
      body: [
        DocParagraph(
          DocText(
            'By default, the first dataset draws on top. The `order` '
            'parameter of a dataset changes this. Its default is `0`. The '
            'order also affects the stacks, the legend and the tooltip. It '
            'is the same as a new order of the datasets.',
          ),
        ),
        DocParagraph(
          DocText(
            'The `order` is a weight, not a place. The chart draws a dataset '
            'with a higher number first, so a dataset with a lower number '
            'draws over it.',
          ),
        ),
        LiveExample(
          id: 'order',
          description: 'A line dataset over a bar dataset',
          variants: [
            ExampleVariant(
              name: 'order',
              label: Text('order: 2 and 1'),
              config: orderedChart,
              region: CodeRegion('$mixedExamples/order.dart', 'mixed-order'),
            ),
            ExampleVariant(
              name: 'no order',
              label: Text('No order'),
              config: unorderedChart,
              region: CodeRegion(
                '$mixedExamples/no_order.dart',
                'mixed-no-order',
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
