// Ported from d3-selection v3.0.0 test/selection/join-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test('selection.join(name) enter-appends elements', () {
    final doc = TestDocument.parse();
    select(doc.body)
        .selectAll('p')
        .data<int>(<int>[1, 3])
        .join(tag: 'p')
        .textBy((_, d, _, _) => '$d');
    expect(doc.body.innerMarkup(), '<p>1</p><p>3</p>');
  });

  test('selection.join(name) exit-removes elements', () {
    final doc = TestDocument.parse('<p>1</p><p>2</p><p>3</p>');
    select(doc.body)
        .selectAll('p')
        .data<int>(<int>[1, 3])
        .join(tag: 'p')
        .textBy((_, d, _, _) => '$d');
    expect(doc.body.innerMarkup(), '<p>1</p><p>3</p>');
  });

  test('selection.join(enter, update, exit) calls the specified functions', () {
    final doc = TestDocument.parse('<p>1</p><p>2</p>');
    select(doc.body)
        .selectAll('p')
        .datumBy<String>((node, _, _, _) => node.textContent)
        .data<int>(<int>[1, 3], key: (d, _) => '$d', nodeKey: (_, d, _, _) => d)
        .join(
          enter: (enter) => enter
              .append('p')
              .attr('class', 'enter')
              .textBy((_, d, _, _) => '$d'),
          update: (update) => update.attr('class', 'update'),
          exit: (exit) => exit.attr('class', 'exit'),
        );
    expect(
      doc.body.innerMarkup(),
      '<p class="update">1</p><p class="exit">2</p><p class="enter">3</p>',
    );
  });

  test('selection.join(…) reorders nodes to match the data', () {
    final doc = TestDocument.parse();
    var p = select(doc.body)
        .selectAll('p')
        .data<int>(<int>[1, 3], key: (d, _) => '$d')
        .join(enter: (enter) => enter.append('p').textBy((_, d, _, _) => '$d'));
    expect(doc.body.innerMarkup(), '<p>1</p><p>3</p>');
    p = p
        .data<int>(<int>[0, 3, 1, 2, 4], key: (d, _) => '$d')
        .join(enter: (enter) => enter.append('p').textBy((_, d, _, _) => '$d'));
    expect(doc.body.innerMarkup(), '<p>0</p><p>3</p><p>1</p><p>2</p><p>4</p>');
  });

  test(
    'selection.join(enter, update, exit) allows callbacks to return a '
    'transition',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );
}
