// Ported from Chart.js v4.6.1 docs/charts/doughnut.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/doughnut_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the table of dataset properties.
const List<DocProperty> doughnutProperties = [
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
    section: 'border-radius',
    type: 'double',
    fallback: '0',
  ),
  DocProperty('borderWidth', section: 'styling', type: 'double', fallback: '2'),
  DocProperty(
    'circumference',
    section: 'general',
    type: 'double',
    fallback: '360',
  ),
  DocProperty(
    'clip',
    section: 'general',
    type: 'ChartClip',
    fallback: 'undefined',
  ),
  DocProperty(
    'cutout',
    section: 'config-options',
    type: 'RadiusLength',
    fallback: 'PercentRadius(50.0)',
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
  DocProperty(
    'radius',
    section: 'config-options',
    type: 'RadiusLength',
    fallback: 'PercentRadius(100.0)',
  ),
  DocProperty('rotation', section: 'general', type: 'double', fallback: '0'),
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
    fallback: 'ArcSpacingMode.angular',
  ),
  DocProperty('weight', section: 'styling', type: 'double', fallback: '1'),
];

/// The content of the doughnut and pie chart page.
DocPageContent doughnutChartPage() => DocPageContent(
  tabTitle: 'Doughnut and Pie Charts',
  title: const Text('Doughnut and Pie Charts'),
  navLabel: const Text('Doughnut and pie chart'),
  icon: Icons.donut_large,
  intro: const [
    DocParagraph(
      DocText(
        'A pie chart and a doughnut chart divide a circle into segments. The '
        'arc of each segment shows the share of one value in the total. These '
        'charts compare the proportions of the data.',
      ),
    ),
    DocParagraph(
      DocText(
        'In Chart.js, the two charts are one class with one different '
        'default: the `cutout`, the part of the radius that the hole in the '
        'middle takes. It is 0 for a pie chart and 50 % for a doughnut '
        'chart. In the port, `DoughnutDataset` and `PieDataset` give the two '
        'types.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A doughnut chart and a pie chart of three values',
      variants: [
        ExampleVariant(
          name: 'Doughnut',
          label: Text('Doughnut'),
          config: basicDoughnut,
          region: CodeRegion('$doughnutExamples/basic.dart', 'doughnut-basic'),
        ),
        ExampleVariant(
          name: 'Pie',
          label: Text('Pie'),
          config: basicPie,
          region: CodeRegion('$doughnutExamples/pie.dart', 'doughnut-pie'),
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
            Text('DoughnutDataset(...)'),
            DocText('The options of this dataset only.'),
          ),
          (
            Text('datasetDefaults: [DoughnutDataset(...)]'),
            DocText(
              'The options of all doughnut datasets, in '
              '`ChartConfig.datasetDefaults`. `PieDataset(...)` there gives '
              'the options of all pie datasets.',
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
          description: 'A doughnut chart with options in three scopes',
          variants: [
            ExampleVariant(
              name: 'Scopes',
              label: Text('Scopes'),
              config: scopedDoughnut,
              region: CodeRegion(
                '$doughnutExamples/scopes.dart',
                'doughnut-scopes',
              ),
            ),
          ],
        ),
        const DocParagraph(
          DocText(
            'Each dataset has properties. These properties set the look of '
            'that dataset. For example, a dataset usually sets the colors of '
            'its arcs. Each option is a named parameter of `DoughnutDataset` '
            'and of `PieDataset`, with the name of Chart.js.',
          ),
        ),
        const DocPropertyTable(doughnutProperties),
        const DocTip(
          DocText(
            'Chart.js also has `borderDash` and `borderDashOffset` on the '
            'dataset. Set them for all arcs in '
            '`ChartElements(arc: ArcElementStyle(borderDash: ...))`. The '
            'object form of `borderRadius`, with a radius for each corner, '
            'and the hover forms of the dash and the join have no typed '
            'parameter.',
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
                Text('circumference'),
                DocText(
                  'The sweep that the arcs of this dataset cover, in degrees.',
                ),
              ),
              (
                Text('clip'),
                DocText(
                  'How the chart clips the dataset at the chart area. '
                  '`ChartClip.none` draws with no clip.',
                ),
              ),
              (
                Text('rotation'),
                DocText(
                  'The start angle of the arcs of this dataset, in degrees.',
                ),
              ),
            ]),
            LiveExample(
              id: 'half',
              description: 'A half doughnut chart',
              variants: [
                ExampleVariant(
                  name: 'Half',
                  label: Text('Half'),
                  config: halfDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/half.dart',
                    'doughnut-half',
                  ),
                ),
              ],
            ),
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
                Text('offset'),
                DocText('The distance of the arc from the center, in pixels.'),
              ),
              (
                Text('spacing'),
                DocText(
                  'A fixed gap between the arcs, in pixels. It is like '
                  '`offset`, but it applies to all arcs.',
                ),
              ),
              (
                Text('weight'),
                DocText(
                  'The relative thickness of the dataset. Each ring of the '
                  'chart gets a part of the radius in proportion to its '
                  'weight.',
                ),
              ),
            ]),
            LiveExample(
              id: 'styling',
              description: 'A doughnut chart with an arc style',
              variants: [
                ExampleVariant(
                  name: 'Border and offset',
                  label: Text('Border and offset'),
                  config: styledDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/styling.dart',
                    'doughnut-styling',
                  ),
                ),
                ExampleVariant(
                  name: 'spacing',
                  label: Text('spacing'),
                  config: spacedDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/spacing.dart',
                    'doughnut-spacing',
                  ),
                ),
                ExampleVariant(
                  name: 'weight',
                  label: Text('weight'),
                  config: weightedDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/weight.dart',
                    'doughnut-weight',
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
              description: 'A doughnut chart with wide borders',
              variants: [
                for (final align in ArcBorderAlign.values)
                  ExampleVariant(
                    name: align.name,
                    label: Text('.${align.name}'),
                    config: alignedDoughnut(align),
                    region: const CodeRegion(
                      '$doughnutExamples/border_align.dart',
                      'doughnut-border-align',
                    ),
                  ),
              ],
            ),
          ],
        ),
        const DocSection(
          id: 'border-radius',
          title: Text('Border Radius'),
          body: [
            DocParagraph(
              DocText(
                'A number applies to the four corners of each arc: the outer '
                'start, the outer end, the inner start and the inner end.',
              ),
            ),
            LiveExample(
              id: 'border-radius',
              description: 'A doughnut chart with round corners',
              variants: [
                ExampleVariant(
                  name: 'borderRadius',
                  label: Text('borderRadius'),
                  config: roundedDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/border_radius.dart',
                    'doughnut-border-radius',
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
              (
                Text('hoverOffset'),
                DocText('The offset of an arc under the pointer, in pixels.'),
              ),
            ]),
            LiveExample(
              id: 'interactions',
              description: 'A doughnut chart with hover styles',
              hint: Text('Move the pointer over an arc, or tap an arc.'),
              variants: [
                ExampleVariant(
                  name: 'Hover',
                  label: Text('Hover'),
                  config: hoverDoughnut,
                  region: CodeRegion(
                    '$doughnutExamples/interactions.dart',
                    'doughnut-interactions',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    DocSection(
      id: 'config-options',
      title: const Text('Config Options'),
      body: [
        const DocParagraph(
          DocText(
            'These options are special to the doughnut and pie charts. A '
            'dataset takes `cutout`, `radius`, `rotation` and '
            '`circumference`, and `ChartAnimation` takes the two animation '
            'options.',
          ),
        ),
        const DocTable([
          (
            Text('cutout'),
            DocText(
              'The part of the chart that the hole in the middle takes: a '
              '`RadiusLength`. `PercentRadius(50)` is a percentage of the '
              'radius of the chart, and `PixelRadius(40)` is a number of '
              'pixels. The default is 50 % for a doughnut and 0 for a pie.',
            ),
          ),
          (
            Text('radius'),
            DocText(
              'The outer radius of the chart: a `RadiusLength`. The default '
              'is `PercentRadius(100)`.',
            ),
          ),
          (Text('rotation'), DocText('The start angle of the arcs.')),
          (
            Text('circumference'),
            DocText('The sweep that the arcs cover. The default is 360.'),
          ),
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
              'If `true`, the chart grows from the center at the start. The '
              'default is `false`.',
            ),
          ),
        ]),
        LiveExample(
          id: 'cutout',
          description: 'A doughnut chart with a cutout and a radius',
          variants: [
            for (final (label, cutout, radius) in const [
              ('cutout 25%', PercentRadius(25), PercentRadius(100)),
              ('cutout 80 px', PixelRadius(80), PercentRadius(100)),
              ('radius 70%', PercentRadius(50), PercentRadius(70)),
            ])
              ExampleVariant(
                name: label,
                label: Text(label),
                config: cutDoughnut(cutout, radius),
                region: const CodeRegion(
                  '$doughnutExamples/cutout.dart',
                  'doughnut-cutout',
                ),
              ),
            const ExampleVariant(
              name: 'animateScale',
              label: Text('animateScale'),
              config: scaledDoughnut,
              region: CodeRegion(
                '$doughnutExamples/animation.dart',
                'doughnut-animation',
              ),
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
            'To apply a setting to all doughnut charts, change the global '
            'doughnut chart settings. The pie charts have their own copy of '
            'these settings, with `cutout` 0. A change has an effect only on '
            'the charts that the app creates after the change.',
          ),
        ),
        DocParagraph(
          DocText(
            'For example, this call sets `cutout` to 70 % for all doughnut '
            'charts:',
          ),
        ),
        DocCode(
          CodeRegion('$doughnutExamples/defaults.dart', 'doughnut-defaults'),
        ),
      ],
    ),
    const DocSection(
      id: 'data-structure',
      title: Text('Data Structure'),
      body: [
        DocParagraph(
          DocText(
            'A pie or doughnut dataset takes a list of numbers in `data`. The '
            'chart adds the numbers and draws the share of each one. Give '
            'the chart `labels` too: the legend and the tooltip show them.',
          ),
        ),
        LiveExample(
          id: 'data',
          description: 'A pie chart of three values',
          variants: [
            ExampleVariant(
              name: 'Data',
              label: Text('Data'),
              config: dataPie,
              region: CodeRegion(
                '$doughnutExamples/data.dart',
                'doughnut-data',
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
