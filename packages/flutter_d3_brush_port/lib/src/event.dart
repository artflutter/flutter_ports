// Ported from d3-brush v3.0.0 src/event.js (ISC, Mike Bostock).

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

/// The device of a pointer input, as a pure Dart value.
enum BrushPointerKind() {
  /// A mouse; upstream mouse events.
  mouse,

  /// A touch contact; upstream touch events.
  touch,

  /// A stylus.
  stylus,

  /// An inverted stylus (eraser end).
  invertedStylus,

  /// A trackpad.
  trackpad,

  /// Another or an unknown device.
  unknown,
}

/// Typed native input metadata of a pointer or key input. Programmatic events
/// have no source input.
final class const BrushInput({
  /// Local horizontal coordinate; zero for a key input.
  final double x = 0,

  /// Local vertical coordinate; zero for a key input.
  final double y = 0,

  /// The button, as upstream event.button: 0 primary, 1 middle, 2 secondary,
  /// 3 back and 4 forward. A move has 0, as a DOM mousemove.
  final int button = 0,

  /// The device that sent the input; [BrushBehavior.touchable] reads it.
  final BrushPointerKind kind = BrushPointerKind.mouse,

  /// Control modifier.
  final bool ctrl = false,

  /// Meta modifier forces creation of a new selection.
  final bool meta = false,

  /// Alt modifier resizes about the center.
  final bool alt = false,

  /// Shift modifier locks the less active axis.
  final bool shift = false,

  /// Space key. A gesture translates its selection from the Space press that
  /// [BrushBehavior.handleModifiers] reports.
  final bool space = false,
}) {
  /// Creates native input metadata.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushInput &&
          other.x == x &&
          other.y == y &&
          other.button == button &&
          other.kind == kind &&
          other.ctrl == ctrl &&
          other.meta == meta &&
          other.alt == alt &&
          other.shift == shift &&
          other.space == space;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode =>
      Object.hash(x, y, button, kind, ctrl, meta, alt, shift, space);

  @override
  String toString() =>
      'BrushInput(x: ${_numberText(x)}, y: ${_numberText(y)}, '
      'button: $button, kind: ${kind.name}, ctrl: $ctrl, meta: $meta, '
      'alt: $alt, shift: $shift, space: $space)';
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

  /// Equal when the fields are equal and [target] is the same behavior.
  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushEvent &&
          other.type == type &&
          other.selection == selection &&
          other.mode == mode &&
          identical(other.target, target) &&
          other.sourceEvent == sourceEvent &&
          other.gestureMode == gestureMode;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(
    type,
    selection,
    mode,
    identityHashCode(target),
    sourceEvent,
    gestureMode,
  );

  /// The fields other than [target].
  @override
  String toString() =>
      'BrushEvent(${type.name}, selection: $selection, mode: ${mode.name}, '
      'gestureMode: ${gestureMode?.name}, sourceEvent: $sourceEvent)';
}
