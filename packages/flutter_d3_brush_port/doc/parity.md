# d3-brush 3.0.0 parity

| Upstream | Dart | Status |
|---|---|---|
| src/brush.js | lib/src/brush.dart | Native controller, 1D/2D math, handles, modifiers, events and transitions |
| src/constant.js | lib/src/constant.dart | Generic constant accessor |
| src/event.js | lib/src/event.dart | Immutable typed payload |
| src/index.js | lib/src/index.dart | Public exports |
| src/noevent.js | lib/src/noevent.dart | Typed host input disposition |
| test/export-test.js | test/export_test.dart | Upstream export case |

The 49 Node traces execute the pinned source with jsdom, exercising all handles,
crossings, clamping, movement, mid-drag Shift and xy/x/y output. Tests cover modifiers,
filtering, programmatic changes, timers, Flutter input and rebuild isolation.
See differences.md for intentional adaptations.
