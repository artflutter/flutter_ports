// Original code, not ported from d3-selection: D3Local and scene-tree tests.
// bounds/sourceEvent unwrapping.

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

void main() {
  group('D3Local<T>', () {
    test('inherits from ancestors, shadows locally, and removes cleanly', () {
      final scale = local<double>();
      final label = local<String>();
      expect(scale.toString(), startsWith('@'));
      expect(scale.toString(), isNot(label.toString()));

      final root = D3Node.svg();
      final child = root.appendChild(D3Node.svg('g'));
      final leaf = child.appendChild(D3Node.svg('rect'));

      expect(scale.get(leaf), isNull);
      expect(scale.set(root, 1.5), 1.5);
      expect(scale.get(root), 1.5);
      expect(scale.get(child), 1.5);
      expect(scale.get(leaf), 1.5);

      scale.set(child, 2.5);
      expect(scale.get(root), 1.5);
      expect(scale.get(child), 2.5);
      expect(scale.get(leaf), 2.5);

      // Removing on leaf (not defined locally) returns false.
      expect(scale.remove(leaf), isFalse);
      expect(scale.get(leaf), 2.5);

      // Removing on child restores inheritance from root.
      expect(scale.remove(child), isTrue);
      expect(scale.get(leaf), 1.5);
      expect(scale.remove(child), isFalse);
    });
  });

  group('raise, lower, clone', () {
    test('raise moves selected nodes to the end of parent', () {
      final parent = D3Node.svg('g');
      final a = parent.appendChild(D3Node.svg('rect')..id = 'a');
      final b = parent.appendChild(D3Node.svg('rect')..id = 'b');
      final c = parent.appendChild(D3Node.svg('rect')..id = 'c');

      select(a).raise();
      expect(parent.children, <D3Node>[b, c, a]);
      // Raising already-last node is a no-op.
      final rev = parent.treeRevision;
      select(a).raise();
      expect(parent.treeRevision, rev);
    });

    test('lower moves selected nodes to the start of parent', () {
      final parent = D3Node.svg('g');
      final a = parent.appendChild(D3Node.svg('rect')..id = 'a');
      final b = parent.appendChild(D3Node.svg('rect')..id = 'b');
      final c = parent.appendChild(D3Node.svg('rect')..id = 'c');

      select(c).lower();
      expect(parent.children, <D3Node>[c, a, b]);
      // Lowering already-first node is a no-op.
      final rev = parent.treeRevision;
      select(c).lower();
      expect(parent.treeRevision, rev);
    });

    test('clone inserts shallow or deep copy immediately after original', () {
      final parent = D3Node.svg('g');
      final item = parent.appendChild(
        D3Node.svg('g')
          ..id = 'item'
          ..addClass('box')
          ..setStyle('opacity', '0.8')
          ..setDatum<int>(99)
          ..appendChild(D3Node.svg('rect')..setAttribute('width', '10')),
      );
      final tail = parent.appendChild(D3Node.svg('g')..id = 'tail');

      final shallow = selectTyped<int>(item).clone();
      final shallowNode = shallow.node()!;
      expect(parent.children, <D3Node>[item, shallowNode, tail]);
      expect(shallowNode.children, isEmpty);
      expect(shallowNode.hasClass('box'), isTrue);
      expect(shallowNode.getStyle('opacity'), '0.8');
      expect(shallowNode.datumAs<int>(), 99);

      final deep = selectTyped<int>(item).clone(deep: true);
      final deepNode = deep.node()!;
      expect(deepNode.children, hasLength(1));
      expect(deepNode.children.first.getAttribute('width'), '10');
      expect(identical(deepNode.children.first, item.children.first), isFalse);
    });
  });

  group('CSS selector combinators & attributes', () {
    test(r'supports [attr], [attr=val], [attr~=val], ^=, $=, *= and >', () {
      final root = D3Node.svg();
      final g1 = root.appendChild(D3Node.svg('g')..addClass('layer'));
      final g2 = g1.appendChild(D3Node.svg('g')..addClass('nested'));
      final r1 = g1.appendChild(
        D3Node.svg('rect')
          ..setAttribute('data-role', 'primary bar')
          ..setAttribute('data-name', 'alpha-01'),
      );
      final r2 = g2.appendChild(
        D3Node.svg('rect')
          ..setAttribute('data-role', 'secondary')
          ..setAttribute('data-name', 'beta-02'),
      );

      expect(root.querySelectorAll('g.layer > rect'), <D3Node>[r1]);
      expect(root.querySelectorAll('g.layer rect'), <D3Node>[r2, r1]);
      expect(root.querySelectorAll('[data-role~="bar"]'), <D3Node>[r1]);
      expect(root.querySelectorAll('[data-name^="alpha"]'), <D3Node>[r1]);
      expect(root.querySelectorAll(r'[data-name$="02"]'), <D3Node>[r2]);
      expect(root.querySelectorAll('[data-name*="ta-"]'), <D3Node>[r2]);
      expect(root.querySelectorAll('rect:empty'), <D3Node>[r2, r1]);
    });
  });

  group('Events & pointer bounds', () {
    test('bubbles, capture, stopPropagation, and preventDefault', () {
      final root = D3Node.svg();
      final child = root.appendChild(D3Node.svg('rect'));
      final trace = <String>[];

      select(root)
        ..on<String>(
          'ping',
          (_, e, _) => trace.add('root-cap:${e.detail}'),
          capture: true,
        )
        ..on<String>(
          'ping.bub',
          (_, e, _) => trace.add('root-bub:${e.detail}'),
        );

      select(child).on<String>('ping', (_, e, _) {
        trace.add('child:${e.detail}');
        e.preventDefault();
      });

      final ev = D3Event<String>(
        'ping',
        bubbles: true,
        cancelable: true,
        detail: 'ok',
      );
      child.dispatchEvent(ev);
      expect(trace, <String>['root-cap:ok', 'child:ok', 'root-bub:ok']);
      expect(ev.defaultPrevented, isTrue);

      trace.clear();
      select(child).on<String>('ping', (_, e, _) {
        trace.add('child-stop');
        e.stopPropagation();
      });
      child.dispatchEvent(
        D3Event<String>('ping', bubbles: true, detail: 'stop'),
      );
      expect(trace, <String>['root-cap:stop', 'child-stop']);
    });

    test('pointer applies D3Bounds offset and unwraps sourceEvent', () {
      final node = D3Node.svg('rect')
        ..bounds = const D3Bounds(
          left: 100,
          top: 50,
          width: 200,
          height: 120,
          clientLeft: 2,
          clientTop: 3,
        );
      const raw = D3PointerEvent(
        clientX: 142,
        clientY: 88,
        type: 'pointerdown',
      );
      const wrapped = D3PointerEvent(
        clientX: 0,
        clientY: 0,
        type: 'custom',
        sourceEvent: raw,
      );
      expect(sourceEvent(wrapped), same(raw));
      expect(pointer(wrapped, node), (40.0, 35.0));
    });
  });
}
