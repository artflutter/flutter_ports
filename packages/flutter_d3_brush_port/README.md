# flutter_d3_brush_port

A fully typed native Dart and Flutter port of **d3-brush 3.0.0** (ISC).
No JavaScript runtime. The pure `d3_brush.dart` library has zero Flutter imports.

```dart
import 'package:flutter_d3_brush_port/d3_brush.dart';

void main() {
  final selection = brush()
    ..extent = const BrushExtent(0, 0, 600, 300);
  selection.on('brush.readout', (event) {
    print(event.selection);
  });
  selection.move(const BrushSelection2D(100, 50, 400, 250));
  selection.handlePointerDown(200, 150);
  selection.handlePointerMove(250, 170);
  selection.handlePointerUp();
  selection.clear();
  selection.dispose();
}
```

Use `brushX()` or `brushY()` with `BrushSelection1D`. Pointer movements clamp to
the extent; programmatic moves accept finite ordered coordinates outside it,
matching upstream. Resize with all eight handles, flip across opposite edges,
move selections, or nudge with keyboard deltas. Namespaced start/brush/end
listeners receive immutable snapshots and typed source input. A timed `move` is
a d3-transition of the brush on d3-timer: it starts at the next frame and eases
with `easeCubic`, the default of d3-transition, or the `ease` that it gets.

For Flutter, import `flutter_d3_brush_port.dart`, create a `D3BrushController`,
and wrap your plot in `D3BrushView(controller: controller, child: plot)`.
Until the app sets the behavior's extent (in the child's local logical
pixels), the extent is the laid-out size of the view and follows its resizes,
as upstream defaults to the size of the SVG element. Dispose the
controller after its views detach. `BrushStyle` sets the overlay look; its
default is the look of upstream: a `#777` selection at fill opacity 0.3, a
white outline with crisp edges, and invisible handles. A visible `handle` color
paints the handle regions under the outline. Two equal styles do not repaint.
`D3BrushPainter` and plot painters use `repaint: controller`; readouts can use
`ValueListenableBuilder<BrushSelection?>`. The view supports one active mouse or
touch pointer. During a gesture, Shift, Alt and Space act as upstream, with or
without focus. With focus and no gesture, the arrow keys nudge the selection and
Escape, Delete or Backspace clear it. A mouse down takes focus; a touch takes it
only when no widget has it, so a text field keeps its focus. A pointer that the
brush rejects (its `filter`, `touchable = false`, outside the extent) stays with
the parent gestures, so a parent scroll view still scrolls. `BrushInput.kind`
lets a filter select devices. A mouse shows the cursors of upstream: a
crosshair over the empty extent, a move cursor over the selection and a resize
cursor over each handle; during a gesture, the cursor of its handle, which
follows the flips, and the move cursor while Space is down. A cursor change
rebuilds only the cursor region and repaints only the overlay.

`filterInto(Float64List points, Uint8List mask)` filters interleaved coordinates
without temporary objects. Pointer arithmetic retains scalar state, and the
painter retains its Paint objects. Public immutable snapshots and dispatched
events allocate when observed and compare by value; the package does not
promise a zero-allocation event stream.

Performance measurements and target status are recorded in
[performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_brush_port/doc/performance.md).

See the [interactive demo](https://artflutter.github.io/flutter_ports/d3/beta/?tab=brush).

## Performance

Median ns/operation (filter: ns/point), baseline → optimized. Local 2026-12-01
measurements; see the linked report for method, spread and raw results.

| Runtime | Resize baseline → optimized (ns) | Hit test baseline → optimized (ns) | Filter baseline → optimized (ns/point) |
|---|---:|---:|---:|
| macOS Dart AOT | 9.60 → 6.61 | 7.06 → 7.11 | 2.73 → 1.41 |
| Node dart2js | 10.89 → 7.74 | 3.67 → 3.62 | 2.38 → 1.77 |
| Node dart2wasm | 9.33 → 5.31 | 6.13 → 5.82 | 2.12 → 1.66 |
| macOS Flutter release | 13.59 → 9.30 | 10.54 → 10.90 | 3.76 → 1.95 |
| Pixel 8a Flutter release | 14.98 → 9.05 | 9.11 → 9.20 | 2.94 → 1.64 |
| iPhone Flutter release | 6.60 → 4.78 | 4.91 → 4.89 | 1.71 → 0.94 |
| Chrome desktop js | 11.75 → 8.20 | 3.83 → 3.70 | 2.25 → 2.27 |
| Chrome desktop wasm | 10.65 → 6.68 | 6.63 → 6.30 | 2.71 → 1.52 |
| Firefox desktop js | 157.51 → 43.86 | 27.90 → 27.67 | 15.67 → 7.72 |
| Firefox desktop wasm | 260.42 → 53.99 | 51.40 → 36.54 | 8.10 → 6.54 |
| Safari desktop js | 15.65 → 11.59 | 8.16 → 8.14 | 1.39 → 1.86 |
| Safari desktop wasm | 6.78 → 4.85 | 5.42 → 5.31 | 2.13 → 2.03 |
| Chrome Android js | 24.41 → 18.72 | 14.07 → 13.99 | 4.59 → 3.97 |
| Chrome Android wasm | 13.45 → 7.47 | 9.13 → 9.04 | 3.10 → 1.89 |
| Firefox Android js | 34.39 → 19.88 | 16.82 → 15.96 | 3.18 → 3.02 |
| Firefox Android wasm | 14.00 → 10.45 | 13.13 → 12.46 | 3.94 → 2.54 |

The final 2,400-point demo recorded 0/0 macOS and 0/0 Pixel 8a frames over
the 60/120 Hz build/raster budgets (591 and 596 measured frames).
A separate loaded-host macOS run had one frame over the 120 Hz budget;
all runs are retained in the report. Frame timings are measured coverage,
not a guarantee for every device or OS compositor.

Node.js v24.22.1 arithmetic kernels: resize.pointer 10.63 ns, hitTest 1.47 ns, filter.2400 2.37 ns.
Filtering is per point. These kernels exclude DOM/SVG and dispatch overhead.
