# D3 ADR 0038: Native forms of d3-drag

- Status: accepted (2026-12-01): native, browser and widget contracts pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0029](0029-dispatch-native-forms.md)

## Context

d3-drag 3.0.0 combines subject resolution, pointer offsets and gesture-local
dispatch with browser selection and mouse/touch listeners. Native Dart needs
typed subjects without DOM objects; Flutter needs independent pointer gestures
that cooperate with its gesture arena and repaint without rebuilding controls.

## Decision

1. `flutter_d3_drag_port` is a standalone ISC package depending on
   `flutter_d3_dispatch_port: ^0.1.0`. `d3_drag.dart` exports all six adapted
   upstream source modules and imports no Flutter or JavaScript runtime.
   `flutter_d3_drag_port.dart` additionally exports the Flutter adapter.
2. `drag<T>(subjectPosition:, subject:)` creates `DragBehavior<T>`. A position
   resolver returns `(double x, double y)` for the generic subject. The default
   subject resolver accepts the typed datum; an explicit resolver may create a
   `DragSubject` or reject a pointer with null. `DragStart<T>` supplies typed
   before-start coordinates and gesture-local listener registration without
   pretending that a subject already exists.
3. `handlePointerDown`, `handlePointerMove`, `handlePointerUp` and
   `handlePointerCancel` replace DOM listener wiring. IDs are integers for all
   host devices. The default filter rejects non-primary buttons and Control.
   Each gesture captures its container mapper and subject offset at down.
   The mapper converts host coordinates, while threshold checks use host units.
4. `DragEvent<T>` is an immutable snapshot with `DragEventType` (`start`, `drag`,
   `end`), typed subject and target, x/y, dx/dy, identifier, active and opaque
   `Object? sourceEvent`. This last field carries only the host event; no generic
   data uses an object escape hatch. Start reports the number of other gestures,
   drag reports all gestures and end reports the remaining gestures.
5. Each gesture copies `Dispatch<DragEvent<T>>` before subject resolution.
   `event.on` changes only that copy. Behavior listener changes affect future
   gestures. State is installed before start and removed before end dispatch,
   preserving reentrant listener behavior. Listener exceptions propagate.
6. `clickDistance` is finite and non-negative. A move crosses the threshold when
   `dx * dx + dy * dy > clickDistance * clickDistance`; equality does not cross.
   Crossing stays latched after returning to the origin. Start and drag remain
   immediate, as upstream. Pointer-up returns the click suppression decision;
   cancellation emits end and never produces a click. Native pointer devices
   do not require browser synthesized-mouse ghost-click timers.
7. `dragDisable`/`dragEnable` operate on a host-owned `DragLock`. Its flag models
   native selection locking; `consumeClick` is explicit one-shot suppression
   for the associated completed gesture, replacing DOM timeout/listener wiring.
   The Flutter adapter consumes the per-pointer result directly. Pointer methods
   invoke suppression when the source event implements `DragEventControl`.
8. The common pointer has a dedicated slot; additional pointers use a map.
   Move updates store scalar doubles without temporary point records on the
   default container path. Events remain newly allocated immutable snapshots;
   mutating and reusing public events would break retained values. Figures:
   `flutter_d3_drag_port/doc/performance.md`.
9. `D3DragController<T>` extends `ChangeNotifier` and implements a nullable event
   `ValueListenable`. `D3DragGestureDetector<T>` claims the gesture arena only
   for accepted subjects, tracks each pointer separately and cancels its own
   pointers on disable, replacement, deactivation or disposal. Its optional
   `onClick` observes the same threshold. Rendering uses `CustomPainter(repaint:)`
   inside a `RepaintBoundary`; status rebuilds are isolated.

## Rejected

- Dynamic datum/property lookup: loses static subject safety.
- Delaying start until clickDistance: changes upstream event timing.
- A mutable shared event: corrupts event snapshots retained by listeners.
- Whole-page drag rebuilds: unnecessary layout work on each pointer event.

## Consequences

- Custom subject types require an explicit position accessor.
- DOM selection suppression is represented by a host lock, not browser globals.
- Every pointer has isolated state, even when several share a behavior.
- The demo reuses flat buffers, paints, paths and laid-out text.

## Tests

- `flutter_d3_drag_port/test/export_test.dart`
- `flutter_d3_drag_port/test/port/drag_test.dart`
- `flutter_d3_drag_port/test/port/reference_test.dart`
- `flutter_d3_drag_port/test/port/faster_forms_test.dart`
- `flutter_d3_drag_port/test/port/flutter_drag_test.dart`
- `apps/d3_demo/test/drag_page_test.dart`
