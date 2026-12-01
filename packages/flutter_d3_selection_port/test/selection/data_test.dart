// Ported from d3-selection v3.0.0 test/selection/data-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../asserts.dart';
import '../support/scene_harness.dart';

void main() {
  test('selection.data(values) binds the specified values to the selected '
      'elements by index', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final three = doc.body.querySelector('#three')!;
    final join = select(doc.body)
        .selectAll('div')
        .data<String>(<String>['foo', 'bar', 'baz']);
    expect(one.datumAs<String>(), 'foo');
    expect(two.datumAs<String>(), 'bar');
    expect(three.datumAs<String>(), 'baz');
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[one, two, three],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertEnterSelection(
      join.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[null, null, null],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      join.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, null, null],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('selection.data(values) accepts an iterable', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final join = select(doc.body)
        .selectAll('div')
        .data<String>(<String>{'foo', 'bar', 'baz'}.toList());
    expect(join.dataValues(), <String>['foo', 'bar', 'baz']);
  });

  test(
    'selection.data(null) is not allowed',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test('selection.data() returns the bound data', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final join = select(doc.body)
        .selectAll('div')
        .data<String>(<String>['foo', 'bar', 'baz']);
    expect(join.dataValues(), <String>['foo', 'bar', 'baz']);
  });

  test('selection.data(values) puts unbound data in the enter selection', () {
    final doc = TestDocument.parse("<div id='one'></div><div id='two'></div>");
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final join = select(doc.body)
        .selectAll('div')
        .data<String>(<String>['foo', 'bar', 'baz']);
    expect(one.datumAs<String>(), 'foo');
    expect(two.datumAs<String>(), 'bar');
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[one, two, null],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertEnterSelection(
      join.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[null, null, enterNode(doc.body, 'baz')],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      join.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, null],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test(
    'selection.data(values) puts unbound elements in the exit selection',
    () {
      final doc = TestDocument.parse(
        "<div id='one'></div><div id='two'></div><div id='three'></div>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      final three = doc.body.querySelector('#three')!;
      final join = select(doc.body)
          .selectAll('div')
          .data<String>(<String>['foo', 'bar']);
      expect(one.datumAs<String>(), 'foo');
      expect(two.datumAs<String>(), 'bar');
      assertSelection(
        join,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertEnterSelection(
        join.enter(),
        groups: <List<D3EnterNode<String>?>>[
          <D3EnterNode<String>?>[null, null],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertSelection(
        join.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[null, null, three],
        ],
        parents: <D3Node?>[doc.body],
      );
    },
  );

  test('selection.data(values) binds the specified values to each group '
      'independently', () {
    final doc = TestDocument.parse(
      "<div id='zero'><span id='one'></span><span id='two'></span></div>"
      "<div id='three'><span id='four'></span><span id='five'></span></div>",
    );
    final zero = doc.body.querySelector('#zero')!;
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final three = doc.body.querySelector('#three')!;
    final four = doc.body.querySelector('#four')!;
    final five = doc.body.querySelector('#five')!;
    final join = select(doc.body)
        .selectAll('div')
        .selectAll('span')
        .data<String>(<String>['foo', 'bar']);
    expect(one.datumAs<String>(), 'foo');
    expect(two.datumAs<String>(), 'bar');
    expect(four.datumAs<String>(), 'foo');
    expect(five.datumAs<String>(), 'bar');
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[one, two],
        <D3Node?>[four, five],
      ],
      parents: <D3Node?>[zero, three],
    );
    assertEnterSelection(
      join.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[null, null],
        <D3EnterNode<String>?>[null, null],
      ],
      parents: <D3Node?>[zero, three],
    );
    assertSelection(
      join.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, null],
        <D3Node?>[null, null],
      ],
      parents: <D3Node?>[zero, three],
    );
  });

  test('selection.data(function) binds the specified return values to the '
      'selected elements by index', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final three = doc.body.querySelector('#three')!;
    final join = select(doc.body)
        .selectAll('div')
        .dataBy<String, Null>((_, _, _, _) => <String>['foo', 'bar', 'baz']);
    expect(one.datumAs<String>(), 'foo');
    expect(two.datumAs<String>(), 'bar');
    expect(three.datumAs<String>(), 'baz');
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[one, two, three],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test('selection.data(function) passes the values function datum, index and '
      'parents', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child></child><child></child></parent>"
      "<parent id='two'><child></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final results = <(D3Node?, String?, int, List<D3Node?>)>[];

    selectAll(<D3Node>[one, two])
        .datumBy<String>((_, _, i, _) => 'parent-$i')
        .selectAll('child')
        .dataBy<String, String>((parent, d, i, nodes) {
          results.add((parent, d, i, nodes));
          return <String>['foo', 'bar'];
        });

    expectCallbackRecords(results, <(D3Node?, String?, int, List<D3Node?>)>[
      (one, 'parent-0', 0, <D3Node?>[one, two]),
      (two, 'parent-1', 1, <D3Node?>[one, two]),
    ]);
  });

  test(
    'selection.data(values, function) joins data to element using the computed '
    'keys',
    () {
      final doc = TestDocument.parse(
        "<node id='one'></node><node id='two'></node><node id='three'></node>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      final three = doc.body.querySelector('#three')!;
      final join = select(doc.body)
          .selectAll('node')
          .data<String>(
            <String>['one', 'four', 'three'],
            key: (d, _) => d,
            nodeKey: (node, _, _, _) => node.id ?? '',
          );
      assertSelection(
        join,
        groups: <List<D3Node?>>[
          <D3Node?>[one, null, three],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertEnterSelection(
        join.enter(),
        groups: <List<D3EnterNode<String>?>>[
          <D3EnterNode<String>?>[
            null,
            enterNode(doc.body, 'four', three),
            null,
          ],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertSelection(
        join.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[null, two, null],
        ],
        parents: <D3Node?>[doc.body],
      );
    },
  );

  test(
    'selection.data(values, function) puts elements with duplicate keys into '
    'update or exit',
    () {
      final doc = TestDocument.parse(
        "<node id='one' name='foo'></node>"
        "<node id='two' name='foo'></node>"
        "<node id='three' name='bar'></node>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      final three = doc.body.querySelector('#three')!;
      final join = select(doc.body)
          .selectAll('node')
          .data<String>(
            <String>['foo'],
            key: (d, _) => d,
            nodeKey: (node, _, _, _) => node.getAttribute('name') ?? '',
          );
      assertSelection(
        join,
        groups: <List<D3Node?>>[
          <D3Node?>[one],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertEnterSelection(
        join.enter(),
        groups: <List<D3EnterNode<String>?>>[
          <D3EnterNode<String>?>[null],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertSelection(
        join.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[null, two, three],
        ],
        parents: <D3Node?>[doc.body],
      );
    },
  );

  test(
    'selection.data(values, function) puts elements with duplicate keys into '
    'exit',
    () {
      final doc = TestDocument.parse(
        "<node id='one' name='foo'></node>"
        "<node id='two' name='foo'></node>"
        "<node id='three' name='bar'></node>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      final three = doc.body.querySelector('#three')!;
      final join = select(doc.body)
          .selectAll('node')
          .data<String>(
            <String>['bar'],
            key: (d, _) => d,
            nodeKey: (node, _, _, _) => node.getAttribute('name') ?? '',
          );
      assertSelection(
        join,
        groups: <List<D3Node?>>[
          <D3Node?>[three],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertEnterSelection(
        join.enter(),
        groups: <List<D3EnterNode<String>?>>[
          <D3EnterNode<String>?>[null],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertSelection(
        join.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[one, two, null],
        ],
        parents: <D3Node?>[doc.body],
      );
    },
  );

  test('selection.data(values, function) puts data with duplicate keys into '
      'update and enter', () {
    final doc = TestDocument.parse(
      "<node id='one'></node><node id='two'></node><node id='three'></node>",
    );
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final three = doc.body.querySelector('#three')!;
    final join = select(doc.body)
        .selectAll('node')
        .data<String>(
          <String>['one', 'one', 'two'],
          key: (d, _) => d,
          nodeKey: (node, _, _, _) => node.id ?? '',
        );
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[one, null, two],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertEnterSelection(
      join.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[null, enterNode(doc.body, 'one', two), null],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      join.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, null, three],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test(
    'selection.data(values, function) puts data with duplicate keys into enter',
    () {
      final doc = TestDocument.parse(
        "<node id='one'></node><node id='two'></node><node id='three'></node>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      final three = doc.body.querySelector('#three')!;
      final join = select(doc.body)
          .selectAll('node')
          .data<String>(
            <String>['foo', 'foo', 'two'],
            key: (d, _) => d,
            nodeKey: (node, _, _, _) => node.id ?? '',
          );
      assertSelection(
        join,
        groups: <List<D3Node?>>[
          <D3Node?>[null, null, two],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertEnterSelection(
        join.enter(),
        groups: <List<D3EnterNode<String>?>>[
          <D3EnterNode<String>?>[
            enterNode(doc.body, 'foo', two),
            enterNode(doc.body, 'foo', two),
            null,
          ],
        ],
        parents: <D3Node?>[doc.body],
      );
      assertSelection(
        join.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[one, null, three],
        ],
        parents: <D3Node?>[doc.body],
      );
    },
  );

  test(
    'selection.data(values, function) passes the key function datum, index and '
    'nodes or data',
    () {
      final doc = TestDocument.parse(
        "<node id='one'></node><node id='two'></node>",
      );
      final one = doc.body.querySelector('#one')!;
      final two = doc.body.querySelector('#two')!;
      select(one).datum<String>('foo');

      final nodeCalls = <(D3Node, String?, int, List<D3Node?>)>[];
      final dataCalls = <(String, int)>[];

      select(doc.body)
          .selectAllAs<String?>('node')
          .data<String>(
            <String>['foo', 'bar'],
            key: (d, i) {
              dataCalls.add((d, i));
              return d;
            },
            nodeKey: (node, d, i, nodes) {
              nodeCalls.add((node, d, i, List<D3Node?>.of(nodes)));
              return d ?? node.id ?? '';
            },
          );

      expectCallbackRecords(nodeCalls, <(D3Node?, String?, int, List<D3Node?>)>[
        (one, 'foo', 0, <D3Node?>[one, two]),
        (two, null, 1, <D3Node?>[one, two]),
      ]);
      expect(dataCalls, <(String, int)>[('foo', 0), ('bar', 1)]);
    },
  );

  test('selection.data(values, function) applies the order of the data', () {
    final doc = TestDocument.parse(
      "<div id='one'></div><div id='two'></div><div id='three'></div>",
    );
    final one = doc.body.querySelector('#one')!;
    final two = doc.body.querySelector('#two')!;
    final three = doc.body.querySelector('#three')!;
    final join = select(doc.body)
        .selectAll('div')
        .data<String>(
          <String>['four', 'three', 'one', 'five', 'two'],
          key: (d, _) => d,
          nodeKey: (node, _, _, _) => node.id ?? '',
        );
    assertSelection(
      join,
      groups: <List<D3Node?>>[
        <D3Node?>[null, three, one, null, two],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertEnterSelection(
      join.enter(),
      groups: <List<D3EnterNode<String>?>>[
        <D3EnterNode<String>?>[
          enterNode(doc.body, 'four', three),
          null,
          null,
          enterNode(doc.body, 'five', two),
          null,
        ],
      ],
      parents: <D3Node?>[doc.body],
    );
    assertSelection(
      join.exit(),
      groups: <List<D3Node?>>[
        <D3Node?>[null, null, null],
      ],
      parents: <D3Node?>[doc.body],
    );
  });

  test(
    'selection.data(values) returns a new selection, and does not modify the '
    'original selection',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final root = doc.documentElement;
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final selection0 = select(root).selectAll('h1');
      final selection1 = selection0.data<int>(<int>[1, 2, 3]);
      final selection2 = selection1.data<int>(<int>[1]);
      assertSelection(
        selection0,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection1,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two, null],
        ],
        parents: <D3Node?>[root],
      );
      assertEnterSelection(
        selection1.enter(),
        groups: <List<D3EnterNode<int>?>>[
          <D3EnterNode<int>?>[null, null, enterNode(root, 3)],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection2,
        groups: <List<D3Node?>>[
          <D3Node?>[one],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection2.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[null, two, null],
        ],
        parents: <D3Node?>[root],
      );
    },
  );

  test(
    'selection.data(values, key) does not modify the groups array in-place',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      final root = doc.documentElement;
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final selection0 = select(root).selectAll('h1');
      final selection1 = selection0.data<int>(
        <int>[1, 2, 3],
        key: (_, i) => '$i',
        nodeKey: (_, _, i, _) => '$i',
      );
      final selection2 = selection1.data<int>(<int>[1], key: (_, i) => '$i');
      assertSelection(
        selection0,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection1,
        groups: <List<D3Node?>>[
          <D3Node?>[one, two, null],
        ],
        parents: <D3Node?>[root],
      );
      assertEnterSelection(
        selection1.enter(),
        groups: <List<D3EnterNode<int>?>>[
          <D3EnterNode<int>?>[null, null, enterNode(root, 3)],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection2,
        groups: <List<D3Node?>>[
          <D3Node?>[one],
        ],
        parents: <D3Node?>[root],
      );
      assertSelection(
        selection2.exit(),
        groups: <List<D3Node?>>[
          <D3Node?>[null, two, null],
        ],
        parents: <D3Node?>[root],
      );
    },
  );
}
