// Ported from Chart.js v4.6.1 docs/charts/area.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/area_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the table of the filler options.
const List<DocProperty> fillerProperties = [
  DocProperty(
    'drawTime',
    type: 'FillerDrawTime',
    fallback: 'FillerDrawTime.beforeDatasetDraw',
  ),
  DocProperty(
    'propagate',
    section: 'propagate',
    type: 'bool',
    fallback: 'true',
  ),
];

/// The content of the area chart page.
DocPageContent areaChartPage() => DocPageContent(
  tabTitle: 'Area Chart',
  title: const Text('Area Chart'),
  navLabel: const Text('Area chart'),
  icon: Icons.area_chart,
  intro: const [
    DocParagraph(
      DocText(
        'A line dataset and a radar dataset have the option `fill`. The fill '
        'colors the area between two datasets, or between a dataset and a '
        'boundary of the axis: the origin, the start or the end. See '
        '[Filling modes](#filling-modes).',
      ),
    ),
    DocTip(
      DocText(
        'The filler plugin draws the areas. `registerables` registers it.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A line chart with a fill to the origin',
      variants: [
        ExampleVariant(
          name: 'Basic',
          label: Text('Basic'),
          config: basicArea,
          region: CodeRegion('$areaExamples/basic.dart', 'area-basic'),
        ),
      ],
    ),
  ],
  sections: [
    DocSection(
      id: 'filling-modes',
      title: const Text('Filling modes'),
      body: [
        const DocParagraph(DocText('The option `fill` takes a `FillTarget`:')),
        const DocTable(nameWidth: 260, [
          (
            Text('.toDataset(1)'),
            DocText(
              'The absolute index of a dataset: the area goes to that '
              'dataset. Chart.js: `1`, `2`, `3`.',
            ),
          ),
          (
            Text('.toRelative(-1)'),
            DocText(
              'The index of a dataset relative to this dataset. '
              '`.toPrevious` is `.toRelative(-1)`, and `.toNext` is '
              "`.toRelative(1)`. Chart.js: `'-1'`, `'-2'`, `'+1'`.",
            ),
          ),
          (
            Text('.toOrigin, .toStart, .toEnd'),
            DocText(
              "A boundary of the value axis. Chart.js: `'origin'`, "
              "`'start'`, `'end'`. The Chart.js value `true` is "
              '`.toOrigin`.',
            ),
          ),
          (Text('.none'), DocText('No fill. Chart.js: `false`.')),
          (
            Text('.toStacked'),
            DocText(
              'The value of the dataset below in the stack. Chart.js: '
              "`'stack'`.",
            ),
          ),
          (
            Text('.toValue(25)'),
            DocText('A value of the value axis. Chart.js: `{value: 25}`.'),
          ),
          (
            Text('.shape'),
            DocText("The closed shape of the line. Chart.js: `'shape'`."),
          ),
        ]),
        LiveExample(
          id: 'boundary',
          description: 'A line chart with a fill to a boundary',
          variants: [
            for (final (label, fill) in const [
              ('.toOrigin', FillTarget.toOrigin),
              ('.toStart', FillTarget.toStart),
              ('.toEnd', FillTarget.toEnd),
              ('.toValue(25)', FillTarget.toValue(25)),
              ('.none', FillTarget.none),
            ])
              ExampleVariant(
                name: label,
                label: Text(label),
                config: boundaryFill(fill),
                region: const CodeRegion(
                  '$areaExamples/boundary.dart',
                  'area-boundary',
                ),
              ),
          ],
        ),
        const DocParagraph(
          DocText(
            'With `.toStacked`, each dataset fills to the dataset below it in '
            'the stack. Set `stacked` on the value axis. With `.shape`, a '
            'radar dataset fills the inside of its line.',
          ),
        ),
        const LiveExample(
          id: 'stack-shape',
          description: 'A stacked area chart and a radar shape',
          variants: [
            ExampleVariant(
              name: '.toStacked',
              label: Text('.toStacked'),
              config: stackedArea,
              region: CodeRegion('$areaExamples/stacked.dart', 'area-stacked'),
            ),
            ExampleVariant(
              name: '.shape',
              label: Text('.shape'),
              config: shapeArea,
              region: CodeRegion('$areaExamples/shape.dart', 'area-shape'),
            ),
          ],
        ),
      ],
      subsections: [
        const DocSection(
          id: 'example',
          title: Text('Example'),
          body: [
            DocParagraph(
              DocText(
                'This chart has six datasets. Each dataset uses a different '
                'fill mode.',
              ),
            ),
            LiveExample(
              id: 'modes',
              description: 'A line chart with six fill modes',
              variants: [
                ExampleVariant(
                  name: 'Modes',
                  label: Text('Modes'),
                  config: fillModes,
                  region: CodeRegion('$areaExamples/modes.dart', 'area-modes'),
                ),
              ],
            ),
            DocParagraph(
              DocText(
                'To fill with one color above the target and another color '
                'below it, call `split` on the target:',
              ),
            ),
            DocTable([
              (
                Text('target'),
                DocText(
                  'The `FillTarget` on which the chart calls `split`. It '
                  'takes each filling mode.',
                ),
              ),
              (
                Text('above'),
                DocText(
                  'The `ChartPaint` of the area above the target. If you do '
                  'not set it, the area has the `backgroundColor` of the '
                  'dataset.',
                ),
              ),
              (Text('below'), DocText('The same, for the area below.')),
            ]),
          ],
        ),
        DocSection(
          id: 'example-with-multiple-colors',
          title: const Text('Example with multiple colors'),
          body: [
            LiveExample(
              id: 'split',
              description: 'A line chart with two fill colors',
              variants: [
                ExampleVariant(
                  name: 'Split',
                  label: const Text('Split'),
                  config: splitArea,
                  region: const CodeRegion(
                    '$areaExamples/split.dart',
                    'area-split',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    DocSection(
      id: 'configuration',
      title: const Text('Configuration'),
      body: [
        const DocParagraph(
          DocText(
            'The filler options are one `FillerOptions` in '
            '`ChartConfig.pluginOptions`. Chart.js: '
            '`options.plugins.filler`.',
          ),
        ),
        const DocPropertyTable(fillerProperties),
        const DocTable([
          (
            Text('drawTime'),
            DocText(
              'When the plugin fills the areas. '
              '`FillerDrawTime.beforeDraw` fills before the chart draws the '
              'axes. `FillerDrawTime.beforeDatasetsDraw` fills after the '
              'axes, before the first dataset. '
              '`FillerDrawTime.beforeDatasetDraw` fills the area of each '
              'dataset before that dataset.',
            ),
          ),
          (
            Text('propagate'),
            DocText(
              'What the chart does when the target dataset is hidden. See '
              '[propagate](#propagate).',
            ),
          ),
        ]),
        LiveExample(
          id: 'draw-time',
          description: 'A line chart with a fill draw time',
          variants: [
            for (final value in FillerDrawTime.values)
              ExampleVariant(
                name: value.name,
                label: Text(value.name),
                config: drawTimeArea(value),
                region: const CodeRegion(
                  '$areaExamples/draw_time.dart',
                  'area-draw-time',
                ),
              ),
          ],
        ),
      ],
      subsections: [
        DocSection(
          id: 'propagate',
          title: const Text('propagate'),
          body: [
            const DocParagraph(
              DocText('`propagate` takes a `bool`. The default is `true`.'),
            ),
            const DocParagraph(
              DocText(
                'If `true` and the target dataset is hidden, the area goes '
                'to the target of that dataset. The chart applies this rule '
                'again until it finds a visible target.',
              ),
            ),
            const DocBullets([
              DocText(
                '`propagate: true`: if dataset 2 is hidden, dataset 4 fills '
                'to dataset 1. If datasets 2 and 1 are hidden, dataset 4 '
                'fills to the origin.',
              ),
              DocText(
                '`propagate: false`: if dataset 2 or 4 is hidden, dataset 4 '
                'has no fill.',
              ),
            ]),
            LiveExample(
              id: 'propagate',
              description: 'A line chart with a hidden fill target',
              hint: const Text(
                'Dataset D2 is hidden. Tap a legend item to hide or show a '
                'dataset.',
              ),
              variants: [
                for (final propagate in const [true, false])
                  ExampleVariant(
                    name: 'propagate: $propagate',
                    label: Text('propagate: $propagate'),
                    config: propagateArea(propagate: propagate),
                    region: const CodeRegion(
                      '$areaExamples/propagate.dart',
                      'area-propagate',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
