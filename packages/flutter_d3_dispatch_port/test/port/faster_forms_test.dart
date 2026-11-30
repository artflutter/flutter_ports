// Original code, not ported from d3-dispatch: mutation and typed boundary tests.
// Keep upstream case names and explicit mutation steps readable.
// ignore_for_file: cascade_invocations, lines_longer_than_80_chars

import 'package:flutter_d3_dispatch_port/flutter_d3_dispatch_port.dart';
import 'package:test/test.dart';

void main() {
  test('validates every typename before reads or writes', () {
    void f(int _) {}
    final d = dispatch<int>(['tick']).on('tick', f);
    expect(() => d.on('tick unknown', (_) {}), throwsArgumentError);
    expect(() => d.onGet('tick unknown'), throwsArgumentError);
    expect(() => d.onRemove('tick unknown'), throwsArgumentError);
    expect(d.onGet('tick'), same(f));
    expect(() => d.call('unknown', 0), throwsArgumentError);
    expect(() => d.apply('tick.a', 0), throwsArgumentError);
  });
  test('ECMAScript whitespace and first-dot namespace parsing', () {
    for (final separator in [
      ' ',
      '\t',
      '\r',
      '\n',
      '\v',
      '\f',
      '\u00a0',
      '\u1680',
      '\u2000',
      '\u200a',
      '\u2028',
      '\u2029',
      '\u202f',
      '\u205f',
      '\u3000',
      '\ufeff',
    ]) {
      final d = dispatch<int>(['tick', 'end']);
      void f(int _) {}
      d.on('${separator}tick.a.b${separator}end.a.b$separator', f);
      expect(d.onGet('tick.a.b'), same(f));
      expect(d.onGet('end.a.b'), same(f));
      d.onRemove('.a.b');
      expect(d.onGet('tick.a.b end.a.b'), isNull);
      expect(() => dispatch<int>(['a${separator}b']), throwsArgumentError);
    }
  });
  test('empty namespace removes unnamed listeners on every type', () {
    final d = dispatch<int>(['tick', 'end']).on('tick end', (_) {});
    d.onRemove('  ');
    expect(d.onGet('tick end'), isNull);
    expect(dispatch<void>([]).copy(), isA<Dispatch<void>>());
  });
  test('nested mutation follows the upstream array snapshot generations', () {
    final d = dispatch<int>(['tick']);
    final trace = <String>[];
    d
        .on('tick.a', (n) {
          trace.add('a$n');
          if (n == 0) {
            d.onRemove('tick.b');
            d.call('tick', 1);
          } else {
            d.onRemove('tick.c');
          }
        })
        .on('tick.b', (n) => trace.add('b$n'))
        .on('tick.c', (n) => trace.add('c$n'));
    d.call('tick', 0);
    // The nested removal affects its newer snapshot, not the outer snapshot.
    expect(trace, ['a0', 'a1', 'c0']);
  });
  test(
    'append then nested removal suppresses the original pending listener',
    () {
      final d = dispatch<int>(['tick']);
      final trace = <String>[];
      d
          .on('tick.a', (n) {
            trace.add('a$n');
            if (n == 0) {
              d.on('tick.c', (n) => trace.add('c$n'));
              d.call('tick', 1);
            } else {
              d.onRemove('tick.b');
            }
          })
          .on('tick.b', (n) => trace.add('b$n'));
      d.call('tick', 0);
      expect(trace, ['a0', 'a1', 'c1']);
    },
  );
  test('copy during dispatch is isolated from pending removal', () {
    final d = dispatch<int>(['tick']);
    final trace = <String>[];
    Dispatch<int>? copy;
    d
        .on('tick.a', (n) {
          copy ??= d.copy();
          d.onRemove('tick.b');
        })
        .on('tick.b', (n) => trace.add('b$n'));
    d.call('tick', 0);
    copy!.call('tick', 1);
    expect(trace, ['b1']);
  });
  test('exceptions stop listeners and release active storage', () {
    final d = dispatch<int>(['tick']);
    final hits = <int>[];
    d.on('tick.a', (_) => throw StateError('stop')).on('tick.b', hits.add);
    expect(() => d.call('tick', 1), throwsStateError);
    expect(hits, isEmpty);
    d.onRemove('tick.a');
    d.call('tick', 2);
    expect(hits, [2]);
  });
  test('nullable payloads remain typed', () {
    final hits = <int?>[];
    dispatch<int?>(['tick']).on('tick', hits.add).call('tick', null);
    expect(hits, [null]);
  });
}
