# Changelog

## Unreleased

API changes, all additive:

- `BrushBehavior({BrushExtent? extent})`: the extent is optional. Until an app
  sets `extent`, it is the default extent, `(0, 0, 1, 1)` and then the size
  that a host gives to the new `handleResize(width, height)`.
- `BrushBehavior.gestureMode`: the upstream `mode` of the active gesture.
- `BrushBehavior.touchable` (default true), the upstream `brush.touchable`: when
  false, a touch input starts no gesture.
- `BrushBehavior.hasListeners`, `addChangeListener` and `removeChangeListener`:
  a host repaints from a change listener without a `BrushEvent`.
- `BrushBehavior.handleModifiers` takes an optional `sourceEvent`, and
  `BrushBehavior.move` an optional `ease` (default `easeCubic`).
- `BrushPointerKind` and `BrushInput.kind`, the device of an input.
- `BrushStyle.crispEdges` (default true).
- `==`, `hashCode` and `toString` on `BrushStyle`, `BrushExtent`,
  `BrushSelection2D`, `BrushSelection1D`, `BrushInput` and `BrushEvent`.
- New dependency: `flutter_d3_ease_port` ^0.1.0.

Behavior changes:

- A timed `move` is a d3-transition of the brush: it emits nothing at the call,
  starts at the next d3-timer frame with the selection of that time, eases with
  `easeCubic` (it was linear), and shares one start and end lifecycle with the
  gestures and the other moves, as the `Emitter` of brush.js.
- `handleModifiers` is a report of the keys that are down: each changed key
  acts as one keydown or keyup of brush.js (Alt about the center, Space to
  translate, Shift to lock an axis), with no jump of the anchors.
  `keyModifiers` is read at the start of a gesture.
- The drag clamp is the upstream `max(lo, min(hi, dx))`: a selection larger
  than the extent follows the pointer, in a drag and in `nudge`. Shift locks an
  axis at the first move, also one with no change.
- `hitTest` hits the rects that brush.js draws: the handles reach
  `handleSize / 2` past the selection edges, also outside the extent; a rect
  of zero width or height has no hit.
- Gestures stay whole under listeners: an end listener can begin the next
  gesture, and a step after a listener clears the selection compares with the
  selection at the start of the step, as brush.js does.
- An event type with no listener builds no event, and the listener names
  follow the typename rules of `Dispatch`.
- `BrushInput.button` is the DOM button number (0 primary, 1 middle,
  2 secondary, 3 back, 4 forward); it was 0 or 1.
- `D3BrushView` claims the gesture arena only for a pointer that the brush
  accepts, so a parent scroll view scrolls and a parent secondary tap fires.
- `D3BrushView` keys: during a gesture only Shift, Alt and Space act, read from
  `HardwareKeyboard` with or without focus; with focus and no gesture, the
  arrow keys nudge and Escape, Delete and Backspace clear; with no selection,
  the keys pass on. A mouse down takes focus; another pointer takes it only
  when no widget has it.
- `D3BrushView` ends only its own gesture when it is removed or gets another
  controller.
- `D3BrushView` shows the upstream mouse cursors, and its laid-out size is the
  default extent.
- `D3BrushController` is a change listener of its behavior: it no longer
  registers `start.flutter`, `brush.flutter` and `end.flutter` listeners.
- The default `BrushStyle` is the upstream look: a `#777` fill at opacity 0.3,
  a white outline with crisp edges and invisible handles (the handles were
  opaque `#777` bars, and the fill opacity 0.2). A visible `handle` color paints
  the union of the handle rects under the outline. `borderWidth: 0` draws no
  outline, and a selection of zero width or height draws nothing.
- `filterInto` runs one loop for each brush mode, with the same results.
- `D3BrushController.move` takes `ease` as `BrushBehavior.move` does;
  `D3BrushView` takes the keys of a gesture by the `keyModifiers` of its start
  (the new `BrushBehavior.gestureKeyModifiers`) and lets its pointer go when
  the app ends its gesture (the new `BrushBehavior.gestureId`).
- `D3BrushView` hit-tests its child and its cursor region with no offset
  transform and adds the accepted pointer to the gesture arena from its own
  listener, with no `RawGestureDetector`: a mouse move through the view costs
  no more than before the cursors.

## 0.1.0

- Native typed d3-brush 3.0.0 with pure Dart selection and Flutter integration.
