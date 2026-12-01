// Original code, not ported from d3-selection: runnable package example.

import 'package:flutter_d3_selection_port/d3_selection.dart';

void main() {
  final svg = D3Node.svg();
  final letters = <String>['A', 'B', 'C', 'D'];

  // Keyed General Update Pattern on a pure-Dart D3Node scene tree.
  final joined = select(svg)
      .selectAll('rect')
      .data<String>(letters, key: (d, _) => d)
      .join(
        enter: (enter) => enter
            .append('rect')
            .classed('enter', true)
            .attr('width', '28')
            .attr('height', '64')
            .attr('fill', '#2e7d32')
            .attrBy('x', (_, _, i, _) => '${i * 36}')
            .attrBy('data-letter', (_, d, _, _) => d),
        update: (update) => update
            .classed('enter', false)
            .classed('update', true)
            .attr('fill', '#1565c0'),
      );

  // Scoped D3Local<int> state.
  final depth = local<int>()..set(svg, 0);
  joined.each((node, _, i, _) => depth.set(node, i + 1));
}
