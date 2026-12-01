// Original code, not ported from d3-brush: frozen allocating baseline.

part of 'index.dart';

/// Brush lifecycle event types.
enum BrushEventType() {
  /// An interaction or programmatic movement begins.
  start,

  /// The selection changes (also emitted by every programmatic move).
  brush,

  /// The interaction ends.
  end,
}

/// Gesture semantics, corresponding to upstream event.mode.
enum BrushGestureMode() {
  /// Translation of the selection.
  drag,

  /// Translation while holding Space.
  space,

  /// Creation or resizing from one edge.
  handle,

  /// Symmetric resizing while holding Alt.
  center,
}

/// Typed native input metadata. Programmatic events have no source input.
final class const BrushInput({
  /// Local horizontal coordinate.
  final double x = 0,

  /// Local vertical coordinate.
  final double y = 0,

  /// Primary button is zero, matching upstream event.button.
  final int button = 0,

  /// Control modifier.
  final bool ctrl = false,

  /// Meta modifier forces creation of a new selection.
  final bool meta = false,

  /// Alt modifier resizes about the center.
  final bool alt = false,

  /// Shift modifier locks the less active axis.
  final bool shift = false,

  /// Space modifier translates an active selection.
  final bool space = false,
}) {
  /// Creates native input metadata.
  this;
}

// DIVERGES(d3-brush): adapt-brush-native, immutable typed event snapshots.
/// Immutable event payload; retained events never observe subsequent movement.
final class const BrushEvent(
  /// Lifecycle type.
  final BrushEventType type, {

  /// Selection snapshot.
  required final BrushSelection? selection,

  /// Axis mode of the behavior.
  required final BrushMode mode,

  /// Behavior dispatching this event.
  required final BrushBehavior target,

  /// Native input metadata, or null for programmatic calls.
  final BrushInput? sourceEvent,

  /// Upstream gesture mode; null for programmatic calls.
  final BrushGestureMode? gestureMode,
}) {
  /// Creates a typed event.
  this;
}
