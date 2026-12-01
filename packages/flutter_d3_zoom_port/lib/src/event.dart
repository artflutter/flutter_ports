// Ported from d3-zoom v3.0.0 src/event.js (ISC, Mike Bostock).

part of 'index.dart';

/// The lifecycle phase of a [ZoomEvent]: `'start'`, `'zoom'`, or `'end'`.
// DIVERGES(d3-zoom): adapt-zoom-typed-api, typed enum for event types.
enum ZoomEventType() {
  /// Emitted when a zoom gesture or transition begins (`'start'`).
  start,

  /// Emitted on each transform update during a gesture or transition
  /// (`'zoom'`).
  zoom,

  /// Emitted when a zoom gesture or transition ends or is interrupted
  /// (`'end'`).
  end,
}

/// event.js:1 `ZoomEvent`: immutable typed payload dispatched by
/// [ZoomBehavior] listeners for `'start'`, `'zoom'`, and `'end'`.
// DIVERGES(d3-zoom): adapt-zoom-typed-api, immutable typed event class.
final class ZoomEvent(
  /// The event phase (`start`, `zoom`, or `end`).
  final ZoomEventType type, {

  /// The current [ZoomTransform] at the time of dispatch.
  required final ZoomTransform transform,

  /// The [ZoomBehavior] that emitted this event.
  required final ZoomBehavior target,

  /// The underlying input event, or `null` for programmatic transforms.
  final Object? sourceEvent,

  /// The internal [Dispatch] instance (upstream `event._`).
  final Dispatch<ZoomEvent>? dispatch,
}) {
  /// Creates a [ZoomEvent] of [type] for [target] and [transform].
  this;

  @override
  // All fields are final and the class is immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZoomEvent &&
          other.type == type &&
          other.transform == transform &&
          identical(other.target, target) &&
          other.sourceEvent == sourceEvent;

  @override
  // All fields are final and the class is immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(type, transform, target, sourceEvent);

  @override
  String toString() => 'ZoomEvent(${type.name}, $transform)';
}
