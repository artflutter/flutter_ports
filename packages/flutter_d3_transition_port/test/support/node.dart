// Original code, not ported from d3-transition: the targets of the specs.

import 'package:flutter_d3_transition_port/d3_transition.dart';

/// A plain target in place of a DOM element. Its schedules live in the
/// identity map of the library.
final class Node([
  /// The parent, the upstream `parentNode`.
  final Node? parent,
]) {
  /// Creates a node with an optional [parent].
  this;
}

/// A target with the fast schedule slot.
final class SlotNode() with TransitionTarget {
  /// Creates a node.
  this;
}

/// The upstream `parentNode` walk of `selection.transition(transition)`.
Object? parentOf(Object node) => node is Node ? node.parent : null;
