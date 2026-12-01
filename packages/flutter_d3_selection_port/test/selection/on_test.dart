// Ported from d3-selection v3.0.0 test/selection/on-test.js (ISC, Mike Bostock).
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.on(type, listener) registers a listeners for the specified '
      'event type on each selected element', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    var clicks = 0;
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]);
    expect(s.on<void>('click', (_, _, _) => ++clicks), same(s));
    s.dispatch<void>('click');
    expect(clicks, 2);
    s.dispatch<void>('tick');
    expect(clicks, 2);
  });

  test('selection.on(type, listener) observes the specified name, if any', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    var foo = 0;
    var bar = 0;
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    selectAll(<D3Node>[one, two])
      ..on<void>('click.foo', (_, _, _) => ++foo)
      ..on<void>('click.bar', (_, _, _) => ++bar)
      ..dispatch<void>('click');
    expect(foo, 2);
    expect(bar, 2);
  });

  test('selection.on(type, listener, capture) observes the specified capture '
      'flag, if any', () {
    final parent = D3Node('div');
    final child = D3Node('span');
    parent.appendChild(child);
    final order = <String>[];
    select(parent).on<void>(
      'click.foo',
      (_, _, _) => order.add('parent-capture'),
      capture: true,
    );
    select(child).on<void>('click', (_, _, _) => order.add('child-target'));
    select(child).dispatch<void>('click', bubbles: true);
    expect(order, <String>['parent-capture', 'child-target']);
  });

  test(
    'selection.on(type) returns the listener for the specified event type, if '
    'any',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      void clicked(D3Node node, D3Event<void> e, Null d) {}
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two]).on<void>('click', clicked);
      expect(s.getOn<void>('click'), same(clicked));
    },
  );

  test('selection.on(type) observes the specified name, if any', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    void clicked(D3Node node, D3Event<void> e, Null d) {}
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).on<void>('click.foo', clicked);
    expect(s.getOn<void>('click'), isNull);
    expect(s.getOn<void>('click.foo'), same(clicked));
    expect(s.getOn<void>('click.bar'), isNull);
    expect(s.getOn<void>('tick.foo'), isNull);
    expect(s.getOn<void>('.foo'), isNull);
  });

  test(
    'selection.on(type, null) removes the listener with the specified name, if '
    'any',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      var clicks = 0;
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two])
          .on<void>('click', (_, _, _) => ++clicks);
      expect(s.on<void>('click', null), same(s));
      expect(s.getOn<void>('click'), isNull);
      s.dispatch<void>('click');
      expect(clicks, 0);
    },
  );

  test('selection.on(type, null) observes the specified name, if any', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    var foo = 0;
    var bar = 0;
    void fooed(D3Node node, D3Event<void> e, Null d) => ++foo;
    void barred(D3Node node, D3Event<void> e, Null d) => ++bar;
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two])
        .on<void>('click.foo', fooed)
        .on<void>('click.bar', barred);
    expect(s.on<void>('click.foo', null), same(s));
    expect(s.getOn<void>('click.foo'), isNull);
    expect(s.getOn<void>('click.bar'), same(barred));
    s.dispatch<void>('click');
    expect(foo, 0);
    expect(bar, 2);
  });

  test(
    'selection.on(type, null, capture) ignores the specified capture flag, if '
    'any',
    () {
      final doc = TestDocument.parse();
      var clicks = 0;
      void clicked(D3Node node, D3Event<void> e, Null d) => ++clicks;
      final s = select(
        doc.document,
      ).on<void>('click.foo', clicked, capture: true)..dispatch<void>('click');
      expect(clicks, 1);
      s
        ..on<void>('.foo', null)
        ..dispatch<void>('click');
      expect(clicks, 1);
      expect(s.getOn<void>('click.foo'), isNull);
    },
  );

  test(
    'selection.on(name, null) removes all listeners with the specified name',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      var clicks = 0;
      var loads = 0;
      void clicked(D3Node node, D3Event<void> e, Null d) => ++clicks;
      void loaded(D3Node node, D3Event<void> e, Null d) => ++loads;
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two])
          .on<void>('click.foo', clicked)
          .on<void>('load.foo', loaded);
      expect(s.getOn<void>('click.foo'), same(clicked));
      expect(s.getOn<void>('load.foo'), same(loaded));
      s
        ..dispatch<void>('click')
        ..dispatch<void>('load');
      expect(clicks, 2);
      expect(loads, 2);
      expect(s.on<void>('.foo', null), same(s));
      expect(s.getOn<void>('click.foo'), isNull);
      expect(s.getOn<void>('load.foo'), isNull);
      s
        ..dispatch<void>('click')
        ..dispatch<void>('load');
      expect(clicks, 2);
      expect(loads, 2);
    },
  );

  test('selection.on(name, null) can remove a listener with capture', () {
    final doc = TestDocument.parse();
    var clicks = 0;
    void clicked(D3Node node, D3Event<void> e, Null d) => ++clicks;
    final s = select(doc.document).on<void>('click.foo', clicked, capture: true)
      ..dispatch<void>('click');
    expect(clicks, 1);
    s
      ..on<void>('.foo', null)
      ..dispatch<void>('click');
    expect(clicks, 1);
    expect(s.getOn<void>('click.foo'), isNull);
  });

  test('selection.on(name, listener) has no effect', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    var clicks = 0;
    void clicked(D3Node node, D3Event<void> e, Null d) => ++clicks;
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two]).on<void>('click.foo', clicked);
    expect(
      s.on<void>('.foo', (_, _, _) => throw StateError('should not run')),
      same(s),
    );
    expect(s.getOn<void>('click.foo'), same(clicked));
    s.dispatch<void>('click');
    expect(clicks, 2);
  });

  test('selection.on(type) skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    void clicked(D3Node node, D3Event<void> e, Null d) {}
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    selectAll(<D3Node>[one, two]).on<void>('click.foo', clicked);
    expect(
      selectAll(<D3Node?>[null, two]).getOn<void>('click.foo'),
      same(clicked),
    );
  });

  test('selection.on(type, listener) skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    var clicks = 0;
    void clicked(D3Node node, D3Event<void> e, Null d) => ++clicks;
    final two = doc.querySelector('#two')!;
    selectAll(<D3Node?>[null, two])
      ..on<void>('click.foo', clicked)
      ..dispatch<void>('click');
    expect(clicks, 1);
  });

  test('selection.on(type, listener) passes the event and listener data', () {
    final doc = TestDocument.parse(
      "<parent id='one'><child id='three'></child><child id='four'></child>"
      "</parent><parent id='two'><child id='five'></child></parent>",
    );
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final three = doc.querySelector('#three')!;
    final four = doc.querySelector('#four')!;
    final five = doc.querySelector('#five')!;
    final results = <(D3Node, String, String)>[];

    final s = selectAll(<D3Node>[one, two])
        .datumBy<String>((_, _, i, _) => 'parent-$i')
        .selectAll('child')
        .dataBy<String, String>(
          (_, _, i, _) => <String>['child-$i-0', 'child-$i-1'],
        )
        .on<void>('foo', (node, e, d) => results.add((node, e.type, d)));

    expect(results, isEmpty);
    s.dispatch<void>('foo');
    expect(results, <(D3Node, String, String)>[
      (three, 'foo', 'child-0-0'),
      (four, 'foo', 'child-0-1'),
      (five, 'foo', 'child-1-0'),
    ]);
  });

  test('selection.on(type, listener) passes the current listener data', () {
    final doc = TestDocument.parse();
    final results = <int?>[];
    final s = selectTyped<int?>(doc.document)
      ..on<void>('foo', (_, _, d) => results.add(d))
      ..dispatch<void>('foo');
    doc.document.setDatum<int>(42);
    s.dispatch<void>('foo');
    expect(results, <int?>[null, 42]);
  });
}
