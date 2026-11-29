// Ported from Chart.js v4.6.1 docs/charts/polar.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/polar_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the table of dataset properties.
const List<DocProperty> polarProperties = [
  DocProperty(
    'angle',
    section: 'general',
    type: 'double',
    fallback: '360 / data length',
  ),
  DocProperty(
    'backgroundColor',
    section: 'styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'borderAlign',
    section: 'border-alignment',
    type: 'ArcBorderAlign',
    fallback: 'ArcBorderAlign.center',
  ),
  DocProperty(
    'borderColor',
    section: 'styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: '#fff',
  ),
  DocProperty(
    'borderJoinStyle',
    section: 'styling',
    type: 'StrokeJoin',
    fallback: 'undefined',
  ),
  DocProperty(
    'borderRadius',
    section: 'styling',
    type: 'double',
    fallback: '0',
  ),
  DocProperty('borderWidth', section: 'styling', type: 'double', fallback: '2'),
  DocProperty(
    'clip',
    section: 'general',
    type: 'ChartClip',
    fallback: 'undefined',
  ),
  DocProperty(
    'data',
    section: 'data-structure',
    type: 'List<num?>',
    fallback: 'required',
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
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverOffset',
    section: 'interactions',
    type: 'double',
    fallback: 'undefined',
  ),
  DocProperty('label', section: 'general', type: 'String', fallback: "''"),
  DocProperty('offset', section: 'styling', type: 'double', fallback: '0'),
  DocProperty('order', section: 'general', type: 'int', fallback: '0'),
  DocProperty('selfJoin', section: 'styling', type: 'bool', fallback: 'false'),
  DocProperty(
    'shadow',
    section: 'styling',
    type: 'ChartShadow',
    fallback: 'no shadow',
  ),
  DocProperty('spacing', section: 'styling', type: 'double', fallback: '0'),
  DocProperty(
    'spacingMode',
    section: 'styling',
    type: 'ArcSpacingMode',
    fallback: 'ArcSpacingMode.proportional',
  ),
];

