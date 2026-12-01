// Ported from d3-drag v3.0.0 src/event.js (ISC, Mike Bostock).
// Fluent listeners match upstream.
// ignore_for_file: avoid_returning_this

import 'package:flutter_d3_dispatch_port/flutter_d3_dispatch_port.dart';
import 'package:flutter_d3_drag_port/d3_drag.dart';

// DIVERGES(d3-drag): adapt-drag-typed, immutable generic events.
/// Drag lifecycle phases.
enum DragEventType() {
  /// A subject was accepted.
  start,

  /// An accepted pointer moved, even below the click threshold.
  drag,

  /// An accepted pointer ended or was cancelled.
  end,
}

/// Immutable subject coordinates for a simple point drag.
final class const DragSubject(
  /// Initial horizontal position.
  final double x,

  /// Initial vertical position.
  final double y,
) {
  /// Creates a point subject.
  this;
}

/// Coordinates in the behavior's container.
typedef DragPoint = (double x, double y);

/// Subject resolution context, before a subject exists.
final class DragStart<T>(
  /// Mapped pointer position.
  final double x,

  /// Mapped pointer position.
  final double y,

  /// Host pointer identity.
  final int identifier,

  /// Number of other active gestures.
  final int active,

  /// Original host event.
  final Object? sourceEvent,
  final Dispatch<DragEvent<T>> _dispatch,
) {
  /// Creates a context before subject resolution.
  this;

  /// Registers listeners only for this prospective gesture.
  void on(String typename, [DispatchCallback<DragEvent<T>>? listener]) =>
      _dispatch.on(typename, listener);
}

/// Immutable event snapshot; retaining it never observes later pointer moves.
final class DragEvent<T>({
  /// Lifecycle phase.
  required final DragEventType type,

  /// Subject selected at pointer down.
  required final T subject,

  /// Owning behavior.
  required final DragBehavior<T> target,

  /// Subject-relative x coordinate, including its initial grab offset.
  required final double x,

  /// Subject-relative y coordinate, including its initial grab offset.
  required final double y,

  /// Container-coordinate change since the preceding event.
  required final double dx,

  /// Container-coordinate change since the preceding event.
  required final double dy,

  /// Stable host pointer identity.
  required final int identifier,

  /// Other gestures on start/end, all gestures on drag.
  required final int active,

  /// Opaque original host event; the only intentionally untyped payload.
  required final Object? sourceEvent,
  required Dispatch<DragEvent<T>> dispatch,
}) {
  /// Creates a retained event snapshot with its gesture-local dispatcher.
  this;

  final Dispatch<DragEvent<T>> _dispatch = dispatch;

  /// Changes the isolated dispatcher for this gesture only.
  DragEvent<T> on(String typename, [DispatchCallback<DragEvent<T>>? listener]) {
    _dispatch.on(typename, listener);
    return this;
  }

  /// Reads a listener from this gesture's dispatcher.
  DispatchCallback<DragEvent<T>>? onGet(String typename) =>
      _dispatch.onGet(typename);
}
