// Original code, not ported from d3-drag: frozen first Dart implementation.
// Keep explicit steps in the validation and frozen baseline.
// ignore_for_file: cascade_invocations
// Fluent listeners match upstream.
// ignore_for_file: avoid_returning_this

import 'package:flutter_d3_dispatch_port/flutter_d3_dispatch_port.dart';

import 'baseline.dart';

/// Selects a subject, or rejects the pointer by returning null.
typedef DragSubjectResolver<T> = T? Function(DragStart<T> event, T? datum);

/// Reads the initial position of a statically typed subject.
typedef DragSubjectPosition<T> = DragPoint Function(T subject);

/// Maps host coordinates to container coordinates.
typedef DragContainer = DragPoint Function(double x, double y);

/// Gates pointer-down events before subject resolution.
typedef DragFilter = bool Function(DragPointer event);

/// Host pointer data for filtering, without a Flutter dependency.
final class const DragPointer({
  /// Stable host identity.
  required final int identifier,

  /// Host x coordinate.
  required final double x,

  /// Host y coordinate.
  required final double y,

  /// Zero is the primary button, as in upstream.
  final int button = 0,

  /// Whether Control was held at pointer down.
  final bool ctrlKey = false,

  /// Original host event.
  final Object? sourceEvent,
});

/// Upstream primary-button, non-Control filter.
bool defaultDragFilter(DragPointer event) =>
    !event.ctrlKey && event.button == 0;

/// Creates a fully typed behavior with an explicit subject-position resolver.
DragBehavior<T> drag<T>({
  required DragSubjectPosition<T> subjectPosition,
  DragSubjectResolver<T>? subject,
}) => DragBehavior<T>(subjectPosition: subjectPosition, subject: subject);

