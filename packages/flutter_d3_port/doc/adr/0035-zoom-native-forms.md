# D3 ADR 0035: Native forms of d3-zoom

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0027](0027-scale-native-forms.md)

## Context

`d3-zoom` 3.0.0 combines pure 2D affine transform math (`ZoomTransform`, `zoomIdentity`, extent clamping, and scale rescaling) with browser DOM event listeners (`wheel`, `mousedown`, `touch*`, `dblclick`), `d3-selection`, and `d3-transition`. Dart and Flutter have no DOM and forbid `dynamic` or JS-runtime escape hatches. A native port must separate pure, statically typed 2D zoom math, programmatic transitions, and event dispatch (`lib/d3_zoom.dart`) from Flutter `Matrix4`, `ChangeNotifier`, and multi-modal gesture integration (`lib/flutter_d3_zoom_port.dart`).

## Decision

1. **Pure Dart layer (`lib/d3_zoom.dart`):** Imports zero Flutter libraries and compiles on VM, AOT, dart2js, and dart2wasm. Dependencies are `flutter_d3_dispatch_port`, `flutter_d3_interpolate_port`, `flutter_d3_scale_port`, and `flutter_d3_timer_port`.
2. **Immutable `ZoomTransform`:** `final class const ZoomTransform(final double k, final double x, final double y)` with `const zoomIdentity = ZoomTransform(1, 0, 0)`, value `==`/`hashCode`, JS-compatible `toString()` (`translate(x,y) scale(k)` without `.0` on whole integers), `scale(double)`, `translate(double, double)`, `apply((double, double))`, `applyX(double)`, `applyY(double)`, `invert((double, double))`, `invertX(double)`, `invertY(double)`, and zero-allocation batch `applyInto(Float64List src, Float64List dst)` / `invertInto(Float64List src, Float64List dst)`.
3. **Typed scale rescaling:** `rescaleX<D, S extends ContinuousScale<D, num>>(S x)` and `rescaleY<D, S extends ContinuousScale<D, num>>(S y)` preserve the concrete `flutter_d3_scale_port` type (`ScaleLinear`, `ScaleLog`, `ScalePow`, `ScaleSymlog`, `ScaleTime`) with zero `dynamic`. Zero-copy `rescaleXInto`/`rescaleYInto` update an existing target scale in place for frame-rate painting.
4. **Typed events and dispatch:** `enum ZoomEventType { start, zoom, end }`, immutable `ZoomEvent(type, transform:, target:, sourceEvent:, dispatch:)`, and `Dispatch<ZoomEvent>` (`'start'`, `'zoom'`, `'end'`) exposed via `on` / `onGet` / `onRemove`.
5. **DOM-free `ZoomBehavior` (aliased `ZoomController`) and `ZoomTarget`:** Uses typed records `ZoomPoint = (double x, double y)`, `ZoomExtent = ((double x0, double y0), (double x1, double y1))`, and `ZoomScaleExtent = (double k0, double k1)`. Exposes `extent`, `extentAccessor`, `scaleExtent`, `translateExtent`, `constrain`, `wheelDelta`, `filter`, `duration`, `interpolate`, `clickDistance`, `tapDistance`, `wheelDelay`, `touchDelay`, programmatic `transform`, `scaleTo`, `scaleBy`, `translateBy`, `translateTo`, `interrupt`, and input handlers `handleWheel`, `handlePointerStart`/`Move`/`End`/`Cancel`, `handleScalePanStart`/`Update`/`End`, and `handleDoubleTap`. `zoomTransform(ZoomTarget?)` walks optional parent links matching upstream ancestor lookup.
6. **Smooth transitions via `d3-interpolate` + `d3-timer`:** Animated calls (`animate: true`, or `handleDoubleTap` with `duration > 0`) drive `interpolateZoom` (van Wijk & Nuij) through `d3-timer` (`timer` / `timeout`), easing with cubic-in-out and snapping to the exact target on completion. Wheel-idle endings use `d3-timer`'s `timeout`.
7. **Faster forms:** Unboxed double fields for scale/translate extents and active pointer slots (`_p0*`, `_p1*`), inlined affine and `defaultZoomConstrain` fast paths with zero intermediate allocations on gestures, batch `Float64List` transforms with hoisted `1 / k`, and `prefer-inline` pragmas. Figures: `packages/flutter_d3_zoom_port/doc/performance.md`.
8. **Flutter layer (`lib/flutter_d3_zoom_port.dart`):** Exports `d3_zoom.dart`, `ZoomTransformMatrix` (`toMatrix4()`, `writeToMatrix4(Matrix4)`), `D3ZoomController extends ChangeNotifier implements ValueListenable<ZoomTransform>, ZoomTarget`, and `D3ZoomView` supporting mouse wheel (via `PointerSignalResolver` so parent scroll views stay still), trackpad pinch/pan, drag pan, two-finger touch pinch/pan, and double-tap zoom without widget rebuilds during gestures.

## Rejected

- Emulating DOM nodes, `d3-selection`, and `d3-transition` inside `d3-zoom`: brings DOM coupling and dynamic dispatch with no benefit to Dart or Flutter apps.
- Storing `ZoomTransform` as mutable fields: breaks value equality, snapshot safety in listeners, and `ValueListenable<ZoomTransform>` change detection.
- Driving `D3ZoomView` child painting via `setState`: forces widget tree rebuilds every frame during wheel, pinch, drag, and `interpolateZoom` flights.

## Consequences

- Upstream DOM/selection/datum tests adapt to `ZoomBehavior`, `ZoomNode` ancestor targets, and typed event callbacks while preserving all 25 upstream test cases.
- Animated zoom flights and wheel-idle timeouts automatically respect `setTimerClock` from `flutter_d3_timer_port`, enabling deterministic tests and Flutter vsync clocks.
- `ZoomTransform` stays pure Dart while Flutter apps convert to `Matrix4` with one call.

## Tests

- `packages/flutter_d3_zoom_port/test/transform_test.dart`
- `packages/flutter_d3_zoom_port/test/zoom_test.dart`
- `packages/flutter_d3_zoom_port/test/zoom_events_test.dart`
- `packages/flutter_d3_zoom_port/test/zoom_callback_test.dart`
- `packages/flutter_d3_zoom_port/test/upstream_test.dart`
- `packages/flutter_d3_zoom_port/test/port/reference_test.dart`
- `packages/flutter_d3_zoom_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_zoom_port/test/port/flutter_zoom_test.dart`
- `apps/d3_demo/test/zoom_page_test.dart`
