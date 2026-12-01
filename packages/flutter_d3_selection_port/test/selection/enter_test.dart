// Ported from d3-selection v3.0.0 test/selection/enter-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.enter() returns an empty selection before a data-join', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    assertEnterSelection(
      s.enter(),
      groups: <List<D3EnterNode<Null>?>>[
        <D3EnterNode<Null>?>[null],
      ],
    );
  });

  test("selection.enter() shares the update selection's parents", () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    expect(identical(s.enter().parents, s.parents), isTrue);
  });

  test('selection.enter() returns the same selection each time', () {
    final doc = TestDocument.parse('<h1>hello</h1>');
    final s = select(doc.body);
    expect(s.enter().groups, equals(s.enter().groups));
    expect(s.enter().parents, equals(s.enter().parents));
  });

  test('selection.enter() contains unbound data after a data-join', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final s = select(doc.body)
        .selectAll('div')
        .data<String>(<String>['foo', 'bar', 'baz']);
    assertEnterSelection(
      s.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[null, null, enterNode(doc.body, 'baz')],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('selection.enter() uses the order of the data', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final three = doc.body.querySelector('#three')!;
    final s = select(doc.body)
        .selectAll('div')
        .data<String>(
          <String>['one', 'four', 'three', 'five'],
          key: (d, _) => d,
          nodeKey: (node, _, _, _) => node.id ?? '',
        );
    assertEnterSelection(
      s.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[
          null,
          enterNode(doc.body, 'four', three),
          null,
          enterNode(doc.body, 'five'),
        ],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('enter.append(…) inherits the namespaceURI from the parent', () {
    final doc = TestDocument.parse();
    final root = select(doc.body).append('div');
    final svg = root.append('svg');
    final g = svg
        .selectAll('g')
        .data<String>(<String>['foo'])
        .enter()
        .append('g');
    expect(root.node()!.namespaceUri, 'http://www.w3.org/1999/xhtml');
    expect(svg.node()!.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(g.node()!.namespaceUri, 'http://www.w3.org/2000/svg');
  });

  test('enter.append(…) does not override an explicit namespace', () {
    final doc = TestDocument.parse();
    final root = select(doc.body).append('div');
    final svg = root.append('svg');
    final g = svg
        .selectAll('g')
        .data<String>(<String>['foo'])
        .enter()
        .append('xhtml:g');
    expect(root.node()!.namespaceUri, 'http://www.w3.org/1999/xhtml');
    expect(svg.node()!.namespaceUri, 'http://www.w3.org/2000/svg');
    expect(g.node()!.namespaceUri, 'http://www.w3.org/1999/xhtml');
  });

  test(
    'enter.append(…) inserts entering nodes before the next node in the update '
    'selection',
    () {
      final doc = TestDocument.parse();
      var p = select(doc.body)
          .selectAll('p')
          .data<int>(<int>[1, 3], key: (d, _) => '$d');
      var merged = p.enter().append('p').textBy((_, d, _, _) => '$d').merge(p);
      p = merged.data<int>(<int>[0, 1, 2, 3, 4], key: (d, _) => '$d');
      merged = p.enter().append('p').textBy((_, d, _, _) => '$d').merge(p);
      expect(
        doc.body.innerMarkup(),
        '<p>0</p><p>1</p><p>2</p><p>3</p><p>4</p>',
      );
    },
  );

  test('enter.insert(…, before) inserts entering nodes before the sibling '
      'matching the specified selector', () {
    final doc = TestDocument.parse('<hr>');
    var p = select(doc.body)
        .selectAll('p')
        .data<int>(<int>[1, 3], key: (d, _) => '$d');
    var merged = p
        .enter()
        .insert('p', 'hr')
        .textBy((_, d, _, _) => '$d')
        .merge(p);
    p = merged.data<int>(<int>[0, 1, 2, 3, 4], key: (d, _) => '$d');
    merged = p.enter().insert('p', 'hr').textBy((_, d, _, _) => '$d').merge(p);
    expect(
      doc.body.innerMarkup(),
      '<p>1</p><p>3</p><p>0</p><p>2</p><p>4</p><hr></hr>',
    );
  });

  test('enter.insert(…, null) inserts entering nodes after the last child', () {
    final doc = TestDocument.parse();
    var p = select(doc.body)
        .selectAll('p')
        .data<int>(<int>[1, 3], key: (d, _) => '$d');
    var merged = p.enter().insert('p').textBy((_, d, _, _) => '$d').merge(p);
    p = merged.data<int>(<int>[0, 1, 2, 3, 4], key: (d, _) => '$d');
    merged = p.enter().insert('p').textBy((_, d, _, _) => '$d').merge(p);
    expect(doc.body.innerMarkup(), '<p>1</p><p>3</p><p>0</p><p>2</p><p>4</p>');
  });
}
