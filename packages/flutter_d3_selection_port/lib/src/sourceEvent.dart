// Ported from d3-selection v3.0.0 src/sourceEvent.js (ISC, Mike Bostock).
// ignore_for_file: file_names

import 'package:flutter_d3_selection_port/src/scene/d3_pointer_event.dart';

/// Unwraps nested [D3PointerEvent.sourceEvent] links and returns the
/// originating pointer event.
///
/// Ported from `sourceEvent` in `d3-selection/src/sourceEvent.js:1-5`.
D3PointerEvent sourceEvent(D3PointerEvent event) {
  var current = event;
  while (true) {
    final next = current.sourceEvent;
    if (next == null) return current;
    current = next;
  }
}
