// Ported from Chart.js v4.6.1 docs/charts/bubble.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/bubble_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the table of dataset properties.
const List<DocProperty> bubbleProperties = [
  DocProperty(
    'backgroundColor',
    section: 'styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'borderColor',
    section: 'styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty('borderWidth', section: 'styling', type: 'double', fallback: '1'),
  DocProperty(
    'clip',
    section: 'general',
    type: 'ChartClip',
    fallback: 'undefined',
  ),
  DocProperty(
    'data',
    section: 'data-structure',
    type: 'List<DataPoint>',
    fallback: 'required',
  ),
  DocProperty(
    'drawActiveElementsOnTop',
    section: 'general',
    type: 'bool',
    fallback: 'true',
  ),
  DocProperty(
    'hoverBackgroundColor',
    section: 'interactions',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderColor',
    section: 'interactions',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderWidth',
    section: 'interactions',
    type: 'double',
    fallback: '1',
  ),
  DocProperty(
    'hoverRadius',
    section: 'interactions',
    type: 'double',
    fallback: '4',
  ),
  DocProperty('label', section: 'general', type: 'String', fallback: "''"),
  DocProperty('order', section: 'general', type: 'int', fallback: '0'),
  DocProperty(
    'pointStyle',
    section: 'styling',
    type: 'PointStyle',
    fallback: 'CirclePointStyle()',
  ),
  DocProperty('radius', section: 'styling', type: 'double', fallback: '3'),
  DocProperty(
    'shadow',
    section: 'styling',
    type: 'ChartShadow',
    fallback: 'no shadow',
  ),
  DocProperty(
    'xAxis',
    section: 'general',
    type: 'ChartAxis',
    fallback: 'first x axis',
  ),
  DocProperty(
    'yAxis',
    section: 'general',
    type: 'ChartAxis',
    fallback: 'first y axis',
  ),
];

/// The content of the bubble chart page.
DocPageContent bubbleChartPage() => DocPageContent(
  tabTitle: 'Bubble Chart',
  title: const Text('Bubble Chart'),
  navLabel: const Text('Bubble chart'),
  icon: Icons.bubble_chart,
  intro: [
    const DocParagraph(
      DocText(
        'A bubble chart shows three dimensions of data at the same time. The '
        'first two dimensions give the place of the bubble on the horizontal '
        'axis and on the vertical axis. The third dimension is the size of '
        'the bubble.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A bubble chart of two bubbles',
      variants: [
        ExampleVariant(
          name: 'Basic',
          label: const Text('Basic'),
          config: basicBubble,
          region: const CodeRegion(
            '$bubbleExamples/basic.dart',
            'bubble-basic',
          ),
        ),
      ],
    ),
  ],
  sections: [
    DocSection(
      id: 'dataset-properties',
      title: const Text('Dataset Properties'),
      body: [
        const DocParagraph(
          DocText('The chart reads an option from these scopes:'),
        ),
        const DocTable([
          (
            Text('BubbleDataset(...)'),
            DocText('The options of this dataset only.'),
          ),
          (
            Text('datasetDefaults: [BubbleDataset(...)]'),
            DocText(
              'The options of all bubble datasets, in '
              '`ChartConfig.datasetDefaults`.',
            ),
          ),
          (
            Text('ChartElements(point: ...)'),
            DocText(
              'The options of all point elements, in `ChartConfig.elements`. '
              'A bubble is a point element.',
            ),
          ),
          (
            Text('ChartConfig(...)'),
            DocText('The options of the whole chart.'),
          ),
        ]),
        LiveExample(
          id: 'scopes',
          description: 'A bubble chart with options in three scopes',
          variants: [
            ExampleVariant(
              name: 'Scopes',
              label: const Text('Scopes'),
              config: scopedBubble,
              region: const CodeRegion(
                '$bubbleExamples/scopes.dart',
                'bubble-scopes',
              ),
            ),
          ],
        ),
        const DocParagraph(
          DocText(
            'Each dataset has properties. These properties set the look of '
            'that dataset. For example, a dataset usually sets the color of '
            'its bubbles. Each option is a named parameter of `BubbleDataset`, '
            'with the name of Chart.js.',
          ),
        ),
        const DocPropertyTable(bubbleProperties),
        const DocParagraph(
          DocText(
            'If a dataset does not set a value, the chart reads the next '
            'scope. A `null` parameter writes no key.',
          ),
        ),
        const DocTip(
          DocText(
            'Chart.js also has `hitRadius` and `rotation` on a bubble dataset. '
            '`BubbleDataset` does not have them: set them for all bubbles in '
            '`ChartElements(point: PointElementStyle(hitRadius: ..., '
            'rotation: ...))`.',
          ),
        ),
      ],
      subsections: [
        DocSection(
          id: 'general',
          title: const Text('General'),
          body: [
            const DocTable([
              (
                Text('clip'),
                DocText(
                  'How the chart clips the dataset at the chart area. A '
                  'positive value permits overflow. A negative value clips '
                  'that number of pixels inside the chart area. '
                  '`ChartClip.none` draws with no clip.',
                ),
              ),
              (
                Text('drawActiveElementsOnTop'),
                DocText(
                  'If `true`, the chart draws a bubble under the pointer over '
                  'the other bubbles of the dataset.',
                ),
              ),
              (
                Text('label'),
                DocText(
                  'The name of the dataset in the legend and in the tooltip.',
                ),
              ),
              (
                Text('order'),
                DocText(
                  'The draw order of the dataset. The value also sets the '
                  'order of the tooltip and of the legend.',
                ),
              ),
            ]),
            LiveExample(
              id: 'active-on-top',
              description: 'A bubble chart with two bubbles that overlap',
              hint: const Text('Move the pointer over the lower bubble.'),
              variants: [
                for (final onTop in const [true, false])
                  ExampleVariant(
                    name: 'drawActiveElementsOnTop: $onTop',
                    label: Text('drawActiveElementsOnTop: $onTop'),
                    config: activeBubble(onTop: onTop),
                    region: const CodeRegion(
                      '$bubbleExamples/active_on_top.dart',
                      'bubble-active-on-top',
                    ),
                  ),
              ],
            ),
          ],
        ),
        DocSection(
          id: 'styling',
          title: const Text('Styling'),
          body: [
            const DocParagraph(
              DocText('These properties set the style of each bubble.'),
            ),
            const DocTable([
              (
                Text('backgroundColor'),
                DocText('The fill color of the bubble.'),
              ),
              (Text('borderColor'), DocText('The border color of the bubble.')),
              (
                Text('borderWidth'),
                DocText('The border width of the bubble in pixels.'),
              ),
              (
                Text('pointStyle'),
                DocText(
                  'The shape of the bubble: a `PointStyle`, for example '
                  '`RectRotPointStyle()`.',
                ),
              ),
              (
                Text('radius'),
                DocText(
                  'The radius of a bubble in pixels, for a data point with no '
                  '`r` value.',
                ),
              ),
              (
                Text('shadow'),
                DocText(
                  'The shadow of the bubbles: a `ChartShadow`. The shadow is '
                  'not a Chart.js option.',
                ),
              ),
            ]),
            LiveExample(
              id: 'styling',
              description: 'A bubble chart with a bubble style',
              variants: [
                ExampleVariant(
                  name: 'Colors',
                  label: const Text('Colors'),
                  config: styledBubble,
                  region: const CodeRegion(
                    '$bubbleExamples/styling.dart',
                    'bubble-styling',
                  ),
                ),
                for (final (label, style) in const [
                  ('RectRotPointStyle', RectRotPointStyle()),
                  ('TrianglePointStyle', TrianglePointStyle()),
                  ('StarPointStyle', StarPointStyle()),
                ])
                  ExampleVariant(
                    name: label,
                    label: Text(label),
                    config: styleBubble(style),
                    region: const CodeRegion(
                      '$bubbleExamples/point_style.dart',
                      'bubble-point-style',
                    ),
                  ),
                ExampleVariant(
                  name: 'radius',
                  label: const Text('radius'),
                  config: radiusBubble,
                  region: const CodeRegion(
                    '$bubbleExamples/radius.dart',
                    'bubble-radius',
                  ),
                ),
              ],
            ),
            const DocParagraph(
              DocText(
                'If a value is not set, the chart reads the options of the '
                'point elements.',
              ),
            ),
          ],
        ),
        DocSection(
          id: 'interactions',
          title: const Text('Interactions'),
          body: [
            const DocParagraph(
              DocText(
                'These properties set the look of a bubble under the pointer.',
              ),
            ),
            const DocTable([
              (
                Text('hoverBackgroundColor'),
                DocText('The fill color of a bubble under the pointer.'),
              ),
              (
                Text('hoverBorderColor'),
                DocText('The border color of a bubble under the pointer.'),
              ),
              (
                Text('hoverBorderWidth'),
                DocText(
                  'The border width of a bubble under the pointer, in pixels.',
                ),
              ),
              (
                Text('hoverRadius'),
                DocText(
                  'The radius that a bubble under the pointer adds, in '
                  'pixels.',
                ),
              ),
            ]),
            LiveExample(
              id: 'interactions',
              description: 'A bubble chart with hover styles',
              hint: const Text('Move the pointer over a bubble, or tap it.'),
              variants: [
                ExampleVariant(
                  name: 'Hover',
                  label: const Text('Hover'),
                  config: hoverBubble,
                  region: const CodeRegion(
                    '$bubbleExamples/interactions.dart',
                    'bubble-interactions',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    const DocSection(
      id: 'default-options',
      title: Text('Default Options'),
      body: [
        DocParagraph(
          DocText(
            'To apply a setting to all bubble charts, change the global '
            'bubble chart settings. A change has an effect only on the charts '
            'that the app creates after the change. Existing charts do not '
            'change.',
          ),
        ),
        DocParagraph(
          DocText(
            'For example, this call sets `hoverRadius` to 8 for all bubble '
            'charts:',
          ),
        ),
        DocCode(CodeRegion('$bubbleExamples/defaults.dart', 'bubble-defaults')),
      ],
    ),
    DocSection(
      id: 'data-structure',
      title: const Text('Data Structure'),
      body: [
        const DocParagraph(
          DocText(
            'A `BubbleDataset` takes its data in `data`, a list of '
            '`DataPoint` items. `DataPoint.bubble(x, y, r)` holds the x '
            'value, the y value and the radius of the bubble.',
          ),
        ),
        const DocTip(
          DocText(
            'The radius `r` is not scaled by the chart. It is the radius in '
            'pixels of the bubble that the chart draws.',
          ),
        ),
        LiveExample(
          id: 'data',
          description: 'A bubble chart of four radii',
          variants: [
            ExampleVariant(
              name: 'Data',
              label: const Text('Data'),
              config: dataBubble,
              region: const CodeRegion(
                '$bubbleExamples/data.dart',
                'bubble-data',
              ),
            ),
          ],
        ),
      ],
    ),
    const DocSection(
      id: 'internal-data-format',
      title: Text('Internal Data Format'),
      body: [
        DocParagraph(
          DocText(
            'The chart keeps each parsed item as `{x, y, _custom}`. `_custom` '
            'is the radius.',
          ),
        ),
      ],
    ),
  ],
);
