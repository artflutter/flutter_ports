// Original code, not ported from d3-selection: Node.js reference parity tests.

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'reference_data.dart';

void _verifyTrace(List<RefJoinStep> trace, {required bool keyed}) {
  final root = D3Node.svg('g');
  for (var stepIdx = 0; stepIdx < trace.length; stepIdx++) {
    final step = trace[stepIdx];
    final joined = select(root)
        .selectAll('rect')
        .data<String>(step.data, key: keyed ? (d, _) => d : null);

    final actualEnterData = <String?>[
      for (final e in joined.enterGroups[0]) e?.datum,
    ];
    final actualEnterNext = <String?>[
      for (final e in joined.enterGroups[0]) e?.next?.datumAs<String>(),
    ];
    final actualUpdateData = <String?>[
      for (final n in joined.groups[0]) n?.datumAs<String>(),
    ];
    final actualExitData = <String?>[
      for (final n in joined.exitGroups[0]) n?.datumAs<String>(),
    ];

    expect(
      actualEnterData,
      step.enterData,
      reason: 'step $stepIdx enterData mismatch',
    );
    expect(
      actualEnterNext,
      step.enterNext,
      reason: 'step $stepIdx enterNext mismatch',
    );
    expect(
      actualUpdateData,
      step.updateData,
      reason: 'step $stepIdx updateData mismatch',
    );
    expect(
      actualExitData,
      step.exitData,
      reason: 'step $stepIdx exitData mismatch',
    );

    final merged = joined.join(
      enter: (enter) =>
          enter.append('rect').attrBy('data-k', (_, d, _, _) => d),
      update: (update) => update.attrBy('data-k', (_, d, _, _) => d),
      exit: (exit) => exit.remove(),
    );

    final actualDomOrder = <String>[
      for (final c in root.children) c.datumAs<String>()!,
    ];
    final actualSelOrder = <String>[
      for (final c in merged.nodes()) c.datumAs<String>()!,
    ];

    expect(
      actualDomOrder,
      step.domOrder,
      reason: 'step $stepIdx domOrder mismatch',
    );
    expect(
      actualSelOrder,
      step.selOrder,
      reason: 'step $stepIdx selOrder mismatch',
    );
  }
}

void main() {
  group('Node.js $refNodeVersion reference parity', () {
    test(
      'keyed General Update Pattern matches upstream partitions and order',
      () {
        _verifyTrace(refKeyedTrace, keyed: true);
      },
    );

    test(
      'index General Update Pattern matches upstream partitions and order',
      () {
        _verifyTrace(refIndexTrace, keyed: false);
      },
    );

    test(
      'duplicate-key join matches upstream enter/update/exit partitions',
      () {
        _verifyTrace(refDuplicateTrace, keyed: true);
      },
    );

    test('selection.sort matches upstream DOM order', () {
      final sortRoot = D3Node.svg('g');
      for (final val in <int>[5, 1, 4, 2, 3]) {
        sortRoot.appendChild(D3Node.svg('rect')..setDatum<int>(val));
      }
      select(sortRoot).selectAllAs<int>('rect').sort((a, b) => a - b);
      expect(<int>[
        for (final c in sortRoot.children) c.datumAs<int>()!,
      ], refSortedAsc);

      select(sortRoot).selectAllAs<int>('rect').sort((a, b) => b - a);
      expect(<int>[
        for (final c in sortRoot.children) c.datumAs<int>()!,
      ], refSortedDesc);
    });

    test('D3Local inheritance and removal match upstream local()', () {
      final locA = local<String>();
      final locB = local<String>();
      final r = D3Node.svg('g');
      final c1 = r.appendChild(D3Node.svg('g'));
      final c2 = r.appendChild(D3Node.svg('g'));
      final leaf1 = c1.appendChild(D3Node.svg('rect'));
      final leaf2 = c2.appendChild(D3Node.svg('rect'));

      locA
        ..set(r, 'root-A')
        ..set(c1, 'c1-A');
      locB.set(c2, 'c2-B');

      expect(<String, String?>{
        'rA': locA.get(r),
        'c1A': locA.get(c1),
        'c2A': locA.get(c2),
        'leaf1A': locA.get(leaf1),
        'leaf2A': locA.get(leaf2),
        'rB': locB.get(r),
        'leaf1B': locB.get(leaf1),
        'leaf2B': locB.get(leaf2),
      }, refLocalBeforeRemove);

      expect(locA.remove(c1), refLocalRemovedC1);
      expect(locA.remove(leaf1), refLocalRemovedLeaf1);
      expect(locA.get(leaf1), refLocalLeaf1After);
    });

    test('namespace() resolutions match upstream Node.js output', () {
      for (final c in refNamespaceCases) {
        final actual = namespace(c.name);
        expect(actual.space, c.space, reason: 'space for ${c.name}');
        expect(actual.local, c.local, reason: 'local for ${c.name}');
      }
    });
  });
}
