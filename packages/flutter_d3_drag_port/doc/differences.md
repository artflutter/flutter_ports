# Differences from d3-drag 3.0.0

See [D3 ADR 0038](../../flutter_d3_port/doc/adr/0038-drag-native-forms.md).

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-drag-typed` | `drag.dart`, `event.dart` | d3-drag `src/drag.js`@v3.0.0:7-193; `src/event.js`@v3.0.0:1-28 | adapt | Generic subjects, position records, enum lifecycle, immutable events, typed before-start context and explicit setters replace JS overloads. Non-finite/negative thresholds reject; datum default is explicit. | `test/port/drag_test.dart`, `test/port/reference_test.dart` | Accessors and event fields. |
| `adapt-drag-native` | `drag.dart`, `nodrag.dart`, `noevent.dart` | d3-drag `src/drag.js`@v3.0.0:25-165; `src/nodrag.js`@v3.0.0:1-27; `src/noevent.js`@v3.0.0:1-13 | adapt | Pointer methods, host lock and event-control interface replace DOM listeners. All pointer IDs are integers. Flutter input has no browser ghost-mouse timer. Click suppression also applies to native touch clicks. Cancellation uses latest position. | `test/port/drag_test.dart`, `test/port/flutter_drag_test.dart` | Input routing and cleanup. |
| `adapt-drag-fast` | `drag.dart` pointer storage and `_update` | d3-drag `src/drag.js`@v3.0.0:29, 141-165 | adapt | Dedicated first-pointer slot avoids single-pointer map churn; scalar updates avoid intermediate coordinate records. Retained events remain immutable allocations. | `test/port/faster_forms_test.dart` | Measure baseline twins again. |
| `harness-drag-typed` | `test/export_test.dart` | d3-drag `test/export-test.js`@v3.0.0:1-8 | harness | Static typed symbol use replaces JavaScript module reflection. | `test/export_test.dart` | Export inventory. |
