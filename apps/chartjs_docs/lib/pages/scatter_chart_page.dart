// Ported from Chart.js v4.6.1 docs/charts/scatter.md (MIT, Chart.js Contributors).
// The adjacent strings keep the lines of the prose short.

import 'package:chartjs_docs/examples/scatter_examples.dart';
import 'package:chartjs_docs/ui/doc_blocks.dart';
import 'package:chartjs_docs/ui/doc_page.dart';
import 'package:chartjs_docs/ui/snippets.dart';
import 'package:material_ui/material_ui.dart';

/// The content of the scatter chart page.
DocPageContent scatterChartPage() => DocPageContent(
  tabTitle: 'Scatter Chart',
  title: const Text('Scatter Chart'),
  navLabel: const Text('Scatter chart'),
  icon: Icons.scatter_plot,
  intro: [
    const DocParagraph(
      DocText(
        'A scatter chart is a line chart with a linear x axis. Its data are '
        'points with an x and a y. In the port, a `ScatterDataset` gives the '
        'type, and each data item is a `DataPoint(x, y)`. This chart has 4 '
        'points.',
      ),
    ),
    LiveExample(
      id: 'basic',
      description: 'A scatter chart of four points',
      variants: [
        ExampleVariant(
          name: 'Scatter',
          label: const Text('Scatter'),
          config: basicScatter,
          region: const CodeRegion(
            '$scatterExamples/basic.dart',
            'scatter-basic',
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
            Text('ScatterDataset(...)'),
            DocText('The options of this dataset only.'),
          ),
          (
            Text('datasetDefaults: [ScatterDataset(...)]'),
            DocText(
              'The options of all scatter datasets, in '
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
          description: 'A scatter chart with options in three scopes',
          variants: [
            ExampleVariant(
              name: 'Scopes',
              label: const Text('Scopes'),
              config: scopedScatter,
              region: const CodeRegion(
                '$scatterExamples/scopes.dart',
                'scatter-scopes',
              ),
            ),
          ],
        ),
        const DocParagraph(
          DocText(
            'A scatter dataset has all the properties of a line dataset: see '
            'the line chart page. By default, a scatter '
            'chart sets `showLine` to `false`: it draws no line.',
          ),
        ),
        LiveExample(
          id: 'show-line',
          description: 'A scatter chart with a line through its points',
          variants: [
            ExampleVariant(
              name: 'showLine',
              label: const Text('showLine: true'),
              config: lineScatter,
              region: const CodeRegion(
                '$scatterExamples/show_line.dart',
                'scatter-show-line',
              ),
            ),
          ],
        ),
        const DocParagraph(
          DocText(
            'The index scale is a linear scale. If the chart has `labels`, '
            'they must be numbers or text that parses to numbers. The same '
            'rule applies to the x of each point.',
          ),
        ),
      ],
    ),
    DocSection(
      id: 'data-structure',
      title: const Text('Data Structure'),
      body: [
        const DocParagraph(
          DocText(
            'A line chart takes data in two forms. A scatter chart takes only '
            'points: `.points([DataPoint(x, y), ...])`.',
          ),
        ),
        LiveExample(
          id: 'data',
          description: 'A scatter chart of two points',
          variants: [
            ExampleVariant(
              name: 'Data',
              label: const Text('Data'),
              config: dataScatter,
              region: const CodeRegion(
                '$scatterExamples/data.dart',
                'scatter-data',
              ),
            ),
          ],
        ),
      ],
    ),
    const DocSection(
      id: 'internal-data-format',
      title: Text('Internal data format'),
      body: [
        DocParagraph(
          DocText(
            'The chart keeps each point as a `DataPoint` with `x` and `y`.',
          ),
        ),
      ],
    ),
  ],
);
