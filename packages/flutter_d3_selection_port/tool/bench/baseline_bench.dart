// Original code, not ported from d3-selection: frozen baseline benchmarks.
// Prints JSONL benchmark lines to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_selection_port/d3_selection.dart';

import '../../test/port/baseline_selection.dart';
import 'bench_runner.dart';

/// Runs all 11 baseline workloads and returns JSONL lines.
List<String> runBenchmarks() {
  final tree = buildBenchSceneTree();

  // Keyed join tree (200 children).
  final joinRoot = D3Node.svg('g');
  for (final k in benchKeysA) {
    joinRoot.appendChild(D3Node.svg('rect')..setDatum<String>(k));
  }
  var toggleKey = false;

  // Order/sort trees (200 children).
  final sortedRoot = D3Node.svg('g');
  final sortedNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      sortedRoot.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
  ];

  final revRoot = D3Node.svg('g');
  final revNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      revRoot.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
  ];
  final revOrder = revNodes.reversed.toList();
  var toggleRev = false;

  final sortRoot = D3Node.svg('g');
  final sortNodes = <D3Node>[
    for (var i = 0; i < 200; i++)
      sortRoot.appendChild(D3Node.svg('rect')..setDatum<int>((i * 73) % 200)),
  ];
  var sortAsc = true;

  // Merge groups (200 slots, alternating nulls).
  final mergeA = <D3Node?>[
    for (var i = 0; i < 200; i++)
      if (i.isEven) sortedNodes[i] else null,
  ];
  final mergeB = <D3Node?>[
    for (var i = 0; i < 200; i++)
      if (i.isOdd) sortedNodes[i] else null,
  ];

  // Full GUP tree (100 children).
  final gupRoot = D3Node.svg('g');
  var toggleGup = false;

  return runSelectionCases(<String, (int, SelectionBenchCase)>{
    'selector.tag.100': (
      1,
      () => baselineQuerySelectorAll(tree, 'rect').length,
    ),
    'selector.class.100': (
      1,
      () => baselineQuerySelectorAll(tree, '.highlight').length,
    ),
    'selector.id.100': (
      1,
      () => baselineQuerySelectorAll(tree, '#r-3-12').length,
    ),
    'selector.compound.100': (
      1,
      () => baselineQuerySelectorAll(tree, 'g.even > rect.highlight').length,
    ),
    'data.keyed.200': (
      1,
      () {
        toggleKey = !toggleKey;
        final data = toggleKey ? benchKeysB : benchKeysA;
        final res = baselineBindKey<String>(
          joinRoot,
          List<D3Node?>.of(joinRoot.children),
          data,
          (d, _) => d,
        );
        return res.update.length + res.enter.length;
      },
    ),
    'data.index.200': (
      1,
      () {
        final group = List<D3Node?>.of(joinRoot.children);
        final enter = <D3EnterNode<String>?>[];
        final update = <D3Node?>[];
        final exit = <D3Node?>[];
        for (var i = 0; i < benchKeysA.length; i++) {
          if (i < group.length && group[i] != null) {
            group[i]!.setDatum<String>(benchKeysA[i]);
            update.add(group[i]);
            enter.add(null);
          } else {
            enter.add(D3EnterNode<String>(joinRoot, benchKeysA[i]));
            update.add(null);
          }
        }
        return update.length + exit.length;
      },
    ),
    'order.sorted.200': (
      1,
      () {
        baselineOrder(sortedNodes);
        return sortedRoot.children.length;
      },
    ),
    'order.reverse.200': (
      1,
      () {
        toggleRev = !toggleRev;
        baselineOrder(toggleRev ? revOrder : revNodes);
        return revRoot.children.length;
      },
    ),
    'sort.200': (
      1,
      () {
        sortAsc = !sortAsc;
        final copy = List<D3Node?>.of(sortNodes)
          ..sort((a, b) {
            final da = a!.datumAs<int>()!;
            final db = b!.datumAs<int>()!;
            return sortAsc ? da - db : db - da;
          });
        baselineOrder(copy);
        return copy.first!.datumAs<int>()!;
      },
    ),
    'merge.200': (
      1,
      () {
        final merged = <D3Node?>[];
        for (var i = 0; i < mergeA.length; i++) {
          merged.add(mergeA[i] ?? mergeB[i]);
        }
        return merged.length;
      },
    ),
    'gup.cycle.100': (
      1,
      () {
        toggleGup = !toggleGup;
        final data = toggleGup ? benchGupA : benchGupB;
        final existing = baselineQuerySelectorAll(gupRoot, 'rect');
        final res = baselineBindKey<String>(
          gupRoot,
          List<D3Node?>.of(existing),
          data,
          (d, _) => d,
        );
        for (final ex in res.exit) {
          ex?.parent?.removeChild(ex);
        }
        final merged = List<D3Node?>.filled(data.length, null);
        for (var i = 0; i < data.length; i++) {
          final up = res.update[i];
          if (up != null) {
            up
              ..setAttribute('x', '${i * 8}')
              ..removeClass('enter')
              ..addClass('update');
            merged[i] = up;
          } else {
            final en = res.enter[i]!;
            final node = D3Node.svg('rect')
              ..setDatum<String>(en.datum)
              ..setAttribute('x', '${i * 8}')
              ..addClass('enter');
            en.appendChild(node);
            merged[i] = node;
          }
        }
        baselineOrder(merged);
        return gupRoot.children.length;
      },
    ),
  });
}

void main() {
  runBenchmarks().forEach(print);
}
