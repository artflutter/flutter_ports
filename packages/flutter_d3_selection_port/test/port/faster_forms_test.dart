// Original code, not ported from d3-selection: faster-form twin tests.

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import 'baseline_selection.dart';

D3Node _buildSampleTree() {
  final root = D3Node.svg();
  for (var g = 0; g < 4; g++) {
    final group = root.appendChild(
      D3Node.svg('g')
        ..id = 'g-$g'
        ..addClass(g.isEven ? 'even' : 'odd')
        ..setAttribute('data-group', '$g'),
    );
    for (var i = 0; i < 15; i++) {
      final rect = D3Node.svg('rect')
        ..id = 'r-$g-$i'
        ..addClass('bar')
        ..setAttribute('data-idx', '$i');
      if (i % 3 == 0) rect.addClass('highlight');
      if (i % 5 == 0) rect.addClass('enter');
      group.appendChild(rect);
    }
  }
  return root;
}

void main() {
  group('Faster-form twins against frozen baseline', () {
    test('zero-RegExp CSS selector matches baseline across all forms', () {
      final root = _buildSampleTree();
      const selectors = <String>[
        '*',
        'rect',
        'g',
        '#r-2-7',
        '.bar',
        '.highlight',
        '.enter',
        'rect.highlight',
        'g.even',
        'g.odd > rect.highlight',
        'g.even rect.enter',
        'rect[data-idx="4"]',
        'rect[data-idx]',
        'rect:first-child',
        'rect:last-child',
        '#r-0-0, #r-3-14, rect.enter',
      ];
      for (final sel in selectors) {
        final fast = root.querySelectorAll(sel);
        final base = baselineQuerySelectorAll(root, sel);
        expect(fast, equals(base), reason: 'selector `$sel` mismatch');
        final matchFn = matcher(sel);
        for (final node in root.querySelectorAll('*')) {
          expect(
            matchFn(node),
            baselineMatches(node, sel),
            reason: 'matcher(`$sel`) mismatch on $node',
          );
        }
      }
    });

    test('single-pass O(n) keyed data join matches baseline on duplicates', () {
      final scenarios = <List<String>>[
        <String>['a', 'b', 'c', 'd', 'e'],
        <String>['e', 'a', 'f', 'c', 'g'],
        <String>['c', 'c', 'a', 'h', 'h'],
        <String>['z', 'y'],
        <String>[],
        <String>['a', 'b', 'a'],
      ];

      final rootFast = D3Node.svg('g');
      final rootBase = D3Node.svg('g');

      for (final data in scenarios) {
        final fastGroup = List<D3Node?>.of(rootFast.children);
        final baseGroup = List<D3Node?>.of(rootBase.children);

        final fastJoin = select(rootFast)
            .selectAll('rect')
            .data<String>(data, key: (d, _) => d);
        final baseJoin = baselineBindKey<String>(
          rootBase,
          baseGroup,
          data,
          (d, _) => d,
        );

        expect(
          <String?>[for (final e in fastJoin.enterGroups[0]) e?.datum],
          <String?>[for (final e in baseJoin.enter) e?.datum],
        );
        expect(
          <String?>[
            for (final e in fastJoin.enterGroups[0]) e?.next?.datumAs<String>(),
          ],
          <String?>[for (final e in baseJoin.enter) e?.next?.datumAs<String>()],
        );
        expect(
          <String?>[for (final n in fastJoin.groups[0]) n?.datumAs<String>()],
          <String?>[for (final n in baseJoin.update) n?.datumAs<String>()],
        );
        expect(
          <String?>[
            for (final n in fastJoin.exitGroups[0]) n?.datumAs<String>(),
          ],
          <String?>[for (final n in baseJoin.exit) n?.datumAs<String>()],
        );

        // Materialize both trees so next step sees identical DOM state.
        fastJoin.join(tag: 'rect');
        for (final ex in baseJoin.exit) {
          ex?.parent?.removeChild(ex);
        }
        for (final en in baseJoin.enter) {
          if (en != null) {
            final node = D3Node.svg('rect')..setDatum<String>(en.datum);
            en.appendChild(node);
          }
        }
        final baseMerged = <D3Node?>[
          for (var i = 0; i < data.length; i++)
            baseJoin.update[i] ??
                rootBase.children.firstWhere(
                  (c) => c.datumAs<String>() == data[i],
                ),
        ];
        baselineOrder(baseMerged);

        expect(
          <String>[for (final c in rootFast.children) c.datumAs<String>()!],
          <String>[for (final c in rootBase.children) c.datumAs<String>()!],
        );
        expect(fastGroup.length, baseGroup.length);
      }
    });

    test(
      'O(1) childIndex order() matches baseline compareDocumentPosition',
      () {
        final rootFast = D3Node.svg('g');
        final rootBase = D3Node.svg('g');
        final nodesFast = <D3Node>[];
        final nodesBase = <D3Node>[];
        for (var i = 0; i < 20; i++) {
          nodesFast.add(
            rootFast.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
          );
          nodesBase.add(
            rootBase.appendChild(D3Node.svg('rect')..setDatum<int>(i)),
          );
        }

        // Permute into a tricky order (odds reversed, then evens).
        final permFast = <D3Node>[
          for (var i = 19; i >= 1; i -= 2) nodesFast[i],
          for (var i = 0; i < 20; i += 2) nodesFast[i],
        ];
        final permBase = <D3Node>[
          for (var i = 19; i >= 1; i -= 2) nodesBase[i],
          for (var i = 0; i < 20; i += 2) nodesBase[i],
        ];

        selectAll(permFast).order();
        baselineOrder(permBase);

        expect(
          <int>[for (final c in rootFast.children) c.datumAs<int>()!],
          <int>[for (final c in rootBase.children) c.datumAs<int>()!],
        );

        // Re-running order() on already-ordered nodes must be a no-op.
        final revBefore = rootFast.treeRevision;
        selectAll(permFast).order();
        expect(rootFast.treeRevision, revBefore);
      },
    );
  });
}
