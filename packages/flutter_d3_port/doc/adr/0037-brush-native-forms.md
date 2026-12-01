# D3 ADR 0037: Native forms of d3-brush

- Status: accepted (2026-12-01): native and Flutter tests pass on VM, JS and Wasm.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0035](0035-zoom-native-forms.md)

## Context

d3-brush 3.0.0 stores rectangular selections on SVG nodes and routes mouse,
touch and keyboard inputs through DOM listeners. Dart consumers need selection
math without a browser or Flutter engine. Flutter consumers need direct Canvas
painting and native input with no page rebuild during movement.

## Decision

1. `flutter_d3_brush_port` is a standalone ISC package. `d3_brush.dart` imports
   no Flutter library, including transitively. It depends on dispatch, interpolate
   and timer ports; the Flutter entry adds widgets without changing the core.
2. `BrushMode { xy, x, y }` determines selection dimensions. `BrushExtent` is a
   const immutable rectangle. A sealed `BrushSelection` has immutable final
   `BrushSelection2D` and `BrushSelection1D` forms. Invalid dimensions, nonfinite
   coordinates and reversed programmatic bounds throw before mutation.
3. `brush`, `brushX` and `brushY` create a `BrushBehavior`, also named
   `BrushController`. One controller owns one selection. Its extent is explicit;
   SVG dimensions, selection groups, datum and ancestor lookup have no surrogate.
4. `hitTest` returns `BrushHandle`, prioritizing corners and edges over the
   interior and creation overlay. The eight-handle state machine supports
   translation, extent clamping, crossing the opposite edge, Alt center resize,
   Shift axis locking, Meta replacement and Space translation. Native hosts call
   pointer down/move/up/cancel and modifier methods. Arrow-key nudges are native
   additions. Each view owns one active pointer; additional pointers are ignored.
5. `BrushEventType` and `Dispatch<BrushEvent>` provide namespaced start/brush/end
   events. `BrushInput` carries typed source metadata. `BrushEvent.mode` is the
   dimensional mode; `gestureMode` carries upstream drag/handle/center/space.
   Retained events and selections are snapshots. Programmatic moves preserve
   upstream unclamped coordinates and clear emits a complete lifecycle. Positive
   durations use number interpolation and the configurable d3-timer clock.
6. Geometry lives in scalar double fields. Pointer arithmetic and hit testing
   create no intermediate selection objects. Snapshot reads and event delivery
   allocate immutable values intentionally. `filterInto` scans interleaved
   `Float64List` coordinates into caller-owned masks without allocations.
7. `D3BrushController` extends ChangeNotifier and implements
   `ValueListenable<BrushSelection?>`. `D3BrushView` translates native input;
   `D3BrushPainter` draws from retained Paint and Float32List buffers.
   `BrushStyle` configures appearance. The demo isolates both plots in repaint
   boundaries and scopes selection readouts to a ValueListenableBuilder.
8. Performance measurements belong in the package's `doc/performance.md`.
   Benchmarks distinguish extracted JavaScript math from SVG work and identify
   every runtime, build mode and unavailable target.

## Rejected

- DOM/SVG emulation: adds a runtime incompatible with native typed APIs.
- Mutating selection objects held by listeners: invalidates event snapshots.
- Page-wide setState during movement: rebuilds unrelated controls per input.

## Consequences

- All five upstream source files retain their mapped Dart paths.
- The export test is ported; native interaction tests supplement it.
- Touch ownership differs from upstream simultaneous two-touch resizing.
- A literal zero-allocation event stream is incompatible with immutable retained
  event snapshots; the arithmetic and painting hot paths avoid temporary objects.

## Tests

- `flutter_d3_brush_port/test/export_test.dart`
- `flutter_d3_brush_port/test/port/brush_test.dart`
- `flutter_d3_brush_port/test/port/reference_test.dart`
- `flutter_d3_brush_port/test/port/faster_forms_test.dart`
- `flutter_d3_brush_port/test/port/animation_test.dart`
- `flutter_d3_brush_port/test/port/flutter_brush_test.dart`
- `apps/d3_demo/test/brush_page_test.dart`
