# Differences from d3-brush 3.0.0

| ID | Kind | Upstream | Native form |
|---|---|---|---|
| adapt-brush-native | adapt | brush.js DOM/SVG selection, pointer wiring, event.js payload and noevent.js | One typed controller owns one immutable selection; explicit extent, typed input and Flutter pointer ownership. Programmatic bounds must be finite and ordered. `mode` is the axis enum and `gestureMode` preserves upstream gesture names. One active pointer per view replaces simultaneous touch endpoints. DOM event suppression is a typed host interface. Arrow-key nudge is added. |
| adapt-brush-fast | adapt | Nested selection arrays and per-point access; each emit builds its event | Scalar double geometry, lazy immutable snapshots and caller-owned Float64List/Uint8List batch filtering. Retained raw Canvas point buffers replace SVG rectangles. An event type with no listener builds no snapshot and no event: the brush keeps the listener names of each type by the typename rules of Dispatch (its whitespace, the name after the first dot) and, after a removal, keeps a name only while Dispatch holds its listener. |
