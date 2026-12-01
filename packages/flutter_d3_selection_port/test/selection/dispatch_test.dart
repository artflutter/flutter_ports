// Ported from d3-selection v3.0.0 test/selection/dispatch-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

import '../support/scene_harness.dart';

void main() {
  test(
    'selection.dispatch(type) dispatches a custom event of the specified type '
    'to each selected element in order',
    () {
      final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
      D3Event<String?>? event;
      final result = <Object>[];
      final one = doc.querySelector('#one')!;
      final two = doc.querySelector('#two')!;
      final s = selectAll(<D3Node>[one, two])
          .datumBy<String>((_, _, i, _) => 'node-$i')
          .on<String?>('bang', (node, e, d) {
            event = e;
            result.addAll(<Object>[node, d]);
          });
      expect(s.dispatch<String?>('bang'), same(s));
      expect(result, <Object>[one, 'node-0', two, 'node-1']);
      expect(event!.type, 'bang');
      expect(event!.bubbles, isFalse);
      expect(event!.cancelable, isFalse);
      expect(event!.detail, isNull);
    },
  );

  test('selection.dispatch(type, params) dispatches a custom event with the '
      'specified constant parameters', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    D3Event<String>? event;
    final result = <Object>[];
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two])
        .datumBy<String>((_, _, i, _) => 'node-$i')
        .on<String>('bang', (node, e, d) {
          event = e;
          result.addAll(<Object>[node, d]);
        });
    expect(
      s.dispatch<String>(
        'bang',
        bubbles: true,
        cancelable: true,
        detail: 'loud',
      ),
      same(s),
    );
    expect(result, <Object>[one, 'node-0', two, 'node-1']);
    expect(event!.type, 'bang');
    expect(event!.bubbles, isTrue);
    expect(event!.cancelable, isTrue);
    expect(event!.detail, 'loud');
  });

  test('selection.dispatch(type, function) dispatches a custom event with the '
      'specified parameter function', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    final result = <Object>[];
    final events = <D3Event<String>>[];
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node>[one, two])
        .datumBy<String>((_, _, i, _) => 'node-$i')
        .on<String>('bang', (node, e, d) {
          events.add(e);
          result.addAll(<Object>[node, d]);
        });
    expect(
      s.dispatchBy<String>(
        'bang',
        (_, _, i, _) => D3EventInit<String>(
          bubbles: true,
          cancelable: true,
          detail: 'loud-$i',
        ),
      ),
      same(s),
    );
    expect(result, <Object>[one, 'node-0', two, 'node-1']);
    expect(events[0].type, 'bang');
    expect(events[0].bubbles, isTrue);
    expect(events[0].cancelable, isTrue);
    expect(events[0].detail, 'loud-0');
    expect(events[1].type, 'bang');
    expect(events[1].bubbles, isTrue);
    expect(events[1].cancelable, isTrue);
    expect(events[1].detail, 'loud-1');
  });

  test('selection.dispatch(type) skips missing elements', () {
    final doc = TestDocument.parse("<h1 id='one'></h1><h1 id='two'></h1>");
    D3Event<String?>? event;
    final result = <Object>[];
    final one = doc.querySelector('#one')!;
    final two = doc.querySelector('#two')!;
    final s = selectAll(<D3Node?>[null, one, null, two])
        .datumBy<String>((_, _, i, _) => 'node-$i')
        .on<String?>('bang', (node, e, d) {
          event = e;
          result.addAll(<Object>[node, d]);
        });
    expect(s.dispatch<String?>('bang'), same(s));
    expect(result, <Object>[one, 'node-1', two, 'node-3']);
    expect(event!.type, 'bang');
    expect(event!.detail, isNull);
  });
}
