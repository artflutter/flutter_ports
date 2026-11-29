// Ported from Chart.js v4.6.1 docs/charts/radar.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/radar_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the table of dataset properties.
const List<DocProperty> radarProperties = [
  DocProperty(
    'backgroundColor',
    section: 'line-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'borderCapStyle',
    section: 'line-styling',
    type: 'StrokeCap',
    fallback: 'StrokeCap.butt',
  ),
  DocProperty(
    'borderColor',
    section: 'line-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'borderDash',
    section: 'line-styling',
    type: 'List<double>',
    fallback: '[]',
  ),
  DocProperty(
    'borderDashOffset',
    section: 'line-styling',
    type: 'double',
    fallback: '0',
  ),
  DocProperty(
    'borderJoinStyle',
    section: 'line-styling',
    type: 'StrokeJoin',
    fallback: 'StrokeJoin.miter',
  ),
  DocProperty(
    'borderWidth',
    section: 'line-styling',
    type: 'double',
    fallback: '3',
  ),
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
    'fill',
    section: 'line-styling',
    type: 'FillTarget',
    fallback: 'FillTarget.toStart',
  ),
  DocProperty(
    'hoverBackgroundColor',
    section: 'line-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderCapStyle',
    section: 'line-styling',
    type: 'StrokeCap',
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderColor',
    section: 'line-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderDash',
    section: 'line-styling',
    type: 'List<double>',
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderDashOffset',
    section: 'line-styling',
    type: 'double',
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderJoinStyle',
    section: 'line-styling',
    type: 'StrokeJoin',
    fallback: 'undefined',
  ),
  DocProperty(
    'hoverBorderWidth',
    section: 'line-styling',
    type: 'double',
    fallback: 'undefined',
  ),
  DocProperty('label', section: 'general', type: 'String', fallback: "''"),
  DocProperty('order', section: 'general', type: 'int', fallback: '0'),
  DocProperty(
    'pointBackgroundColor',
    section: 'point-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'pointBorderColor',
    section: 'point-styling',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'rgba(0, 0, 0, 0.1)',
  ),
  DocProperty(
    'pointBorderWidth',
    section: 'point-styling',
    type: 'double',
    fallback: '1',
  ),
  DocProperty(
    'pointHitRadius',
    section: 'point-styling',
    type: 'ChartValue<double>',
    scriptable: true,
    indexable: true,
    fallback: '1',
  ),
  DocProperty(
    'pointHoverBackgroundColor',
    section: 'interactions',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'pointHoverBorderColor',
    section: 'interactions',
    type: 'ChartValue<ChartPaint>',
    scriptable: true,
    indexable: true,
    fallback: 'undefined',
  ),
  DocProperty(
    'pointHoverBorderWidth',
    section: 'interactions',
    type: 'ChartValue<double>',
    scriptable: true,
    indexable: true,
    fallback: '1',
  ),
  DocProperty(
    'pointHoverRadius',
    section: 'interactions',
    type: 'ChartValue<double>',
    scriptable: true,
    indexable: true,
    fallback: '4',
  ),
  DocProperty(
    'pointRadius',
    section: 'point-styling',
    type: 'ChartValue<double>',
    scriptable: true,
    indexable: true,
    fallback: '3',
  ),
  DocProperty(
    'pointRotation',
    section: 'point-styling',
    type: 'ChartValue<double>',
    scriptable: true,
    indexable: true,
    fallback: '0',
  ),
  DocProperty(
    'pointStyle',
    section: 'point-styling',
    type: 'ChartValue<PointStyle>',
    scriptable: true,
    indexable: true,
    fallback: 'CirclePointStyle()',
  ),
  DocProperty(
    'spanGaps',
    section: 'line-styling',
    type: 'bool',
    fallback: 'undefined',
  ),
  DocProperty(
    'tension',
    section: 'line-styling',
    type: 'double',
    fallback: '0',
  ),
];

