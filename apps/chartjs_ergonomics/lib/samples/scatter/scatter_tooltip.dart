// Original code, not ported from Chart.js: an API ergonomics sample.
// The doc comments would show in the code panels.
// ignore_for_file: public_member_api_docs

import 'package:chartjs_ergonomics/samples/scatter/data.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';

// #docregion sample
final scatterTooltip = ChartConfig(
  datasets: [ScatterDataset(label: 'Group A', data: .points(heights))],
  pluginOptions: [
    TooltipOptions(
      callbacks: TooltipCallbacks(
        // The label of a scatter item is its x, and the value its y.
        label: (tooltip, item) => [
          '${item.label.join()} cm, ${item.formattedValue} kg',
        ],
      ),
    ),
  ],
);
// #enddocregion sample
