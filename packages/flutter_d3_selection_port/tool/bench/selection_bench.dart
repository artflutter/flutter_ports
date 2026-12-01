// Original code, not ported from d3-selection: optimized library benchmarks.
// Prints JSONL benchmark lines to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_selection_port/d3_selection.dart';

import 'bench_runner.dart';

/// Runs all 11 optimized workloads and returns JSONL lines.
List<String> runBenchmarks() {
  final tree = buildBenchSceneTree();

  final joinRoot = D3Node.svg('g');
  for (final k in benchKeysA) {
    joinRoot.appendChild(D3Node.svg('rect')..setDatum<String>(k));
  }
  final joinSel = select(joinRoot).selectAllAs<String>('rect');
  var toggleKey = false;

  final sortedRoot = D3Node.svg('g');
  final sortedNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      sortedRoot.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
  ];
  final sortedSel = selectAllTyped<int>(sortedNodes);

  final revRoot = D3Node.svg('g');
  final revNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      revRoot.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
  ];
  final revSelFwd = selectAllTyped<int>(revNodes);
  final revSelBwd = selectAllTyped<int>(revNodes.reversed);
  var toggleRev = false;

  final sortRoot = D3Node.svg('g');
  final sortNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      sortRoot.appendChild(D3Node.svg('rect')..setDatum<int>((i * 73) % 200)),
  ];
  final sortSel = selectAllTyped<int>(sortNodes);
  var sortAsc = true;

  final mergeSelA = selectAllTyped<int>(<D3Node?>[
    for (var i = 0; i < 200; i++)
      if (i.isEven) sortedNodes[i] else null,
  ]);
  final mergeSelB = selectAllTyped<int>(<D3Node?>[
    for (var i = 0; i < 200; i++)
      if (i.isOdd) sortedNodes[i] else null,
  ]);

  final gupRoot = D3Node.svg('g');
  var toggleGup = false;

  return runSelectionCases(<String, (int, SelectionBenchCase)>{
    'selector.tag.100': (1, () => tree.querySelectorAll('rect').length),
    'selector.class.100': (1, () => tree.querySelectorAll('.highlight').length),
    'selector.id.100': (1, () => tree.querySelector('#r-3-12') != null ? 1 : 0),
    'selector.compound.100': (
      1,
      () => tree.querySelectorAll('g.even > rect.highlight').length,
    ),
    'data.keyed.200': (
      1,
      () {
        toggleKey = !toggleKey;
        final data = toggleKey ? benchKeysB : benchKeysA;
        final res = joinSel.data<String>(data, key: (d, _) => d);
        return res.groups[0].length + res.enterGroups[0].length;
      },
    ),
    'data.index.200': (
      1,
      () {
        final res = joinSel.data<String>(benchKeysA);
        return res.groups[0].length + res.exitGroups[0].length;
      },
    ),
    'order.sorted.200': (
      1,
      () {
        sortedSel.order();
        return sortedRoot.children.length;
      },
    ),
    'order.reverse.200': (
      1,
      () {
        toggleRev = !toggleRev;
        (toggleRev ? revSelBwd : revSelFwd).order();
        return revRoot.children.length;
      },
    ),
    'sort.200': (
      1,
      () {
        sortAsc = !sortAsc;
        final out = sortSel.sort(sortAsc ? (a, b) => a - b : (a, b) => b - a);
        return out.node()!.datumAs<int>()!;
      },
    ),
    'merge.200': (1, () => mergeSelA.merge(mergeSelB).groups[0].length),
    'gup.cycle.100': (
      1,
      () {
        toggleGup = !toggleGup;
        final data = toggleGup ? benchGupA : benchGupB;
        select(gupRoot)
            .selectAll('rect')
            .data<String>(data, key: (d, _) => d)
            .join(
              enter: (enter) => enter
                  .append('rect')
                  .classed('enter', true)
                  .attrBy('x', (_, _, i, _) => '${i * 8}'),
              update: (update) => update
                  .classed('enter', false)
                  .classed('update', true)
                  .attrBy('x', (_, _, i, _) => '${i * 8}'),
            );
        return gupRoot.children.length;
      },
    ),
  });
}

void main() {
  runBenchmarks().forEach(print);
}
