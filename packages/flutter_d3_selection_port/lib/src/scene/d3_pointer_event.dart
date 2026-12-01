// Original code, not ported from d3-selection: typed pointer event records.

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// A 2D pointer coordinate pair `(x, y)`.
typedef D3Point = (double x, double y);

/// A DOM-free pointer or touch event for `pointer`, `pointers`, and
/// `sourceEvent`.
final class const D3PointerEvent({
  /// The event type name (e.g. `'mousemove'`, `'touchmove'`).
  final String type = 'pointer',

  /// Horizontal coordinate in viewport / canvas space.
  final double clientX = 0,

  /// Vertical coordinate in viewport / canvas space.
  final double clientY = 0,
  double? pageX,
  double? pageY,

  /// The originating target node, if any.
  final D3Node? target,

  /// The node whose listener is currently handling this event, if any.
  final D3Node? currentTarget,

  /// Active touch points for touch events, if any.
  final List<D3PointerEvent>? touches,

  /// Optional wrapped upstream event for `sourceEvent(event)` unwrapping.
  final D3PointerEvent? sourceEvent,
}) {
  /// Creates a pointer event at ([clientX], [clientY]).
  this;

  /// Horizontal page coordinate (defaults to [clientX]).
  final double pageX = pageX ?? clientX;

  /// Vertical page coordinate (defaults to [clientY]).
  final double pageY = pageY ?? clientY;
}
