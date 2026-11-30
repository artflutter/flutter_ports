# D3 ADR 0029: Native forms of d3-dispatch

- Status: accepted (2026-11-30): its code and the tests of section Tests pass.
- Date: 2026-11-30
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md)

## Context

d3-dispatch 3.0.1 exposes named synchronous event channels and namespaced listeners.
JavaScript combines getters and setters with different return types in `on`, and passes
an arbitrary `this` and variable argument list to listeners. Those forms defeat native Dart
static typing. The standalone package must have no runtime dependencies or Flutter imports.

## Decision

1. `dispatch<T>(Iterable<String> types)` and `Dispatch<T>(Iterable<String> types)` create
   a `Dispatch<T>`. `DispatchCallback<T>` is `void Function(T event)`. `call(String type,
   T event)` and `apply(String type, T event)` return void. Both pass the identical payload.
   Use a record or class for multiple fields, closures for context, and `Dispatch<void>`
   with null for payload-free signals. No `dynamic`, generic-erasing `Object?`, JS context,
   argument-array emulation or JS runtime is exposed.
2. `on(String typename, [DispatchCallback<T>? callback])` always returns `Dispatch<T>`.
   Null or omission removes. `onGet(String typename)` returns `DispatchCallback<T>?`;
   `onRemove(String typename)` returns `Dispatch<T>`. This split keeps every return type
   static and supports fluent setters. Callback validity and string input types are checked
   by Dart's type system. The two JS-only upstream cases are documented divergence skips.
3. Construction rejects empty, duplicate, dotted and whitespace-containing types, and the
   Object prototype names rejected by upstream's `t in {}`. Errors are `ArgumentError`
   with `illegal type: ...` or `unknown type: ...`. Method names such as `on` are valid.
4. Typenames split on ECMAScript whitespace, and only the first dot separates type from
   namespace. `start.foo end.bar` sets both, `.one` removes across channels, `tick.` means
   the unnamed listener. Namespace-only setters do nothing; getters return null. An empty
   or whitespace-only string removes the unnamed listeners when used as a setter. All
   types are validated before any mutation or getter result. Replacement moves to the end.
5. Invocation captures the current listener array and its length. Removing/replacing a
   pending listener writes a tombstone into that active snapshot and copies the current
   array before changing it further. Newly appended listeners are beyond the captured length.
   Nested calls see current listeners. Later mutations of a detached newer snapshot do not
   retroactively change older snapshots, exactly as upstream. Exceptions propagate and stop
   the invocation; a finally block releases the active count.
6. Non-dispatch mutations edit compact arrays in place. Calls allocate no list, iterator,
   closure or argument array. Single typenames without dot or whitespace use direct lookup
   without RegExp, split, records or temporary lists. Append can reuse an active array safely
   because lengths are captured; this is required for upstream nested-removal semantics.
7. `copy() -> Dispatch<T>` eagerly copies the map and per-type arrays, sharing immutable
   listener records and callback identities. Changes in either copy stay isolated, including
   copies created from a callback. No shared mutable listener state crosses copies.
8. Both upstream source files keep their mapped paths. The public pure library exports all
   source files; `flutter_d3_dispatch_port.dart` re-exports it. The D3 bundle re-exports it.

## Tests

All 36 upstream names stay in order: 34 translated cases and two documented JS-only skips.
Seeded Node.js traces cover multi-typenames, reads, replacements, removals, dispatch and copy.
The same workloads compare the measured pre-optimization implementation with the optimized
one. Additional tests pin nested mutation generations, Unicode whitespace, atomic validation,
exception recovery, nullable payloads and copy during dispatch. VM, faster Flutter testing,
Chrome JavaScript and Wasm run the tests. Performance measurements live in the module's
`doc/performance.md`; the demo tests assert no static-control rebuilds during bursts.