/// The content of the radar chart page.
DocPageContent radarChartPage() => const DocPageContent(
  tabTitle: 'Radar Chart',
  title: Text('Radar Chart'),
  navLabel: Text('Radar chart'),
  icon: Icons.radar,
  intro: [
    DocParagraph(
      DocText(
        'A radar chart shows several data points and the variation between '
        'them. It is often useful to compare the points of two or more '
        'datasets. In the port, a `RadarDataset` gives the type.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A radar chart of two datasets',
      variants: [
        ExampleVariant(
          name: 'Radar',
          label: Text('Radar'),
          config: basicRadar,
          region: CodeRegion('$radarExamples/basic.dart', 'radar-basic'),
        ),
      ],
    ),
  ],
  sections: [
    DocSection(
      id: 'dataset-properties',
      title: Text('Dataset Properties'),
      body: [
        DocParagraph(DocText('The chart reads an option from these scopes:')),
        DocTable([
          (
            Text('RadarDataset(...)'),
            DocText('The options of this dataset only.'),
          ),
          (
            Text('datasetDefaults: [RadarDataset(...)]'),
            DocText(
              'The options of all radar datasets, in '
              '`ChartConfig.datasetDefaults`.',
            ),
          ),
          (
            Text('ChartElements(line: ...)'),
            DocText('The options of all line elements.'),
          ),
          (
            Text('ChartElements(point: ...)'),
            DocText('The options of all point elements.'),
          ),
          (
            Text('ChartConfig(...)'),
            DocText('The options of the whole chart.'),
          ),
        ]),
        LiveExample(
          id: 'scopes',
          description: 'A radar chart with options in four scopes',
          variants: [
            ExampleVariant(
              name: 'Scopes',
              label: Text('Scopes'),
              config: scopedRadar,
              region: CodeRegion('$radarExamples/scopes.dart', 'radar-scopes'),
            ),
          ],
        ),
        DocParagraph(
          DocText(
            'Each dataset has properties. These properties set the look of '
            'that dataset. For example, a dataset usually sets the color of '
            'its line. Each option is a named parameter of `RadarDataset`, '
            'with the name of Chart.js.',
          ),
        ),
        DocPropertyTable(radarProperties),
        DocParagraph(
          DocText(
            'If a dataset does not set a value, the chart reads the next '
            'scope. A `null` parameter writes no key.',
          ),
        ),
      ],
      subsections: [
        DocSection(
          id: 'general',
          title: Text('General'),
          body: [
            DocTable([
              (
                Text('clip'),
                DocText(
                  'How the chart clips the dataset at the chart area. '
                  '`ChartClip.none` draws with no clip.',
                ),
              ),
              (
                Text('label'),
                DocText('The label of the dataset in the legend and tooltips.'),
              ),
              (
                Text('order'),
                DocText(
                  'The drawing order of the dataset. It also sets the order in '
                  'the tooltip and the legend.',
                ),
              ),
            ]),
          ],
        ),
        DocSection(
          id: 'point-styling',
          title: Text('Point Styling'),
          body: [
            DocParagraph(
              DocText('These properties set the style of each point.'),
            ),
            DocTable([
              (
                Text('pointBackgroundColor'),
                DocText('The fill color of the points.'),
              ),
              (
                Text('pointBorderColor'),
                DocText('The border color of the points.'),
              ),
              (
                Text('pointBorderWidth'),
                DocText('The width of the point border in pixels.'),
              ),
              (
                Text('pointHitRadius'),
                DocText(
                  'The size in pixels of the hidden point that reacts to the '
                  'pointer.',
                ),
              ),
              (
                Text('pointRadius'),
                DocText('The radius of the point. With 0, no point draws.'),
              ),
              (
                Text('pointRotation'),
                DocText('The rotation of the point in degrees.'),
              ),
              (
                Text('pointStyle'),
                DocText('The shape of the point: a `PointStyle`.'),
              ),
            ]),
            LiveExample(
              id: 'points',
              description: 'A radar chart with diamond points',
              variants: [
                ExampleVariant(
                  name: 'Points',
                  label: Text('Points'),
                  config: pointRadar,
                  region: CodeRegion(
                    '$radarExamples/points.dart',
                    'radar-points',
                  ),
                ),
              ],
            ),
            DocParagraph(
              DocText(
                'If a value is not set, the chart reads the dataset options '
                'and then the options of the point elements.',
              ),
            ),
          ],
        ),
        DocSection(
          id: 'line-styling',
          title: Text('Line Styling'),
          body: [
            DocParagraph(
              DocText('These properties set the style of the line.'),
            ),
            DocTable([
              (Text('backgroundColor'), DocText('The fill color of the line.')),
              (
                Text('borderCapStyle'),
                DocText('The cap of the line: a `StrokeCap`.'),
              ),
              (Text('borderColor'), DocText('The color of the line.')),
              (
                Text('borderDash'),
                DocText('The lengths of the dashes and the gaps.'),
              ),
              (Text('borderDashOffset'), DocText('The offset of the dashes.')),
              (
                Text('borderJoinStyle'),
                DocText('The join of the line: a `StrokeJoin`.'),
              ),
              (
                Text('borderWidth'),
                DocText('The width of the line in pixels.'),
              ),
              (
                Text('fill'),
                DocText(
                  'How to fill the area of the line: a `FillTarget`. See the '
                  'area chart page.',
                ),
              ),
              (
                Text('tension'),
                DocText(
                  'The Bezier curve tension. With 0, the lines are straight.',
                ),
              ),
              (
                Text('spanGaps'),
                DocText(
                  'If `true`, the line goes over points with no data. If '
                  '`false`, a `null` value breaks the line.',
                ),
              ),
            ]),
            LiveExample(
              id: 'lines',
              description: 'A radar chart with a dashed curve',
              variants: [
                ExampleVariant(
                  name: 'Line',
                  label: Text('Line'),
                  config: lineRadar,
                  region: CodeRegion(
                    '$radarExamples/lines.dart',
                    'radar-lines',
                  ),
                ),
              ],
            ),
            DocParagraph(
              DocText(
                'If a value is not set, the chart reads the options of the '
                'line elements.',
              ),
            ),
          ],
        ),
        DocSection(
          id: 'interactions',
          title: Text('Interactions'),
          body: [
            DocParagraph(
              DocText(
                'These properties set the look of a point under the pointer.',
              ),
            ),
            DocTable([
              (
                Text('pointHoverBackgroundColor'),
                DocText('The fill color of a point under the pointer.'),
              ),
              (
                Text('pointHoverBorderColor'),
                DocText('The border color of a point under the pointer.'),
              ),
              (
                Text('pointHoverBorderWidth'),
                DocText('The border width of a point under the pointer.'),
              ),
              (
                Text('pointHoverRadius'),
                DocText('The radius of a point under the pointer.'),
              ),
            ]),
            LiveExample(
              id: 'interactions',
              description: 'A radar chart with hover styles',
              hint: Text('Move the pointer over a point, or tap a point.'),
              variants: [
                ExampleVariant(
                  name: 'Hover',
                  label: Text('Hover'),
                  config: hoverRadar,
                  region: CodeRegion(
                    '$radarExamples/interactions.dart',
                    'radar-interactions',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    DocSection(
      id: 'scale-options',
      title: Text('Scale Options'),
      body: [
        DocParagraph(
          DocText(
            'A radar chart has one scale, the radial linear scale. A '
            '`RadialLinearAxis` in `ChartConfig.scales` gives its options: '
            'they go to `scales.r`.',
          ),
        ),
        LiveExample(
          id: 'scale',
          description: 'A radar chart with no angle lines',
          variants: [
            ExampleVariant(
              name: 'Scale',
              label: Text('Scale'),
              config: scaledRadar,
              region: CodeRegion('$radarExamples/scale.dart', 'radar-scale'),
            ),
          ],
        ),
      ],
    ),
    DocSection(
      id: 'default-options',
      title: Text('Default Options'),
      body: [
        DocParagraph(
          DocText(
            'To apply a setting to all radar charts, change the global radar '
            "chart settings with `defaults.override('radar', {...})`. A "
            'change has an effect only on the charts that the app creates '
            'after the change.',
          ),
        ),
      ],
    ),
    DocSection(
      id: 'data-structure',
      title: Text('Data Structure'),
      body: [
        DocParagraph(
          DocText(
            'A radar dataset takes a list of numbers in `data`. Each point '
            'goes with the label at the same index. The labels show around '
            'the chart and tell what each point means.',
          ),
        ),
        LiveExample(
          id: 'data',
          description: 'A radar chart of four values',
          variants: [
            ExampleVariant(
              name: 'Data',
              label: Text('Data'),
              config: dataRadar,
              region: CodeRegion('$radarExamples/data.dart', 'radar-data'),
            ),
          ],
        ),
      ],
    ),
    DocSection(
      id: 'internal-data-format',
      title: Text('Internal data format'),
      body: [
        DocParagraph(
          DocText(
            'The chart parses each value into a point with an `x` and a `y`.',
          ),
        ),
      ],
    ),
  ],
);