/// Concurrent pointer state machine with isolated per-gesture listeners.
///
/// The default subject resolver uses the supplied datum. For a point without a
/// datum, supply `(event, _) => DragSubject(event.x, event.y)` explicitly.
final class DragBehavior<T>({
  /// Reads the subject position once at pointer down.
  required var DragSubjectPosition<T> subjectPosition,
  DragSubjectResolver<T>? subject,
}) {
  /// Creates a behavior. Missing subjects reject pointer down.
  this;

  /// Resolves the subject once at pointer down.
  DragSubjectResolver<T> subject = subject ?? ((_, datum) => datum);

  /// Gates pointer down; changing it does not interrupt active gestures.
  DragFilter filter = defaultDragFilter;

  /// Optional mapper captured separately by each gesture at pointer down.
  DragContainer? container;

  /// Native selection and associated-click lock state.
  final DragLock lock = DragLock();

  /// Number of accepted active pointers.
  int get active => _gestures.length;

  /// Click suppression distance in host coordinates; drag events are immediate.
  double get clickDistance => _clickDistance;
  double _clickDistance = 0;
  double _clickDistance2 = 0;

  /// Sets a finite, non-negative distance; crossing is strictly greater-than.
  set clickDistance(double value) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(
        value,
        'clickDistance',
        'must be finite and >= 0',
      );
    }
    _clickDistance = value;
    _clickDistance2 = value * value;
  }

  final Map<int, _Gesture<T>> _gestures = {};
  final Dispatch<DragEvent<T>> _listeners = dispatch(['start', 'drag', 'end']);

  /// Changes listeners for future gestures; current copies remain isolated.
  DragBehavior<T> on(
    String typename, [
    DispatchCallback<DragEvent<T>>? listener,
  ]) {
    _listeners.on(typename, listener);
    return this;
  }

  /// Returns a registered listener for future gestures.
  DispatchCallback<DragEvent<T>>? onGet(String typename) =>
      _listeners.onGet(typename);

  /// Accepts a pointer and emits start, returning whether a subject was found.
  bool handlePointerDown({
    required int identifier,
    required double x,
    required double y,
    T? datum,
    int button = 0,
    bool ctrlKey = false,
    Object? sourceEvent,
  }) {
    if (_gestures.containsKey(identifier) ||
        !filter(
          DragPointer(
            identifier: identifier,
            x: x,
            y: y,
            button: button,
            ctrlKey: ctrlKey,
            sourceEvent: sourceEvent,
          ),
        )) {
      return false;
    }
    final mapper = container;
    final p = mapper?.call(x, y) ?? (x, y);
    final listeners = _listeners.copy();
    final selected = subject(
      DragStart(p.$1, p.$2, identifier, active, sourceEvent, listeners),
      datum,
    );
    if (selected == null || _gestures.containsKey(identifier)) return false;
    final position = subjectPosition(selected);
    final offsetX = position.$1 - p.$1;
    final offsetY = position.$2 - p.$2;
    final gesture = _Gesture(
      selected,
      mapper,
      listeners,
      p.$1,
      p.$2,
      offsetX.isNaN ? 0 : offsetX,
      offsetY.isNaN ? 0 : offsetY,
      x,
      y,
    );
    final count = active;
    if (count == 0) dragDisable(lock);
    _gestures[identifier] = gesture;
    _emit(gesture, DragEventType.start, identifier, count, 0, 0, sourceEvent);
    return true;
  }

  /// Updates a pointer and emits drag even below the click threshold.
  bool handlePointerMove({
    required int identifier,
    required double x,
    required double y,
    Object? sourceEvent,
  }) {
    final gesture = _gestures[identifier];
    if (gesture == null) return false;
    if (!gesture.moved) {
      final dx = x - gesture.downX;
      final dy = y - gesture.downY;
      gesture.moved = dx * dx + dy * dy > _clickDistance2;
    }
    _update(gesture, DragEventType.drag, identifier, x, y, sourceEvent);
    return true;
  }

  /// Ends a pointer, returning whether its associated click must be suppressed.
  bool handlePointerUp({
    required int identifier,
    required double x,
    required double y,
    Object? sourceEvent,
  }) {
    final gesture = _gestures.remove(identifier);
    if (gesture == null) return false;
    if (active == 0) dragEnable(lock, noClick: gesture.moved);
    _update(gesture, DragEventType.end, identifier, x, y, sourceEvent);
    return gesture.moved;
  }

  /// Cancels a pointer at its latest position, emitting end with zero deltas.
  bool handlePointerCancel({required int identifier, Object? sourceEvent}) {
    final gesture = _gestures.remove(identifier);
    if (gesture == null) return false;
    if (active == 0) dragEnable(lock);
    _emit(gesture, DragEventType.end, identifier, active, 0, 0, sourceEvent);
    return true;
  }

  /// Whether an active pointer has ever crossed the click threshold.
  bool clickSuppressed(int identifier) => _gestures[identifier]?.moved ?? false;

  void _update(
    _Gesture<T> gesture,
    DragEventType type,
    int identifier,
    double x,
    double y,
    Object? sourceEvent,
  ) {
    final p = gesture.mapper?.call(x, y) ?? (x, y);
    final dx = p.$1 - gesture.x;
    final dy = p.$2 - gesture.y;
    gesture.x = p.$1;
    gesture.y = p.$2;
    _emit(gesture, type, identifier, active, dx, dy, sourceEvent);
  }

  void _emit(
    _Gesture<T> g,
    DragEventType type,
    int identifier,
    int active,
    double dx,
    double dy,
    Object? sourceEvent,
  ) {
    g.listeners.call(
      type.name,
      DragEvent(
        type: type,
        subject: g.subject,
        target: this,
        x: g.x + g.offsetX,
        y: g.y + g.offsetY,
        dx: dx,
        dy: dy,
        identifier: identifier,
        active: active,
        sourceEvent: sourceEvent,
        dispatch: g.listeners,
      ),
    );
  }
}

final class _Gesture<T>(
  final T subject,
  final DragContainer? mapper,
  final Dispatch<DragEvent<T>> listeners,
  double x,
  double y,
  final double offsetX,
  final double offsetY,
  final double downX,
  final double downY,
) {
  double x = x;
  double y = y;
  bool moved = false;
}
