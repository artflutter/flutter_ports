// Ported from d3-dispatch v3.0.1 test/dispatch-test.js (ISC, Mike Bostock).
// Keep upstream case names and explicit mutation steps readable.
// ignore_for_file: cascade_invocations, lines_longer_than_80_chars
// DIVERGES(d3-dispatch): adapt-dispatch-typed-api, native payloads and getters.

import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:test/test.dart';

void main() {
  test(
    'dispatch(type…) returns a dispatch object with the specified types',
    () {
      expect(dispatch<int>(['foo', 'bar']), isA<Dispatch<int>>());
    },
  );
  test('dispatch(type…) does not throw an error if a specified type name collides with a dispatch method', () {
    expect(dispatch<void>(['on']), isA<Dispatch<void>>());
  });
  test(
    'dispatch(type…) throws an error if a specified type name is illegal',
    () {
      for (final type in [
        '__proto__',
        'hasOwnProperty',
        '',
        'foo.bar',
        'foo bar',
        'foo\tbar',
      ]) {
        expect(() => dispatch<int>([type]), throwsArgumentError);
      }
    },
  );
  test(
    'dispatch(type…) throws an error if a specified type name is a duplicate',
    () {
      expect(() => dispatch<int>(['foo', 'foo']), throwsArgumentError);
    },
  );
  test('dispatch(type).call(type, object, arguments…) invokes callbacks of the specified type', () {
    var foo = 0;
    var bar = 0;
    final d = dispatch<void>(['foo', 'bar'])
        .on('foo', (_) {
          foo++;
        })
        .on('bar', (_) {
          bar++;
        });
    d.call('foo', null);
    expect((foo, bar), (1, 0));
    d.call('foo', null);
    d.call('bar', null);
    expect((foo, bar), (2, 1));
  });
  test('dispatch(type).call(type, object, arguments…) invokes callbacks with specified arguments and context', () {
    final results = <(String, int, String)>[];
    final d = dispatch<(String, int, String)>(['foo']).on('foo', results.add);
    d.call('foo', ('bar', 42, 'baz'));
    expect(results, [('bar', 42, 'baz')]);
  });
  test('dispatch(type).call(type, object, arguments…) invokes callbacks in the order they were added', () {
    final results = <String>[];
    final d = dispatch<void>(['foo']);
    d.on('foo.a', (_) => results.add('A'));
    d.on('foo.b', (_) => results.add('B'));
    d.call('foo', null);
    d.on('foo.c', (_) => results.add('C'));
    d.on('foo.a', (_) => results.add('A'));
    d.call('foo', null);
    expect(results, ['A', 'B', 'B', 'C', 'A']);
  });
  test('dispatch(type).call(type, object, arguments…) returns undefined', () {
    final d = dispatch<void>(['foo']);
    final call = d.call;
    call('foo', null);
  });
  test('dispatch(type).apply(type, object, arguments) invokes callbacks of the specified type', () {
    var foo = 0;
    var bar = 0;
    final d = dispatch<void>(['foo', 'bar'])
        .on('foo', (_) {
          foo++;
        })
        .on('bar', (_) {
          bar++;
        });
    d.apply('foo', null);
    expect((foo, bar), (1, 0));
    d.apply('foo', null);
    d.apply('bar', null);
    expect((foo, bar), (2, 1));
  });
  test('dispatch(type).apply(type, object, arguments) invokes callbacks with specified arguments and context', () {
    final results = <(String, int, String)>[];
    final d = dispatch<(String, int, String)>(['foo']).on('foo', results.add);
    d.apply('foo', ('bar', 42, 'baz'));
    expect(results, [('bar', 42, 'baz')]);
  });
  test('dispatch(type).apply(type, object, arguments) invokes callbacks in the order they were added', () {
    final results = <String>[];
    final d = dispatch<void>(['foo']);
    d.on('foo.a', (_) => results.add('A'));
    d.on('foo.b', (_) => results.add('B'));
    d.apply('foo', null);
    d.on('foo.c', (_) => results.add('C'));
    d.on('foo.a', (_) => results.add('A'));
    d.apply('foo', null);
    expect(results, ['A', 'B', 'B', 'C', 'A']);
  });
  test('dispatch(type).apply(type, object, arguments) returns undefined', () {
    final d = dispatch<void>(['foo']);
    final apply = d.apply;
    apply('foo', null);
  });
  test('dispatch(type).on(type, f) returns the dispatch object', () {
    final d = dispatch<int>(['foo']);
    expect(d.on('foo', (_) {}), same(d));
  });
  test(
    'dispatch(type).on(type, f) replaces an existing callback, if present',
    () {
      var foo = 0;
      var bar = 0;
      final d = dispatch<void>(['foo', 'bar']).on('foo', (_) {
        foo++;
      });
      d.call('foo', null);
      expect((foo, bar), (1, 0));
      d.on('foo', (_) {
        bar++;
      });
      d.call('foo', null);
      expect((foo, bar), (1, 1));
    },
  );
  test('dispatch(type).on(type, f) replacing an existing callback with itself has no effect', () {
    var count = 0;
    void f(void _) {
      count++;
    }

    final d = dispatch<void>(['foo']).on('foo', f);
    d.call('foo', null);
    d.on('foo', f).on('foo', f).on('foo', f);
    d.call('foo', null);
    expect(count, 2);
  });
  test(
    'dispatch(type).on(type., …) is equivalent to dispatch(type).on(type, …)',
    () {
      var count = 0;
      void f(void _) {
        count++;
      }

      final d = dispatch<void>(['foo']);
      expect(d.on('foo.', f), same(d));
      expect(d.onGet('foo.'), same(f));
      expect(d.onGet('foo'), same(f));
      d.call('foo', null);
      expect(count, 1);
      d.on('.', null);
      expect(d.onGet('foo'), isNull);
      d.call('foo', null);
      expect(count, 1);
    },
  );
  test(
    'dispatch(type).on(type, null) removes an existing callback, if present',
    () {
      var count = 0;
      final d = dispatch<void>(['foo', 'bar']).on('foo', (_) {
        count++;
      });
      d.call('foo', null);
      d.on('foo', null);
      d.call('foo', null);
      expect(count, 1);
    },
  );
  test('dispatch(type).on(type, null) does not remove a shared callback', () {
    var count = 0;
    void f(void _) {
      count++;
    }

    final d = dispatch<void>(['foo', 'bar']).on('foo', f).on('bar', f);
    d.call('foo', null);
    d.call('bar', null);
    expect(count, 2);
    d.on('foo', null);
    d.call('bar', null);
    expect(count, 3);
  });
  test(
    'dispatch(type).on(type, null) removing a missing callback has no effect',
    () {
      var count = 0;
      final d = dispatch<void>(['foo']);
      d
          .on('foo.a', null)
          .on('foo', (_) {
            count++;
          })
          .on('foo', null)
          .on('foo', null);
      d.call('foo', null);
      expect(count, 0);
    },
  );
  test('dispatch(type).on(type, null) during a callback does not invoke the old callback', () {
    final hits = <String>[];
    final d = dispatch<void>(['foo']);
    d
        .on('foo.A', (_) {
          hits.add('A');
          d.on('foo.B', null);
        })
        .on('foo.B', (_) => hits.add('B'));
    d.call('foo', null);
    expect(hits, ['A']);
  });
  test('dispatch(type).on(type, f) during a callback does not invoke the old or the new callback', () {
    final hits = <String>[];
    final d = dispatch<void>(['foo']);
    d
        .on('foo.A', (_) {
          hits.add('A');
          d.on('foo.B', (_) => hits.add('C'));
        })
        .on('foo.B', (_) => hits.add('B'));
    d.call('foo', null);
    expect(hits, ['A']);
  });
  test('dispatch(type).on(type, f) during a callback does not invoke the new callback', () {
    final hits = <String>[];
    final d = dispatch<void>(['foo']);
    d.on('foo.A', (_) {
      hits.add('A');
      d.on('foo.B', (_) => hits.add('B'));
    });
    d.call('foo', null);
    expect(hits, ['A']);
  });
  test('dispatch(type).on(type, f) coerces type to a string', () {
    //   const f = function() {};
    //   const g = function() {};
    //   const d = dispatch(null, undefined).on(null, f).on(undefined, g);
    //   assert.strictEqual(d.on(null), f);
    //   assert.strictEqual(d.on(undefined), g);
  }, skip: 'diverges: adapt-dispatch-typed-api');
  test(
    'dispatch("foo", "bar").on("foo bar", f) adds a callback for both types',
    () {
      var count = 0;
      void f(void _) {
        count++;
      }

      final d = dispatch<void>(['foo', 'bar']).on('foo bar', f);
      expect(d.onGet('foo'), same(f));
      expect(d.onGet('bar'), same(f));
      d.call('foo', null);
      d.call('bar', null);
      expect(count, 2);
    },
  );
  test('dispatch("foo").on("foo.one foo.two", f) adds a callback for both typenames', () {
    var count = 0;
    void f(void _) {
      count++;
    }

    final d = dispatch<void>(['foo']).on('foo.one foo.two', f);
    expect(d.onGet('foo.one'), same(f));
    expect(d.onGet('foo.two'), same(f));
    d.call('foo', null);
    expect(count, 2);
  });
  test(
    'dispatch("foo", "bar").on("foo bar") returns the callback for either type',
    () {
      void f(int _) {}
      final d = dispatch<int>(['foo', 'bar']).on('foo', f);
      expect(d.onGet('foo bar'), same(f));
      expect(d.onGet('bar foo'), same(f));
      d.on('foo', null).on('bar', f);
      expect(d.onGet('foo bar'), same(f));
      expect(d.onGet('bar foo'), same(f));
    },
  );
  test('dispatch("foo").on("foo.one foo.two") returns the callback for either typename', () {
    void f(int _) {}
    final d = dispatch<int>(['foo']).on('foo.one', f);
    for (final t in [
      'foo.one foo.two',
      'foo.two foo.one',
      'foo foo.one',
      'foo.one foo',
    ]) {
      expect(d.onGet(t), same(f));
    }
    d.on('foo.one', null).on('foo.two', f);
    for (final t in [
      'foo.one foo.two',
      'foo.two foo.one',
      'foo foo.two',
      'foo.two foo',
    ]) {
      expect(d.onGet(t), same(f));
    }
  });
  test('dispatch("foo").on(".one .two", null) removes the callback for either typename', () {
    final d = dispatch<int>(['foo'])
        .on('foo.one', (_) {})
        .on('foo.two', (_) {});
    d.on('foo.one foo.two', null);
    expect(d.onGet('foo.one'), isNull);
    expect(d.onGet('foo.two'), isNull);
  });
  test('dispatch(type).on(type, f) throws an error if f is not a function', () {
    //   assert.throws(() => { dispatch("foo").on("foo", 42); });
  }, skip: 'diverges: adapt-dispatch-typed-api');
  test('dispatch(…).on(type, f) throws an error if the type is unknown', () {
    final d = dispatch<int>(['foo']);
    for (final t in ['bar', '__proto__']) {
      expect(() => d.on(t, (_) {}), throwsArgumentError);
    }
  });
  test('dispatch(…).on(type) throws an error if the type is unknown', () {
    final d = dispatch<int>(['foo']);
    for (final t in ['bar', '__proto__']) {
      expect(() => d.onGet(t), throwsArgumentError);
    }
  });
  test('dispatch(type).on(type) returns the expected callback', () {
    void a(int _) {}
    void b(int _) {}
    void c(int _) {}
    final d = dispatch<int>(['foo']).on('foo.a', a).on('foo.b', b).on('foo', c);
    expect(d.onGet('foo.a'), same(a));
    expect(d.onGet('foo.b'), same(b));
    expect(d.onGet('foo'), same(c));
  });
  test(
    'dispatch(type).on(.name) returns undefined when retrieving a callback',
    () {
      expect(dispatch<int>(['foo']).on('foo.a', (_) {}).onGet('.a'), isNull);
    },
  );
  test('dispatch(type).on(.name, null) removes all callbacks with the specified name', () {
    final hits = <String>[];
    final d = dispatch<void>(['foo', 'bar'])
        .on('foo.a', (_) => hits.add('a'))
        .on('bar.a', (_) => hits.add('b'))
        .on('foo', (_) => hits.add('c'))
        .on('.a', null);
    d.call('foo', null);
    d.call('bar', null);
    expect(hits, ['c']);
  });
  test('dispatch(type).on(.name, f) has no effect', () {
    final hits = <String>[];
    final d = dispatch<void>(['foo', 'bar'])
        .on('.a', (_) => hits.add('a'))
        .on('foo.a', (_) => hits.add('b'))
        .on('bar', (_) => hits.add('b'));
    d.call('foo', null);
    d.call('bar', null);
    expect(hits, ['b', 'b']);
    expect(d.onGet('.a'), isNull);
  });
  test('dispatch(type…).copy() returns an isolated copy', () {
    void foo(int _) {}
    void bar(int _) {}
    final d0 = dispatch<int>(['foo', 'bar']).on('foo', foo).on('bar', bar);
    final d1 = d0.copy();
    expect(d1.onGet('foo'), same(foo));
    expect(d1.onGet('bar'), same(bar));
    expect(d1.on('bar', null), same(d1));
    expect(d1.onGet('bar'), isNull);
    expect(d0.onGet('bar'), same(bar));
    d0.on('foo', null);
    expect(d0.onGet('foo'), isNull);
    expect(d1.onGet('foo'), same(foo));
  });
}
