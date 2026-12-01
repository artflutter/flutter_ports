// Original code, not ported from d3-zoom: Flutter Matrix4, controller & view.

/// Flutter integration for `d3-zoom`: [ZoomTransformMatrix],
/// [D3ZoomController], and [D3ZoomView].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_dispatch_port/d3_dispatch.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';

/// Converts a [ZoomTransform] into a Flutter [Matrix4] (`translate(x, y)`
/// followed by `scale(k, k)`).
extension ZoomTransformMatrix on ZoomTransform {
  /// Returns a new column-major [Matrix4] representing this 2D zoom transform.
  Matrix4 toMatrix4() => Matrix4.identity()
    ..setEntry(0, 0, k)
    ..setEntry(1, 1, k)
    ..setEntry(0, 3, x)
    ..setEntry(1, 3, y);

  /// Writes this transform into [out] without allocating a new [Matrix4].
  void writeToMatrix4(Matrix4 out) {
    out
      ..setIdentity()
      ..setEntry(0, 0, k)
      ..setEntry(1, 1, k)
      ..setEntry(0, 3, x)
      ..setEntry(1, 3, y);
  }
}

const String _flutterListenerNamespace = '__d3_zoom_flutter__';

/// Flutter [ChangeNotifier] and [ValueListenable] bridge around
/// [ZoomBehavior].
///
/// Pass directly to `CustomPainter(repaint: controller)` for repaint-only
/// rendering and to `ValueListenableBuilder<ZoomTransform>` for narrow readout
/// widgets with zero parent rebuilds.
final class D3ZoomController({
  /// Optional underlying pure Dart [ZoomBehavior] to wrap.
  ZoomBehavior? behavior,

  /// Initial [ZoomTransform] used when [behavior] is omitted.
  ZoomTransform initialTransform = zoomIdentity,
}) extends ChangeNotifier
    implements ValueListenable<ZoomTransform>, ZoomTarget {
  /// Creates a [D3ZoomController].
  this {
    this.behavior.on('zoom.$_flutterListenerNamespace', _onZoomEvent);
  }

  /// The underlying pure Dart [ZoomBehavior].
  final ZoomBehavior behavior =
      behavior ?? ZoomBehavior(initialTransform: initialTransform);

  bool _disposed = false;

  void _onZoomEvent(ZoomEvent event) {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// The current [ZoomTransform].
  @override
  ZoomTransform get value => behavior.currentTransform;

  /// Alias for [value].
  ZoomTransform get currentTransform => behavior.currentTransform;

  @override
  ZoomTransform? get storedTransform => behavior.storedTransform;

  @override
  ZoomTarget? get zoomParent => behavior.zoomParent;

  /// Returns the current transform as a Flutter [Matrix4].
  Matrix4 toMatrix4() => behavior.currentTransform.toMatrix4();

  /// Viewport extent `((x0, y0), (x1, y1))`.
  ZoomExtent get extent => behavior.extent;
  set extent(ZoomExtent value) => behavior.extent = value;

  /// Allowed scale range `(minScale, maxScale)`.
  ZoomScaleExtent get scaleExtent => behavior.scaleExtent;
  set scaleExtent(ZoomScaleExtent value) => behavior.scaleExtent = value;

  /// Allowed world translation bounds `((x0, y0), (x1, y1))`.
  ZoomExtent get translateExtent => behavior.translateExtent;
  set translateExtent(ZoomExtent value) => behavior.translateExtent = value;

  /// Default transition duration in milliseconds.
  double get duration => behavior.duration;
  set duration(double value) => behavior.duration = value;

  /// Whether a gesture or animated transition is currently active.
  bool get isZooming => behavior.isZooming;

  /// Whether an animated `interpolateZoom` transition is currently running.
  bool get isAnimating => behavior.isAnimating;

  /// Registers or removes a [ZoomBehavior] lifecycle listener (`'start'`,
  /// `'zoom'`, `'end'`).
  D3ZoomController on(
    String typename, [
    DispatchCallback<ZoomEvent>? callback,
  ]) {
    behavior.on(typename, callback);
    // Fluent delegation matching ZoomBehavior.on.
    // ignore: avoid_returning_this
    return this;
  }

  /// Sets the transform to [target], optionally animating with
  /// `interpolateZoom`.
  void transform(
    ZoomTransform target, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) => behavior.transform(
    target,
    point: point,
    sourceEvent: sourceEvent,
    animate: animate,
    duration: duration,
  );

  /// Resets the transform to [zoomIdentity].
  void reset({bool animate = true, double? duration}) =>
      behavior.transform(zoomIdentity, animate: animate, duration: duration);

  /// Scales to [k] around [point] (or the extent centroid).
  void scaleTo(
    double k, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) => behavior.scaleTo(
    k,
    point: point,
    sourceEvent: sourceEvent,
    animate: animate,
    duration: duration,
  );

  /// Multiplies the current scale by [k] around [point] (or the extent
  /// centroid).
  void scaleBy(
    double k, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) => behavior.scaleBy(
    k,
    point: point,
    sourceEvent: sourceEvent,
    animate: animate,
    duration: duration,
  );

  /// Translates by ([x], [y]) in data-space units.
  void translateBy(
    double x,
    double y, {
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) => behavior.translateBy(
    x,
    y,
    sourceEvent: sourceEvent,
    animate: animate,
    duration: duration,
  );

  /// Positions data coordinate ([x], [y]) at screen [point] (or the extent
  /// centroid).
  void translateTo(
    double x,
    double y, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) => behavior.translateTo(
    x,
    y,
    point: point,
    sourceEvent: sourceEvent,
    animate: animate,
    duration: duration,
  );

  /// Interrupts any active zoom transition or gesture cleanly.
  void interrupt() => behavior.interrupt();

  @override
  void dispose() {
    _disposed = true;
    behavior
      ..onRemove('zoom.$_flutterListenerNamespace')
      ..dispose();
    super.dispose();
  }
}

/// Interactive Flutter widget binding mouse wheel, trackpad pinch/pan, drag
/// pan, two-finger touch pinch/pan, and double-tap zoom to a
/// [D3ZoomController].
///
/// When [applyTransformToChild] is `false` (the default), [child] is never
/// rebuilt during zoom or pan — pair with `CustomPainter(repaint: controller)`
/// inside a `RepaintBoundary` for zero-rebuild 60/120 fps rendering. When
/// [applyTransformToChild] is `true`, an isolated [ListenableBuilder] wraps
/// [child] in a [Transform] using `controller.toMatrix4()`.
class const D3ZoomView({
  /// The zoom controller updated by gestures.
  required final D3ZoomController controller,

  /// The content displayed inside the zoomable viewport.
  required final Widget child,

  /// Whether to keep `controller.extent` synchronized with the widget's layout
  /// size (defaults to `true`).
  final bool autoUpdateExtent = true,

  /// Whether to apply `controller.toMatrix4()` via a [Transform] widget around
  /// [child] (defaults to `false`, leaving transform application to a
  /// `CustomPainter`).
  final bool applyTransformToChild = false,

  /// Whether user gestures are enabled (defaults to `true`).
  final bool enabled = true,

  /// Whether double-tap / double-click zooms in (or out with Shift).
  final bool doubleTapZoom = true,

  /// Clip behavior of the viewport container (defaults to [Clip.hardEdge]).
  final Clip clipBehavior = Clip.hardEdge,

  /// Hit test behavior for the gesture detector (defaults to
  /// [HitTestBehavior.opaque]).
  final HitTestBehavior behavior = HitTestBehavior.opaque,

  super.key,
}) extends StatefulWidget {
  /// Creates a [D3ZoomView].
  this;

  @override
  State<D3ZoomView> createState() => _D3ZoomViewState();
}

class _D3ZoomViewState() extends State<D3ZoomView> {
  Offset? _doubleTapPosition;
  bool _ignoreCurrentDrag = false;
  bool _wasTickerEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (_wasTickerEnabled && !tickerEnabled) {
      widget.controller.interrupt();
    }
    _wasTickerEnabled = tickerEnabled;
  }

  @override
  void deactivate() {
    widget.controller.interrupt();
    super.deactivate();
  }

  void _onPointerDown(PointerDownEvent event) {
    // Ignore secondary (right-click) mouse button, matching d3-zoom's
    // defaultFilter (!event.button).
    _ignoreCurrentDrag =
        event.kind == PointerDeviceKind.mouse &&
        (event.buttons & kPrimaryMouseButton) == 0;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (!widget.enabled) return;
    if (event is PointerScrollEvent) {
      // Claim the scroll signal so enclosing ScrollViews stay still.
      GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
        final scroll = resolved as PointerScrollEvent;
        final ctrl = HardwareKeyboard.instance.isControlPressed;
        widget.controller.behavior.handleWheelAt(
          scroll.scrollDelta.dy,
          scroll.localPosition.dx,
          scroll.localPosition.dy,
          ctrlKey: ctrl,
          sourceEvent: scroll,
        );
      });
    } else if (event is PointerScaleEvent) {
      GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
        final scaleEvent = resolved as PointerScaleEvent;
        if (scaleEvent.scale != 1.0 && scaleEvent.scale > 0) {
          widget.controller.behavior.scaleBy(
            scaleEvent.scale,
            point: (scaleEvent.localPosition.dx, scaleEvent.localPosition.dy),
            sourceEvent: scaleEvent,
          );
        }
      });
    }
  }

  void _onTrackpadStart(PointerPanZoomStartEvent event) {
    if (!widget.enabled) return;
    widget.controller.behavior.handleScalePanStartAt(
      event.localPosition.dx,
      event.localPosition.dy,
      sourceEvent: event,
    );
  }

  void _onTrackpadUpdate(PointerPanZoomUpdateEvent event) {
    if (!widget.enabled) return;
    widget.controller.behavior.handleScalePanUpdateAt(
      event.localPosition.dx + event.pan.dx,
      event.localPosition.dy + event.pan.dy,
      event.scale,
      sourceEvent: event,
    );
  }

  void _onTrackpadEnd(PointerPanZoomEndEvent event) {
    if (!widget.enabled) return;
    widget.controller.behavior.handleScalePanEnd(sourceEvent: event);
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (!widget.enabled || _ignoreCurrentDrag) return;
    widget.controller.behavior.handleScalePanStartAt(
      details.localFocalPoint.dx,
      details.localFocalPoint.dy,
      sourceEvent: details,
    );
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (!widget.enabled || _ignoreCurrentDrag) return;
    widget.controller.behavior.handleScalePanUpdateAt(
      details.localFocalPoint.dx,
      details.localFocalPoint.dy,
      details.scale,
      sourceEvent: details,
    );
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_ignoreCurrentDrag) {
      _ignoreCurrentDrag = false;
      return;
    }
    if (!widget.enabled) return;
    widget.controller.behavior.handleScalePanEnd(sourceEvent: details);
  }

  void _onDoubleTapDown(TapDownDetails details) {
    _doubleTapPosition = details.localPosition;
  }

  void _onDoubleTap() {
    if (!widget.enabled || !widget.doubleTapZoom) return;
    final pos = _doubleTapPosition;
    if (pos == null) return;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    widget.controller.behavior.handleDoubleTap((
      pos.dx,
      pos.dy,
    ), shiftKey: shift);
  }

  Widget _buildContent() {
    if (!widget.applyTransformToChild) return widget.child;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) => Transform(
        transform: widget.controller.toMatrix4(),
        alignment: Alignment.topLeft,
        child: child,
      ),
      child: widget.child,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Listener(
      behavior: widget.behavior,
      onPointerDown: _onPointerDown,
      onPointerSignal: _onPointerSignal,
      onPointerPanZoomStart: _onTrackpadStart,
      onPointerPanZoomUpdate: _onTrackpadUpdate,
      onPointerPanZoomEnd: _onTrackpadEnd,
      child: GestureDetector(
        behavior: widget.behavior,
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        onScaleEnd: _onScaleEnd,
        onDoubleTapDown: widget.doubleTapZoom ? _onDoubleTapDown : null,
        onDoubleTap: widget.doubleTapZoom ? _onDoubleTap : null,
        child: _buildContent(),
      ),
    );

    if (widget.clipBehavior != Clip.none) {
      content = ClipRect(clipBehavior: widget.clipBehavior, child: content);
    }

    if (!widget.autoUpdateExtent) return content;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
          widget.controller.behavior.extent = (
            (0, 0),
            (constraints.maxWidth, constraints.maxHeight),
          );
        }
        return content;
      },
    );
  }
}
