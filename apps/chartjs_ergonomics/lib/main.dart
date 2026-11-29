// Original code, not ported from Chart.js: the entry of the ergonomics app.

import 'package:chartjs_ergonomics/sample.dart';
import 'package:chartjs_ergonomics/samples/area/index.dart';
import 'package:chartjs_ergonomics/samples/bubble/index.dart';
import 'package:chartjs_ergonomics/samples/doughnut/index.dart';
import 'package:chartjs_ergonomics/samples/line/index.dart';
import 'package:chartjs_ergonomics/samples/mixed/index.dart';
import 'package:chartjs_ergonomics/samples/polar/index.dart';
import 'package:chartjs_ergonomics/samples/radar/index.dart';
import 'package:chartjs_ergonomics/samples/scatter/index.dart';
import 'package:chartjs_ergonomics/ui/code_panel.dart';
import 'package:chartjs_ergonomics/ui/sample_card.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Chart.register(registerables);
  runApp(const ErgonomicsApp());
}

/// The app: one tab of samples for each chart type, each sample a chart
/// with its code.
class const ErgonomicsApp({super.key}) extends StatelessWidget {
  /// Creates the app.
  this;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chart.js API ergonomics',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff4f46e5),
      scaffoldBackgroundColor: Colors.white,
    ),
    home: const SamplesPage(),
  );
}

/// The chart types of the page, one tab for each.
final List<SampleSection> sampleSections = [
  SampleSection(title: 'Line', folder: lineFolder, samples: lineSamples),
  SampleSection(title: 'Area', folder: areaFolder, samples: areaSamples),
  SampleSection(title: 'Bubble', folder: bubbleFolder, samples: bubbleSamples),
  SampleSection(
    title: 'Doughnut',
    folder: doughnutFolder,
    samples: doughnutSamples,
  ),
  SampleSection(title: 'Mixed', folder: mixedFolder, samples: mixedSamples),
  SampleSection(title: 'Polar', folder: polarFolder, samples: polarSamples),
  SampleSection(title: 'Radar', folder: radarFolder, samples: radarSamples),
  SampleSection(
    title: 'Scatter',
    folder: scatterFolder,
    samples: scatterSamples,
  ),
];

/// The samples of each chart type in a tab, the shared data first.
class const SamplesPage({super.key}) extends StatelessWidget {
  /// Creates the page.
  this;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: sampleSections.length,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Chart.js: typed API samples'),
        bottom: TabBar(
          tabs: [
            for (final section in sampleSections)
              Tab(key: ValueKey('tab.${section.title}'), text: section.title),
          ],
        ),
      ),
      body: TabBarView(
        children: [for (final section in sampleSections) _SectionList(section)],
      ),
    ),
  );
}

/// The shared data and the samples of [section] in one scroll.
class const _SectionList(final SampleSection section) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.builder(
    key: ValueKey('samples.${section.title}'),
    padding: const EdgeInsets.symmetric(vertical: 24),
    itemCount: section.samples.length + 1,
    itemBuilder: (context, index) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: index == 0
              ? _SharedData(section.folder)
              : SampleCard(
                  key: ValueKey('sample.${section.samples[index - 1].file}'),
                  number: index,
                  sample: section.samples[index - 1],
                  folder: section.folder,
                ),
        ),
      ),
    ),
  );
}

class const _SharedData(final String folder) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 40),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Shared data', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        const Text(
          'The samples below use these names. Each sample shows one feature.',
          style: TextStyle(color: Color(0xff64748b)),
        ),
        const SizedBox(height: 12),
        CodePanel(path: '$folder/data.dart'),
      ],
    ),
  );
}
