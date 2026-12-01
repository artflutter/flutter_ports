# flutter_d3_drag_port

Native Dart and Flutter port of **d3-drag 3.0.0**, with fully typed subjects,
concurrent pointer tracking and isolated `Dispatch<DragEvent<T>>` events.
ISC licensed; no JavaScript runtime.

```dart
import 'package:flutter_d3_drag_port/d3_drag.dart';

final behavior = drag<DragSubject>(
  subjectPosition: (subject) => (subject.x, subject.y),
  subject: (event, datum) => datum ?? DragSubject(event.x, event.y),
)
  ..clickDistance = 5
  ..on('start', (event) {
    event.on('drag.gesture', (move) {
      // Store move.x / move.y in your model; move.dx / move.dy are deltas.
    });
  });

behavior.handlePointerDown(identifier: 1, x: 10, y: 20);
behavior.handlePointerMove(identifier: 1, x: 15, y: 25);
final suppressClick = behavior.handlePointerUp(identifier: 1, x: 15, y: 25);
```

`d3_drag.dart` is entirely pure Dart. Subjects can be any native type; provide
their position accessor. The default subject resolver uses the supplied datum.
`container` maps host coordinates, captured separately for each gesture. The
default filter rejects Control and non-primary buttons. Events retain the
initial grab offset, stable pointer identifier, active count and source event.

`clickDistance` suppresses the associated click **after** crossing a strictly
greater squared-distance threshold. It never delays start or drag events.
Returning to the initial position does not undo suppression. Cancellation emits
end at the last position and never clicks. Behavior listeners affect future
gestures; `event.on` modifies only the current gesture's listener copy.

For Flutter, import `flutter_d3_drag_port.dart`, wrap the behavior with
`D3DragController<T>`, and use `D3DragGestureDetector<T>(controller:, child:)`.
Accepted subjects claim the gesture arena immediately; rejected hits allow
ancestor scrolling. Use `CustomPainter(repaint: controller)` in a
`RepaintBoundary` and a narrow `ValueListenableBuilder` for status. The optional
`onClick` callback respects click suppression. Remove the detector before
disposing its controller; the behavior itself remains caller-owned.

The [interactive demo](https://artflutter.github.io/flutter_ports/d3/)
includes draggable Bézier control points, multi-touch, threshold rings, grid
snapping and movement vectors. Select the **Drag** tab (`?tab=drag`).

## Performance

Measured ns/op, **baseline → optimized** (lower is better):

| Target | 1 pointer, 1 listener | 2 pointers, 1 listener | Full lifecycle |
|---|---:|---:|---:|
| Node.js upstream | 5553.59 | 3463.40 | 12173.50 |
| macOS CLI AOT | 81.31 → 69.65 | 84.89 → 57.13 | 595.65 → 500.35 |
| dart2js in Node | 42.45 → 44.40 | 95.56 → 30.76 | 554.59 → 368.60 |
| dart2wasm in Node | 119.25 → 62.45 | 83.78 → 103.17 | 706.96 → 493.99 |
| macos Flutter release | 48.57 → 35.88 | 52.63 → 46.83 | 387.64 → 329.07 |
| ios Flutter release | 23.03 → 22.86 | 24.25 → 25.16 | 203.27 → 186.65 |
| android Flutter release | 66.37 → 54.68 | 61.62 → 58.69 | 411.88 → 368.05 |
| chrome-desktop js | 24.50 → 23.09 | 25.72 → 29.19 | 428.67 → 391.79 |
| chrome-desktop wasm | 63.14 → 47.78 | 60.75 → 51.70 | 341.65 → 265.07 |
| firefox-desktop js | 121.46 → 71.36 | 72.13 → 74.07 | 928.22 → 1859.00 |
| firefox-desktop wasm | 131.46 → 244.14 | 170.33 → 146.07 | 1155.37 → 879.55 |
| safari-desktop js | 30.93 → 20.52 | 30.46 → 22.19 | 486.11 → 434.03 |
| safari-desktop wasm | 56.41 → 55.21 | 61.04 → 63.41 | 394.57 → 337.58 |
| chrome-android js | 51.85 → 51.22 | 51.78 → 57.28 | 792.41 → 743.01 |
| chrome-android wasm | 71.21 → 66.84 | 71.28 → 77.10 | 435.89 → 367.30 |
| firefox-android js | 97.66 → 83.71 | 95.86 → 94.13 | 1183.71 → 1126.13 |
| firefox-android wasm | 130.21 → 110.26 | 129.13 → 121.12 | 834.92 → 723.38 |

Full upstream comparisons, methodology, regressions and exact runtime versions:
[doc/performance.md](doc/performance.md). Desktop timings came from a shared
workstation; small differences are noise-sensitive. The first-pointer slot
avoids map churn, and default-mapper updates use scalar doubles. Immutable
event snapshots still allocate.

## Validation

All six source modules and the upstream export test are ported. Native lifecycle,
filter, offset, multi-pointer, namespace, cancellation, reentrancy, Node.js
reference, frozen-baseline twin and Flutter widget tests are included.

[Architecture](../flutter_d3_port/doc/adr/0038-drag-native-forms.md) ·
[Differences](doc/differences.md)
