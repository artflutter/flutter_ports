// Ported from d3-selection v3.0.0 src/pointers.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/pointer.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_pointer_event.dart';
import 'package:flutter_d3_selection_port/src/sourceEvent.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, typed D3Point list.

/// Returns a list of `(double x, double y)` records giving the positions of all
/// pointer/touch points in [event] relative to [node] (defaulting to
/// `event.currentTarget`).
///
/// Ported from `pointers` in `d3-selection/src/pointers.js:4-11`.
List<D3Point> pointers(D3PointerEvent event, [D3Node? node]) {
  final src = sourceEvent(event);
  final target = node ?? src.currentTarget;
  final touches = src.touches;
  if (touches != null) {
    return [for (final t in touches) pointer(t, target)];
  }
  return [pointer(src, target)];
}

/// Returns a list of `(double x, double y)` records for an iterable of
/// [events] (such as a touch list) relative to optional [node].
///
/// Ported from `pointers` iterable branch in `d3-selection/src/pointers.js:4-11`.
List<D3Point> pointersFromList(
  Iterable<D3PointerEvent> events, [
  D3Node? node,
]) => [for (final e in events) pointer(e, node)];