/// The content of the polar area chart page.
DocPageContent polarChartPage() => DocPageContent(
  tabTitle: 'Polar Area Chart',
  title: const Text('Polar Area Chart'),
  navLabel: const Text('Polar area chart'),
  icon: Icons.pie_chart_outline,
  intro: const [
    DocParagraph(
      DocText(
        'A polar area chart is like a pie chart, but each segment has the '
        'same angle. The radius of a segment shows its value.',
      ),
    ),
    DocParagraph(
      DocText(
        'This chart is useful to compare data as in a pie chart, and also '
        'show a scale of values. In the port, a `PolarAreaDataset` gives the '
        'type.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A polar area chart of five values',
      variants: [
        ExampleVariant(
          name: 'Polar area',
          label: Text('Polar area'),
          config: basicPolar,
          region: CodeRegion('$polarExamples/basic.dart', 'polar-basic'),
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
            Text('PolarAreaDataset(...)'),
            DocText('The options of this dataset only.'),
          ),
          (
            Text('datasetDefaults: [PolarAreaDataset(...)]'),
            DocText(
              'The options of all polar area datasets, in '
              '`ChartConfig.datasetDefaults`.',
            ),
          ),
          (
            Text('ChartElements(arc: ...)'),
            DocText(
              'The options of all arc elements, in `ChartConfig.elements`.',
            ),
          ),
          (
            Text('ChartConfig(...)'),
            DocText('The options of the whole chart.'),
          ),
        ]),
        const LiveExample(
          id: 'scopes',
          description: 'A polar area chart with options in three scopes',
          variants: [
            ExampleVariant(
              name: 'Scopes',
              label: Text('Scopes'),
              config: scopedPolar,
              region: CodeRegion('$polarExamples/scopes.dart', 'polar-scopes'),
            ),
          ],
        ),
        const DocParagraph(
          DocText(
            'Each dataset has properties. These properties set the look of '
            'that dataset. For example, a dataset usually sets the colors of '
            'its arcs. Each option is a named parameter of '
            '`PolarAreaDataset`, with the name of Chart.js.',
          ),
        ),
        const DocPropertyTable(polarProperties),
        const DocTip(
          DocText(
            'Chart.js also has `circular`, `borderDash` and '
            '`borderDashOffset` on the dataset. Set them for all arcs in '
            '`ChartElements(arc: ArcElementStyle(...))`. The hover forms of '
            'the dash and the join have no typed parameter.',
          ),
        ),
      ],
      subsections: [
        const DocSection(
          id: 'general',
          title: Text('General'),
          body: [
            DocTable([
              (
                Text('angle'),
                DocText(
                  'The angle of each arc, in degrees. By default, the arcs '
                  'share the circle in equal parts.',
                ),
              ),
              (
                Text('clip'),
                DocText(
                  'How the chart clips the dataset at the chart area. '
                  '`ChartClip.none` draws with no clip.',
                ),
              ),
            ]),
          ],
        ),
        const DocSection(
          id: 'styling',
          title: Text('Styling'),
          body: [
            DocParagraph(
              DocText('These properties set the style of each arc.'),
            ),
            DocTable([
              (Text('backgroundColor'), DocText('The fill color of the arc.')),
              (Text('borderColor'), DocText('The border color of the arc.')),
              (
                Text('borderJoinStyle'),
                DocText('The join of the border lines: a `StrokeJoin`.'),
              ),
              (
                Text('borderWidth'),
                DocText('The border width of the arc in pixels.'),
              ),
              (
                Text('circular'),
                DocText(
                  'By default the arc is curved. With `circular: false`, the '
                  'outer edge of the arc is a straight line.',
                ),
              ),
              (
                Text('spacing'),
                DocText('A fixed gap between the arcs, in pixels.'),
              ),
            ]),
            LiveExample(
              id: 'styling',
              description: 'A polar area chart with an arc style',
              variants: [
                ExampleVariant(
                  name: 'Border and offset',
                  label: Text('Border and offset'),
                  config: styledPolar,
                  region: CodeRegion(
                    '$polarExamples/styling.dart',
                    'polar-styling',
                  ),
                ),
                ExampleVariant(
                  name: 'circular: false',
                  label: Text('circular: false'),
                  config: flatPolar,
                  region: CodeRegion(
                    '$polarExamples/circular.dart',
                    'polar-circular',
                  ),
                ),
                ExampleVariant(
                  name: 'spacing',
                  label: Text('spacing'),
                  config: spacedPolar,
                  region: CodeRegion(
                    '$polarExamples/spacing.dart',
                    'polar-spacing',
                  ),
                ),
              ],
            ),
            DocParagraph(
              DocText(
                'If a value is not set, the chart reads the options of the arc '
                'elements.',
              ),
            ),
          ],
        ),
        DocSection(
          id: 'border-alignment',
          title: const Text('Border Alignment'),
          body: [
            const DocParagraph(
              DocText('`borderAlign` takes an `ArcBorderAlign`:'),
            ),
            const DocBullets([
              DocText(
                '`ArcBorderAlign.center` (the default): the borders of two '
                'arcs next to each other overlap.',
              ),
              DocText(
                '`ArcBorderAlign.inner`: no border overlaps another border.',
              ),
            ]),
            LiveExample(
              id: 'border-align',
              description: 'A polar area chart with wide borders',
              variants: [
                for (final align in ArcBorderAlign.values)
                  ExampleVariant(
                    name: align.name,
                    label: Text('.${align.name}'),
                    config: alignedPolar(align),
                    region: const CodeRegion(
                      '$polarExamples/border_align.dart',
                      'polar-border-align',
                    ),
                  ),
              ],
            ),
          ],
        ),
        const DocSection(
          id: 'interactions',
          title: Text('Interactions'),
          body: [
            DocParagraph(
              DocText(
                'These properties set the look of an arc under the pointer.',
              ),
            ),
            DocTable([
              (
                Text('hoverBackgroundColor'),
                DocText('The fill color of an arc under the pointer.'),
              ),
              (
                Text('hoverBorderColor'),
                DocText('The border color of an arc under the pointer.'),
              ),
              (
                Text('hoverBorderWidth'),
                DocText(
                  'The border width of an arc under the pointer, in pixels.',
                ),
              ),
            ]),
            LiveExample(
              id: 'interactions',
              description: 'A polar area chart with hover styles',
              hint: Text('Move the pointer over an arc, or tap an arc.'),
              variants: [
                ExampleVariant(
                  name: 'Hover',
                  label: Text('Hover'),
                  config: hoverPolar,
                  region: CodeRegion(
                    '$polarExamples/interactions.dart',
                    'polar-interactions',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    const DocSection(
      id: 'config-options',
      title: Text('Config Options'),
      body: [
        DocParagraph(
          DocText(
            'These options are special to the polar area chart. '
            '`ChartAnimation` takes the two animation options.',
          ),
        ),
        DocTable([
          (
            Text('animateRotate'),
            DocText(
              'If `true` (the default), the chart turns in at the start. Set '
              'it in `ChartAnimation(animateRotate: ...)`.',
            ),
          ),
          (
            Text('animateScale'),
            DocText(
              'If `true` (the default), the chart grows from the center at '
              'the start.',
            ),
          ),
        ]),
        DocParagraph(
          DocText(
            'The polar area chart uses the radial linear scale. A '
            '`RadialLinearAxis` in `ChartConfig.scales` configures it.',
          ),
        ),
        LiveExample(
          id: 'config',
          description: 'A polar area chart with animation and scale options',
          variants: [
            ExampleVariant(
              name: 'animateScale: false',
              label: Text('animateScale: false'),
              config: rotatedPolar,
              region: CodeRegion(
                '$polarExamples/animation.dart',
                'polar-animation',
              ),
            ),
            ExampleVariant(
              name: 'RadialLinearAxis',
              label: Text('RadialLinearAxis'),
              config: scaledPolar,
              region: CodeRegion('$polarExamples/scale.dart', 'polar-scale'),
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
            'To apply a setting to all polar area charts, change the global '
            'polar area chart settings. A change has an effect only on the '
            'charts that the app creates after the change.',
          ),
        ),
        DocParagraph(
          DocText(
            'For example, this call sets `animateScale` to `false` for all '
            'polar area charts:',
          ),
        ),
        DocCode(CodeRegion('$polarExamples/defaults.dart', 'polar-defaults')),
      ],
    ),
    const DocSection(
      id: 'data-structure',
      title: Text('Data Structure'),
      body: [
        DocParagraph(
          DocText(
            'A polar area dataset takes a list of numbers in `data`. Give the '
            'chart `labels` too: the legend and the tooltip show them.',
          ),
        ),
        LiveExample(
          id: 'data',
          description: 'A polar area chart of three values',
          variants: [
            ExampleVariant(
              name: 'Data',
              label: Text('Data'),
              config: dataPolar,
              region: CodeRegion('$polarExamples/data.dart', 'polar-data'),
            ),
          ],
        ),
      ],
    ),
  ],
);
