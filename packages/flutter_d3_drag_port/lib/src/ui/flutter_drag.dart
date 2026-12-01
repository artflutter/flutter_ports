// Original code, not ported from d3-drag: Flutter pointer integration.

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_drag_port/d3_drag.dart';

/// A repaint notifier and narrow event listenable around a typed behavior.
///
/// Widget-lifecycle notifications during build wait until the end of the frame.
/// The underlying behavior's event listeners remain synchronous.
final class D3DragController<T>(
  /// The pure Dart behavior owned by the caller.
  final DragBehavior<T> behavior,
) extends ChangeNotifier implements ValueListenable<DragEvent<T>?> {
  /// Attaches a private event observer to future gestures.
  this {
    behavior.on('start.$_namespace drag.$_namespace end.$_namespace', _receive);
  }

  static int _nextId = 0;
  final String _namespace = '__flutter_drag_${_nextId++}';
  DragEvent<T>? _value;
  bool _disposed = false;
  WidgetsBinding? _binding;
  bool _notificationPending = false;

  @override
  DragEvent<T>? get value => _value;

  void _receive(DragEvent<T> event) {
    if (_disposed) return;
    _value = event;
    final binding = _binding;
    if (binding != null &&
        binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      if (_notificationPending) return;
      _notificationPending = true;
      binding.addPostFrameCallback((_) {
        _notificationPending = false;
        if (!_disposed) notifyListeners();
      });
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    behavior.on('.$_namespace');
    super.dispose();
  }
}

/// Native multi-pointer dragging without rebuilding the child on movement.
///
/// Accepted subjects immediately claim the Flutter gesture arena, matching
/// upstream's immediate start. Rejected subjects leave ancestor scrolling and
/// tapping available. [onClick] is the click belonging to an accepted pointer;
/// crossing `clickDistance` suppresses it, even after returning to the origin.
class const D3DragGestureDetector<T>({
  /// Controller receiving the pointer events.
  required final D3DragController<T> controller,

  /// Content, typically a repaint-driven CustomPaint.
  required final Widget child,

  /// Optional datum used by the subject resolver.
  final T? datum,

  /// Associated click, delivered only if the threshold was never crossed.
  final ValueChanged<DragEvent<T>>? onClick,

  /// Whether new gestures can begin; disabling cancels existing gestures.
  final bool enabled = true,

  /// Hit testing policy for the canvas.
  final HitTestBehavior behavior = HitTestBehavior.opaque,
  super.key,
}) extends StatefulWidget {
  /// Creates an immediate, pointer-ID preserving drag detector.
  this;

  @override
  State<D3DragGestureDetector<T>> createState() =>
      _D3DragGestureDetectorState<T>();
}

class _D3DragGestureDetectorState<T>() extends State<D3DragGestureDetector<T>> {
  late final _DragRecognizer<T> _recognizer = _DragRecognizer<T>()
    ..controller = widget.controller
    ..datum = widget.datum
    ..onClick = widget.onClick;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    widget.controller._binding = WidgetsBinding.instance;
  }

  @override
  void didUpdateWidget(D3DragGestureDetector<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.controller._binding = WidgetsBinding.instance;
    if (oldWidget.controller != widget.controller || !widget.enabled) {
      _recognizer.cancelAll();
    }
    _recognizer
      ..controller = widget.controller
      ..datum = widget.datum
      ..onClick = widget.onClick;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (!_tickerEnabled) _recognizer.cancelAll();
  }

  @override
  void deactivate() {
    _recognizer.cancelAll();
    super.deactivate();
  }

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: widget.behavior,
    onPointerDown: (event) {
      if (widget.enabled && _tickerEnabled) _recognizer.addPointer(event);
    },
    child: widget.child,
  );
}

final class _DragRecognizer<T>() extends OneSequenceGestureRecognizer {
  late D3DragController<T> controller;
  T? datum;
  ValueChanged<DragEvent<T>>? onClick;
  final Set<int> _pointers = {};

  @override
  String get debugDescription => 'd3-drag';

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final accepted = controller.behavior.handlePointerDown(
      identifier: event.pointer,
      x: event.localPosition.dx,
      y: event.localPosition.dy,
      datum: datum,
      button: event.buttons == kPrimaryButton ? 0 : 1,
      ctrlKey: HardwareKeyboard.instance.isControlPressed,
      sourceEvent: event,
    );
    if (!accepted || !controller.behavior.hasPointer(event.pointer)) return;
    _pointers.add(event.pointer);
    startTrackingPointer(event.pointer, event.transform);
    resolvePointer(event.pointer, GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (!_pointers.contains(event.pointer)) return;
    final behavior = controller.behavior;
    if (event is PointerMoveEvent) {
      behavior.handlePointerMove(
        identifier: event.pointer,
        x: event.localPosition.dx,
        y: event.localPosition.dy,
        sourceEvent: event,
      );
    } else if (event is PointerUpEvent) {
      _pointers.remove(event.pointer);
      stopTrackingPointer(event.pointer);
      // An application may have cancelled through the pure Dart behavior.
      if (!behavior.hasPointer(event.pointer)) return;
      final suppressed = behavior.handlePointerUp(
        identifier: event.pointer,
        x: event.localPosition.dx,
        y: event.localPosition.dy,
        sourceEvent: event,
      );
      final last = controller.value;
      if (!suppressed &&
          last != null &&
          last.identifier == event.pointer &&
          last.type == DragEventType.end) {
        onClick?.call(last);
      }
    } else if (event is PointerCancelEvent) {
      _cancel(event.pointer, event);
    }
  }

  void _cancel(int pointer, [Object? sourceEvent]) {
    if (!_pointers.remove(pointer)) return;
    stopTrackingPointer(pointer);
    controller.behavior.handlePointerCancel(
      identifier: pointer,
      sourceEvent: sourceEvent,
    );
  }

  void cancelAll() {
    while (_pointers.isNotEmpty) {
      _cancel(_pointers.first);
    }
  }

  @override
  void rejectGesture(int pointer) => _cancel(pointer);

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  void dispose() {
    cancelAll();
    super.dispose();
  }
}
