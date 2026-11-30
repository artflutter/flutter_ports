# flutter_d3_dispatch_port

A fully typed, pure Dart port of **d3-dispatch 3.0.1**. Synchronous event channels,
namespaced listeners, safe mutation during callbacks, and isolated copies. **Zero runtime
dependencies**, no Flutter imports, no JavaScript runtime. Works in Dart and Flutter on
native platforms, JavaScript and WebAssembly.

```dart
import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';

final bus = dispatch<({int frame, double progress})>(['tick', 'end']);
bus.on('tick.ui', (event) {
  print('Frame ${event.frame}: ${event.progress}');
});
bus.call('tick', (frame: 1, progress: 0.5));

final isolated = bus.copy()..onRemove('.ui');
isolated.apply('end', (frame: 2, progress: 1.0));
```

| API | Result |
|---|---|
| `dispatch<T>(types)` / `Dispatch<T>(types)` | A new typed dispatcher |
| `on(typename, callback)` | Register/replace listeners; returns this dispatcher |
| `on(typename)` / `on(typename, null)` / `onRemove(typename)` | Remove listeners; returns this dispatcher |
| `onGet(typename)` | First matching `DispatchCallback<T>?` |
| `call(type, event)` / `apply(type, event)` | Synchronously deliver the typed payload; returns void |
| `copy()` | An isolated `Dispatch<T>` with the same callbacks and order |

`DispatchCallback<T>` is `void Function(T event)`. Use a record or class for several fields,
closures for callback context, and `Dispatch<void>` with `call('tick', null)` for a signal
without a payload. Nullable payloads work with e.g. `Dispatch<int?>`.

`on('start.foo end.bar', callback)` registers both typenames. `onRemove('.foo')` removes that
namespace across channels. `tick.` addresses the unnamed listener. Namespace-only setters
with a callback do nothing; namespace-only getters return null. Unlike JavaScript's overloaded
`on`, **reads use `onGet`** so every public API has a static return type.

Construction rejects empty, duplicate, dotted and whitespace-containing type names, as well
as the prototype names rejected upstream. Unknown event types throw `ArgumentError`. A
multi-typename operation validates all types before changing anything. Replacing a listener
moves it to the end of registration order. During dispatch, removing or replacing a pending
listener suppresses its old callback; a newly added callback waits for the next invocation.
Nested dispatch sees the current registration state. Exceptions propagate and stop dispatch.

Both upstream source files and all 36 upstream test cases are tracked: 34 translated cases
and two documented skips for JavaScript-only coercion/type-error behavior. Additional tests
compare 64 seeded Node.js traces and the frozen baseline, plus nested mutation and copy cases.
See [native API decisions](../flutter_d3_port/doc/adr/0029-dispatch-native-forms.md) and
[differences](doc/differences.md).

Try the [interactive event-bus demo](https://artflutter.github.io/flutter_ports/d3/beta/?tab=dispatch).
It includes editable namespaces, subscription toggles, copy isolation and bounded event-flow
animation. The upstream ISC copyright and license are preserved in [LICENSE](LICENSE).

## Performance

Measured baseline and optimized results, methodology, raw data, platform details and demo
frame timings are in [doc/performance.md](doc/performance.md).

<!-- performance-summary -->

Nanoseconds/op; baseline → optimized. Node is the desktop reference.

| Target | call (8 listeners) | Single lookup | Replacement | Copy |
|---|---:|---:|---:|---:|
| Node.js upstream | 67.2 | 73.8 | 215.0 | 110.0 |
| macOS CLI AOT | 59.4 → 55.8 | 313.5 → 22.6 | 642.5 → 109.1 | 360.8 → 115.6 |
| macOS Flutter release | 61.7 → 53.7 | 268.1 → 23.3 | 653.2 → 112.8 | 372.5 → 121.4 |
| iOS Flutter release | 43.4 → 39.4 | 196.7 → 17.0 | 511.1 → 77.6 | 274.7 → 93.2 |
| Android Flutter release | 96.0 → 93.3 | 345.7 → 42.5 | 825.4 → 174.6 | 519.3 → 197.6 |
| Chrome desktop (headless) js | 15.0 → 21.0 | 53.0 → 14.0 | 204.5 → 131.5 | 218.5 → 168.5 |
| Chrome desktop (headless) wasm | 82.0 → 73.5 | 250.5 → 43.5 | 489.0 → 209.5 | 318.5 → 107.5 |
| Firefox desktop (headless) js | 20.0 → 40.0 | 80.0 → 25.0 | 360.0 → 185.0 | 335.0 → 275.0 |
| Firefox desktop (headless) wasm | 195.0 → 180.0 | 405.0 → 80.0 | 895.0 → 385.0 | 565.0 → 220.0 |
| Safari desktop js | 10.0 → 20.0 | 125.0 → 20.0 | 320.0 → 135.0 | 355.0 → 140.0 |
| Safari desktop wasm | 105.0 → 95.0 | 315.0 → 65.0 | 630.0 → 335.0 | 415.0 → 155.0 |
| Chrome Android js | 498.0 → 46.0 | 1570.5 → 38.0 | 478.0 → 270.0 | 468.0 → 386.5 |
| Chrome Android wasm | 145.5 → 134.5 | 449.0 → 83.5 | 898.0 → 352.5 | 590.0 → 184.5 |
| Firefox Android js | 55.0 → 95.0 | 175.0 → 65.0 | 790.0 → 360.0 | 765.0 → 610.0 |
| Firefox Android wasm | 350.0 → 330.0 | 850.0 → 150.0 | 1765.0 → 730.0 | 1125.0 → 410.0 |

Demo release profile: macOS **1.43 ms p95 total**,
**2.82 ms maximum** after warmup. Pixel 8a records
**9.41 ms p95 total** and **1 build/raster frame(s) over 8 ms**;
zero drops on mobile are not established. Widget tests confirm zero static-control rebuilds
and no static-canvas invalidation during pulse frames. See the report for scope and raw data.
