// Ported from d3-selection v3.0.0 src/pointer.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_pointer_event.dart';
import 'package:flutter_d3_selection_port/src/sourceEvent.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, returns D3Point record.

/// Returns a `(double x, double y)` record giving the position of [event]
/// relative to [node] (defaulting to `event.currentTarget`).
///
/// If [node] has [D3Node.bounds], returns
/// `(clientX - left - clientLeft, clientY - top - clientTop)`.
/// Otherwise returns `(pageX, pageY)`.
///
/// Ported from `pointer` in `d3-selection/src/pointer.js:3-19`.
D3Point pointer(D3PointerEvent event, [D3Node? node]) {
  final src = sourceEvent(event);
  final target = node ?? src.currentTarget;
  final rect = target?.bounds;
  if (rect != null) {
    return (
      src.clientX - rect.left - rect.clientLeft,
      src.clientY - rect.top - rect.clientTop,
    );
  }
  return (src.pageX, src.pageY);
}
