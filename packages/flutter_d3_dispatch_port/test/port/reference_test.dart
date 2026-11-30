// Original code, not ported from d3-dispatch: Node parity and twins.

import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:test/test.dart';

import 'baseline_dispatch.dart';
import 'dispatch_reference.dart';

void main() {
  for (var seed = 1; seed <= 64; seed++) {
    test('Node reference and faster-form twin seed $seed', () {
      var d = dispatch<int>(['tick', 'end']);
      var b = baselineDispatch<int>(['tick', 'end']);
      final trace = <String>[];
      final twin = <String>[];
      final callbacks = <DispatchCallback<int>>[
        for (var id = 0; id < 4; id++) (value) => trace.add('$id:$value'),
      ];
      final baselineCallbacks = <BaselineDispatchCallback<int>>[
        for (var id = 0; id < 4; id++) (value) => twin.add('$id:$value'),
      ];
      var state = seed;
      int next() => state = state * 48271 % 2147483647;
      const names = [
        'tick',
        'tick.a',
        'tick.b',
        'end.a',
        'tick.a end.a',
        '.a',
        ' tick.b\tend.b ',
      ];
      for (var step = 0; step < 80; step++) {
        final op = next() % 6;
        final name = names[next() % names.length];
        final id = next() % 4;
        switch (op) {
          case 0:
            d.on(name, callbacks[id]);
            b.on(name, baselineCallbacks[id]);
          case 1:
            d.onRemove(name);
            b.onRemove(name);
          case 2:
            d.call('tick', step);
            b.call('tick', step);
          case 3:
            d.apply('end', step);
            b.apply('end', step);
          case 4:
            trace.add('get:${callbacks.indexWhere((f) => f == d.onGet(name))}');
            twin.add(
              'get:${baselineCallbacks.indexWhere((f) => f == b.onGet(name))}',
            );
          case 5:
            final copy = d.copy();
            final baselineCopy = b.copy();
            d.onRemove('.a');
            b.onRemove('.a');
            copy.call('tick', -step);
            baselineCopy.call('tick', -step);
            d = copy;
            b = baselineCopy;
        }
      }
      expect(trace, referenceTraces[seed - 1]);
      expect(trace, twin);
    });
  }
}
