// Ported from d3-zoom v3.0.0 src/zoom.js (ISC, Mike Bostock).

part of 'index.dart';

/// Wheel delta unit mode matching DOM `WheelEvent.deltaMode`.
// DIVERGES(d3-zoom): adapt-zoom-dom-free, typed enum for wheel delta units.
enum ZoomWheelDeltaMode() {
  /// Delta values are in pixels (`deltaMode == 0`).
  pixel,

  /// Delta values are in lines (`deltaMode == 1`).
  line,

  /// Delta values are in pages (`deltaMode == 2`).
  page,
}

/// Typed wheel input event for [ZoomBehavior.handleWheel].
// DIVERGES(d3-zoom): adapt-zoom-typed-api, immutable typed wheel event.
final class const ZoomWheelEvent(
  /// Vertical scroll delta (`deltaY`).
  final double deltaY, {

  /// Horizontal scroll delta (`deltaX`).
  final double deltaX = 0,

  /// Unit mode of [deltaY] (defaults to [ZoomWheelDeltaMode.pixel]).
  final ZoomWheelDeltaMode deltaMode = ZoomWheelDeltaMode.pixel,

  /// Whether the Ctrl modifier is pressed (e.g. trackpad pinch-to-zoom).
  final bool ctrlKey = false,

  /// Optional underlying platform/Flutter event forwarded as `sourceEvent`.
  final Object? sourceEvent,
}) {
  /// Creates a [ZoomWheelEvent].
  this;
}

/// Constraint callback mapping a proposed [transform] inside [extent] and
/// [translateExtent] to a constrained [ZoomTransform].
typedef ZoomConstrain = ZoomTransform Function(
  ZoomTransform transform,
  ZoomExtent extent,
  ZoomExtent translateExtent,
);

/// View interpolator factory `(a, b) -> (t -> ZoomView)` for smooth zoom
/// transitions, defaulting to [defaultZoomInterpolate] (`interpolateZoom`).
typedef ZoomInterpolate = ZoomView Function(double t) Function(
  ZoomView a,
  ZoomView b,
);

/// Predicate deciding whether an incoming gesture event should be handled.
typedef ZoomFilter = bool Function(Object? sourceEvent);

/// Maps a [ZoomWheelEvent] to a base-2 zoom exponent delta.
typedef ZoomWheelDelta = double Function(ZoomWheelEvent event);

/// Easing function `t in [0, 1] -> eased t` for animated zoom transitions.
typedef ZoomEasing = double Function(double t);

/// Default unbounded translation extent `((-∞, -∞), (+∞, +∞))`.
const ZoomExtent defaultTranslateExtent = (
  (double.negativeInfinity, double.negativeInfinity),
  (double.infinity, double.infinity),
);

/// Default unbounded scale extent `(0, +∞)`.
const ZoomScaleExtent defaultScaleExtent = (0, double.infinity);

/// zoom.js:13 `defaultFilter(event)`: accepts all non-rejected events by
/// default in DOM-free Dart.
// DIVERGES(d3-zoom): adapt-zoom-dom-free, DOM button/ctrl checks live in UI.
bool defaultZoomFilter(Object? sourceEvent) => true;

/// zoom.js:34 `defaultWheelDelta(event)`: converts a [ZoomWheelEvent] into a
/// base-2 scale exponent delta.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double defaultWheelDelta(ZoomWheelEvent event) {
  final factor = switch (event.deltaMode) {
    ZoomWheelDeltaMode.pixel => 0.002,
    ZoomWheelDeltaMode.line => 0.05,
    ZoomWheelDeltaMode.page => 1.0,
  };
  return -event.deltaY * factor * (event.ctrlKey ? 10.0 : 1.0);
}

@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double _clampAxis(double d0, double d1) {
  if (d1 > d0) return (d0 + d1) * 0.5;
  if (d0 < 0) return d0;
  if (d1 > 0) return d1;
  return d1.isNaN ? double.nan : 0;
}

/// zoom.js:42 `defaultConstrain(transform, extent, translateExtent)`: clamps
/// [transform] so the viewport [extent] remains inside [translateExtent] with
/// zero intermediate allocations.
// DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed zero-allocation clamping.
@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
ZoomTransform defaultZoomConstrain(
  ZoomTransform transform,
  ZoomExtent extent,
  ZoomExtent translateExtent,
) {
  final te0 = translateExtent.$1;
  final te1 = translateExtent.$2;
  final tx0 = te0.$1;
  final ty0 = te0.$2;
  final tx1 = te1.$1;
  final ty1 = te1.$2;
  final e0 = extent.$1;
  final e1 = extent.$2;
  final ex0 = e0.$1;
  final ey0 = e0.$2;
  final ex1 = e1.$1;
  final ey1 = e1.$2;
  final k = transform.k;
  final tx = transform.x;
  final ty = transform.y;

  // Fast path: default unbounded translateExtent with finite inputs never
  // shifts the transform (single FPU zero-product finiteness check).
  if (tx0 == double.negativeInfinity &&
      tx1 == double.infinity &&
      ty0 == double.negativeInfinity &&
      ty1 == double.infinity &&
      k > 0 &&
      (k + tx + ty + ex0 + ey0 + ex1 + ey1) * 0 == 0) {
    return transform;
  }

  final invK = 1.0 / k;
  final double dx0;
  final double dx1;
  final double dy0;
  final double dy1;
  if (invK * 0 == 0) {
    dx0 = (ex0 - tx) * invK - tx0;
    dx1 = (ex1 - tx) * invK - tx1;
    dy0 = (ey0 - ty) * invK - ty0;
    dy1 = (ey1 - ty) * invK - ty1;
  } else {
    dx0 = (ex0 - tx) / k - tx0;
    dx1 = (ex1 - tx) / k - tx1;
    dy0 = (ey0 - ty) / k - ty0;
    dy1 = (ey1 - ty) / k - ty1;
  }
  final dx = _clampAxis(dx0, dx1);
  final dy = _clampAxis(dy0, dy1);
  return dx == 0 && dy == 0
      ? transform
      : ZoomTransform(k, tx + k * dx, ty + k * dy);
}

/// zoom.js:62 default `interpolate`: van Wijk & Nuij smooth zoom and pan
/// (`interpolateZoom` from `flutter_d3_interpolate_port`).
ZoomView Function(double t) defaultZoomInterpolate(ZoomView a, ZoomView b) =>
    interpolateZoom(a, b).call;

/// Default cubic-in-out easing matching `d3-transition`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double defaultZoomEasing(double t) {
  final doubled = t * 2;
  if (doubled <= 1) return doubled * doubled * doubled * 0.5;
  final shifted = doubled - 2;
  return (shifted * shifted * shifted + 2) * 0.5;
}

/// Alias for [ZoomBehavior] emphasizing controller usage in native Dart apps.
typedef ZoomController = ZoomBehavior;

/// zoom.js:53 default export `zoom()`: creates a new [ZoomBehavior].
ZoomBehavior zoom() => ZoomBehavior();

/// Port of `src/zoom.js` `zoom()`: DOM-free, fully statically typed 2D pan and
/// zoom state machine with extent/scale clamping, programmatic transforms,
/// smooth `interpolateZoom` transitions driven by `flutter_d3_timer_port`,
/// and `Dispatch<ZoomEvent>` lifecycle events (`'start'`, `'zoom'`, `'end'`).
// DIVERGES(d3-zoom): adapt-zoom-typed-api, typed class with getters/setters.
// DIVERGES(d3-zoom): adapt-zoom-dom-free, explicit input handlers and timers.
// DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed extents & pointer slots.
final class ZoomBehavior({
  /// Initial zoom transform (defaults to [zoomIdentity]).
  ZoomTransform initialTransform = zoomIdentity,

  /// Optional [ZoomNode] whose [ZoomNode.storedTransform] stays synchronized
  /// with this behavior.
  ZoomNode? target,
}) implements ZoomTarget {
  /// Creates a [ZoomBehavior] starting at [initialTransform].
  this {
    _target?.storedTransform = _transform;
  }

  ZoomTransform _transform = initialTransform;
  ZoomNode? _target = target;

  // Cached static extent and dynamic accessor.
  ZoomExtent Function() _extentFn = _constant(const ((0, 0), (0, 0)));
  bool _isStaticExtent = true;
  double _ex0 = 0;
  double _ey0 = 0;
  double _ex1 = 0;
  double _ey1 = 0;

  // Unboxed scale extent bounds.
  double _minScale = 0;
  double _maxScale = double.infinity;

  // Unboxed translate extent bounds + unbounded fast-path flag.
  double _tx0 = double.negativeInfinity;
  double _ty0 = double.negativeInfinity;
  double _tx1 = double.infinity;
  double _ty1 = double.infinity;
  bool _unboundedTranslate = true;

  // Constrain, filter, wheelDelta with fast-path flags.
  ZoomConstrain _constrain = defaultZoomConstrain;
  bool _isDefaultConstrain = true;

  ZoomFilter _filter = defaultZoomFilter;
  bool _isDefaultFilter = true;

  ZoomWheelDelta _wheelDelta = defaultWheelDelta;
  bool _isDefaultWheelDelta = true;

  /// View interpolator factory for animated transitions (`zoom.interpolate`,
  /// defaults to [defaultZoomInterpolate]).
  ZoomInterpolate interpolate = defaultZoomInterpolate;

  /// Easing function for animated transitions (defaults to
  /// [defaultZoomEasing]).
  ZoomEasing easing = defaultZoomEasing;

  /// Transition duration in milliseconds for animated transforms and
  /// double-tap zoom (`zoom.duration`, default `250`).
  double duration = 250;

  /// Idle timeout in milliseconds before a wheel gesture emits `'end'`
  /// (default `150`).
  double wheelDelay = 150;

  /// Double-tap detection window in milliseconds (default `500`).
  double touchDelay = 500;

  /// Double-tap distance threshold in pixels (`zoom.tapDistance`, default
  /// `10`).
  double tapDistance = 10;

  double _clickDistance2 = 0;

  final Dispatch<ZoomEvent> _listeners = dispatch<ZoomEvent>(const [
    'start',
    'zoom',
    'end',
  ]);
  bool _hasListeners = false;

  int _active = 0;
  Object? _sourceEvent;
  D3Timer? _transitionTimer;
  D3Timer? _wheelTimer;
  bool _hasWheelPoint = false;
  double _wheelPx = 0;
  double _wheelPy = 0;
  double _wheelLx = 0;
  double _wheelLy = 0;

  // Unboxed active pointer slots (up to 2 pointers: upstream touch0 / touch1).
  int? _p0Id;
  double _p0x = 0;
  double _p0y = 0;
  double _l0x = 0;
  double _l0y = 0;
  int? _p1Id;
  double _p1x = 0;
  double _p1y = 0;
  double _l1x = 0;
  double _l1y = 0;

  // Unboxed scale/pan gesture state (for Flutter ScaleGesture / trackpad).
  bool _scalePanActive = false;
  double _scalePanK0 = 1;
  double _scalePanLx = 0;
  double _scalePanLy = 0;

  /// The current [ZoomTransform].
  ZoomTransform get currentTransform => _transform;

  /// Alias for [currentTransform].
  ZoomTransform get value => _transform;

  @override
  ZoomTransform? get storedTransform => _transform;

  @override
  ZoomTarget? get zoomParent => null;

  /// Whether a gesture or animated transition is currently active.
  bool get isZooming => _active > 0;

  /// Whether an animated `interpolateZoom` transition is currently running.
  bool get isAnimating => _transitionTimer != null;

  /// Optional [ZoomNode] synchronized with this behavior.
  ZoomNode? get target => _target;
  set target(ZoomNode? node) {
    _target = node;
    _target?.storedTransform = _transform;
  }

  /// Viewport extent `((x0, y0), (x1, y1))` used for focal centroids and
  /// translation constraints (`zoom.extent`).
  ZoomExtent get extent =>
      _isStaticExtent ? ((_ex0, _ey0), (_ex1, _ey1)) : _extentFn();
  set extent(ZoomExtent value) {
    _ex0 = value.$1.$1;
    _ey0 = value.$1.$2;
    _ex1 = value.$2.$1;
    _ey1 = value.$2.$2;
    _isStaticExtent = true;
    _extentFn = _constant(value);
  }

  /// Dynamic viewport extent accessor (`zoom.extent(fn)`).
  ZoomExtent Function() get extentAccessor => _extentFn;
  set extentAccessor(ZoomExtent Function() accessor) {
    _isStaticExtent = false;
    _extentFn = accessor;
  }

  /// Allowed scale range `(minScale, maxScale)` (`zoom.scaleExtent`).
  ZoomScaleExtent get scaleExtent => (_minScale, _maxScale);
  set scaleExtent(ZoomScaleExtent value) {
    _minScale = value.$1;
    _maxScale = value.$2;
  }

  /// Allowed world translation bounds `((x0, y0), (x1, y1))`
  /// (`zoom.translateExtent`).
  ZoomExtent get translateExtent => ((_tx0, _ty0), (_tx1, _ty1));
  set translateExtent(ZoomExtent value) {
    _tx0 = value.$1.$1;
    _ty0 = value.$1.$2;
    _tx1 = value.$2.$1;
    _ty1 = value.$2.$2;
    _unboundedTranslate =
        _tx0 == double.negativeInfinity &&
        _tx1 == double.infinity &&
        _ty0 == double.negativeInfinity &&
        _ty1 == double.infinity;
  }

  /// Constraint function (`zoom.constrain`).
  ZoomConstrain get constrain => _constrain;
  set constrain(ZoomConstrain value) {
    _constrain = value;
    _isDefaultConstrain = identical(value, defaultZoomConstrain);
  }

  /// Event filter predicate (`zoom.filter`).
  ZoomFilter get filter => _filter;
  set filter(ZoomFilter value) {
    _filter = value;
    _isDefaultFilter = identical(value, defaultZoomFilter);
  }

  /// Wheel delta conversion callback (`zoom.wheelDelta`).
  ZoomWheelDelta get wheelDelta => _wheelDelta;
  set wheelDelta(ZoomWheelDelta value) {
    _wheelDelta = value;
    _isDefaultWheelDelta = identical(value, defaultWheelDelta);
  }

  /// Click distance threshold in pixels (`zoom.clickDistance`, default `0`).
  double get clickDistance => math.sqrt(_clickDistance2);
  set clickDistance(double value) {
    _clickDistance2 = value * value;
  }

  /// Registers or removes a listener for [typename] (`'start'`, `'zoom'`,
  /// `'end'`, optionally namespaced and whitespace-separated) (`zoom.on`).
  ZoomBehavior on(String typename, [DispatchCallback<ZoomEvent>? callback]) {
    _listeners.on(typename, callback);
    if (callback != null) _hasListeners = true;
    // Upstream fluent API returns this behavior.
    // ignore: avoid_returning_this
    return this;
  }

  /// Returns the first listener matching [typename], or `null`.
  DispatchCallback<ZoomEvent>? onGet(String typename) =>
      _listeners.onGet(typename);

  /// Removes listeners matching [typename] and returns this behavior.
  ZoomBehavior onRemove(String typename) {
    _listeners.onRemove(typename);
    // Upstream fluent API returns this behavior.
    // ignore: avoid_returning_this
    return this;
  }

  /// zoom.js:85 `zoom.transform`: sets the current transform to [target],
  /// optionally animating along an `interpolateZoom` trajectory when [animate]
  /// is `true` and the effective duration is positive.
  void transform(
    ZoomTransform target, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) {
    final dur = duration ?? this.duration;
    if (animate && dur > 0) {
      _schedule(target, point: point, sourceEvent: sourceEvent, duration: dur);
      return;
    }
    _interruptTransition();
    _sourceEvent = sourceEvent;
    _gestureStart();
    _applyZoom(target);
    _gestureEnd();
  }

  /// zoom.js:101 `zoom.scaleBy`: multiplies the current scale by [k] around
  /// [point] (or the extent centroid if omitted), subject to [scaleExtent] and
  /// [constrain].
  void scaleBy(
    double k, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) {
    scaleTo(
      _transform.k * k,
      point: point,
      sourceEvent: sourceEvent,
      animate: animate,
      duration: duration,
    );
  }

  /// zoom.js:109 `zoom.scaleTo`: sets the scale to [k] around [point] (or the
  /// extent centroid if omitted), subject to [scaleExtent] and [constrain].
  void scaleTo(
    double k, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) {
    final t0 = _transform;
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }
    final px = point == null ? (ex0 + ex1) * 0.5 : point.$1;
    final py = point == null ? (ey0 + ey1) * 0.5 : point.$2;
    final lx = (px - t0.x) / t0.k;
    final ly = (py - t0.y) / t0.k;
    final nk = _clampScale(k);
    final next = _constrainRaw(
      nk,
      px - lx * nk,
      py - ly * nk,
      ex0,
      ey0,
      ex1,
      ey1,
      t0,
    );
    transform(
      next,
      point: (px, py),
      sourceEvent: sourceEvent,
      animate: animate,
      duration: duration,
    );
  }

  /// zoom.js:120 `zoom.translateBy`: shifts the current transform by ([x], [y])
  /// in data-space units, subject to [constrain].
  void translateBy(
    double x,
    double y, {
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) {
    final t = _transform;
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }
    final nx = t.x + t.k * x;
    final ny = t.y + t.k * y;
    final next = _constrainRaw(t.k, nx, ny, ex0, ey0, ex1, ey1, t);
    transform(
      next,
      sourceEvent: sourceEvent,
      animate: animate,
      duration: duration,
    );
  }

  /// zoom.js:129 `zoom.translateTo`: positions data point ([x], [y]) at screen
  /// coordinate [point] (or the extent centroid if omitted), subject to
  /// [constrain].
  void translateTo(
    double x,
    double y, {
    ZoomPoint? point,
    Object? sourceEvent,
    bool animate = false,
    double? duration,
  }) {
    final t = _transform;
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }
    final px = point == null ? (ex0 + ex1) * 0.5 : point.$1;
    final py = point == null ? (ey0 + ey1) * 0.5 : point.$2;
    final next = _constrainRaw(
      t.k,
      px - x * t.k,
      py - y * t.k,
      ex0,
      ey0,
      ex1,
      ey1,
      t,
    );
    transform(
      next,
      point: (px, py),
      sourceEvent: sourceEvent,
      animate: animate,
      duration: duration,
    );
  }

  /// zoom.js:234 `wheeled`: handles a wheel zoom event around [point].
  ///
  /// Returns `true` if the event was accepted and handled.
  bool handleWheel(ZoomWheelEvent event, ZoomPoint point) => handleWheelAt(
    event.deltaY,
    point.$1,
    point.$2,
    deltaMode: event.deltaMode,
    ctrlKey: event.ctrlKey,
    sourceEvent: event.sourceEvent ?? event,
    wheelEvent: event,
  );

  /// Zero-allocation wheel zoom handler taking unboxed coordinates ([px], [py])
  /// and [deltaY] directly.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed wheel gesture update.
  bool handleWheelAt(
    double deltaY,
    double px,
    double py, {
    ZoomWheelDeltaMode deltaMode = ZoomWheelDeltaMode.pixel,
    bool ctrlKey = false,
    Object? sourceEvent,
    ZoomWheelEvent? wheelEvent,
  }) {
    if (!_isDefaultFilter && !_filter(sourceEvent)) return false;

    final t = _transform;
    final double delta;
    if (_isDefaultWheelDelta) {
      final factor = switch (deltaMode) {
        ZoomWheelDeltaMode.pixel => 0.002,
        ZoomWheelDeltaMode.line => 0.05,
        ZoomWheelDeltaMode.page => 1.0,
      };
      delta = -deltaY * factor * (ctrlKey ? 10.0 : 1.0);
    } else {
      delta = _wheelDelta(
        wheelEvent ??
            ZoomWheelEvent(
              deltaY,
              deltaMode: deltaMode,
              ctrlKey: ctrlKey,
              sourceEvent: sourceEvent,
            ),
      );
    }

    final k = _clampScale(t.k * math.exp(delta * math.ln2));

    if (_wheelTimer != null) {
      if (!_hasWheelPoint || _wheelPx != px || _wheelPy != py) {
        _hasWheelPoint = true;
        _wheelPx = px;
        _wheelPy = py;
        _wheelLx = (px - t.x) / t.k;
        _wheelLy = (py - t.y) / t.k;
      }
      _wheelTimer!.stop();
      _wheelTimer = null;
    } else if (t.k == k) {
      return false;
    } else {
      _interruptTransition();
      _hasWheelPoint = true;
      _wheelPx = px;
      _wheelPy = py;
      _wheelLx = (px - t.x) / t.k;
      _wheelLy = (py - t.y) / t.k;
      _sourceEvent = sourceEvent;
      _gestureStart();
    }

    if (sourceEvent != null) _noEvent(sourceEvent);
    _sourceEvent = sourceEvent;

    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }

    final next = _constrainRaw(
      k,
      _wheelPx - _wheelLx * k,
      _wheelPy - _wheelLy * k,
      ex0,
      ey0,
      ex1,
      ey1,
      t,
    );
    _applyZoom(next);

    if (wheelDelay > 0) {
      _wheelTimer = timeout(_onWheelIdle, wheelDelay);
    } else {
      _hasWheelPoint = false;
      _gestureEnd();
    }
    return true;
  }

  void _onWheelIdle(double elapsed) {
    _wheelTimer = null;
    _hasWheelPoint = false;
    _gestureEnd();
  }

  /// zoom.js:270 / 316 `mousedowned` & `touchstarted`: begins tracking pointer
  /// [pointerId] at screen position ([x], [y]).
  ///
  /// Up to two simultaneous pointers are tracked for single-pointer pan and
  /// two-pointer pinch-zoom + pan. Returns `true` if accepted.
  bool handlePointerStart(
    int pointerId,
    double x,
    double y, {
    Object? sourceEvent,
  }) {
    if (!_isDefaultFilter && !_filter(sourceEvent)) return false;
    if (sourceEvent != null) _noPropagation(sourceEvent);

    final t = _transform;
    final lx = (x - t.x) / t.k;
    final ly = (y - t.y) / t.k;
    var started = false;

    if (_p0Id == null || _p0Id == pointerId) {
      started = _p0Id == null;
      _p0Id = pointerId;
      _p0x = x;
      _p0y = y;
      _l0x = lx;
      _l0y = ly;
    } else if (_p1Id == null || _p1Id == pointerId) {
      _p1Id = pointerId;
      _p1x = x;
      _p1y = y;
      _l1x = lx;
      _l1y = ly;
    }

    if (started) {
      _interruptTransition();
      _sourceEvent = sourceEvent;
      _gestureStart();
    }
    return true;
  }

  /// zoom.js:285 / 340 `mousemoved` & `touchmoved`: updates pointer [pointerId]
  /// to screen position ([x], [y]) and applies constrained pan or two-finger
  /// pinch-zoom with zero intermediate allocations.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed pointer move & pinch.
  bool handlePointerMove(
    int pointerId,
    double x,
    double y, {
    Object? sourceEvent,
  }) {
    if (_p0Id == null && _p1Id == null) return false;
    if (sourceEvent != null) _noEvent(sourceEvent);

    if (_p0Id == pointerId) {
      _p0x = x;
      _p0y = y;
    } else if (_p1Id == pointerId) {
      _p1x = x;
      _p1y = y;
    } else {
      return false;
    }

    final t = _transform;
    var k = t.k;
    final double fx;
    final double fy;
    final double lx;
    final double ly;

    if (_p0Id != null && _p1Id != null) {
      final dpx = _p1x - _p0x;
      final dpy = _p1y - _p0y;
      final dp = dpx * dpx + dpy * dpy;
      final dlx = _l1x - _l0x;
      final dly = _l1y - _l0y;
      final dl = dlx * dlx + dly * dly;
      if (dl > 0) {
        k = _clampScale(math.sqrt(dp / dl));
      }
      fx = (_p0x + _p1x) * 0.5;
      fy = (_p0y + _p1y) * 0.5;
      lx = (_l0x + _l1x) * 0.5;
      ly = (_l0y + _l1y) * 0.5;
    } else if (_p0Id != null) {
      fx = _p0x;
      fy = _p0y;
      lx = _l0x;
      ly = _l0y;
    } else {
      return false;
    }

    _sourceEvent = sourceEvent;
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }

    final next = _constrainRaw(
      k,
      fx - lx * k,
      fy - ly * k,
      ex0,
      ey0,
      ex1,
      ey1,
      t,
    );
    _applyZoom(next, skipPointerReinvert: true);
    return true;
  }

  /// zoom.js:295 / 368 `mouseupped` & `touchended`: finishes tracking pointer
  /// [pointerId].
  void handlePointerEnd(int pointerId, {Object? sourceEvent}) {
    if (_p0Id == null && _p1Id == null) return;
    if (sourceEvent != null) _noPropagation(sourceEvent);

    if (_p0Id == pointerId) {
      _p0Id = null;
    } else if (_p1Id == pointerId) {
      _p1Id = null;
    } else {
      return;
    }

    if (_p1Id != null && _p0Id == null) {
      _p0Id = _p1Id;
      _p0x = _p1x;
      _p0y = _p1y;
      _l0x = _l1x;
      _l0y = _l1y;
      _p1Id = null;
    }

    if (_p0Id != null) {
      final t = _transform;
      _l0x = (_p0x - t.x) / t.k;
      _l0y = (_p0y - t.y) / t.k;
    } else {
      _sourceEvent = sourceEvent;
      _gestureEnd();
    }
  }

  /// Cancels tracking for pointer [pointerId] (alias of [handlePointerEnd]).
  void handlePointerCancel(int pointerId, {Object? sourceEvent}) =>
      handlePointerEnd(pointerId, sourceEvent: sourceEvent);

  /// Begins a unified focal-point scale-and-pan gesture (for Flutter
  /// `GestureDetector.onScaleStart` and desktop trackpad pan/zoom).
  bool handleScalePanStart(ZoomPoint focalPoint, {Object? sourceEvent}) =>
      handleScalePanStartAt(
        focalPoint.$1,
        focalPoint.$2,
        sourceEvent: sourceEvent,
      );

  /// Zero-allocation focal-point scale-and-pan start taking unboxed ([fx],
  /// [fy]).
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed scale/pan start.
  bool handleScalePanStartAt(double fx, double fy, {Object? sourceEvent}) {
    if (!_isDefaultFilter && !_filter(sourceEvent)) return false;
    _interruptTransition();
    final t = _transform;
    _scalePanActive = true;
    _scalePanK0 = t.k;
    _scalePanLx = (fx - t.x) / t.k;
    _scalePanLy = (fy - t.y) / t.k;
    _sourceEvent = sourceEvent;
    _gestureStart();
    return true;
  }

  /// Updates an active unified scale-and-pan gesture with the current
  /// [focalPoint] and cumulative [scaleFactor] (where `1.0` is pan-only).
  bool handleScalePanUpdate(
    ZoomPoint focalPoint,
    double scaleFactor, {
    Object? sourceEvent,
  }) => handleScalePanUpdateAt(
    focalPoint.$1,
    focalPoint.$2,
    scaleFactor,
    sourceEvent: sourceEvent,
  );

  /// Zero-allocation focal-point scale-and-pan update taking unboxed ([fx],
  /// [fy]) and [scaleFactor].
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, unboxed scale/pan update.
  bool handleScalePanUpdateAt(
    double fx,
    double fy,
    double scaleFactor, {
    Object? sourceEvent,
  }) {
    if (!_scalePanActive) return false;
    final k = _clampScale(_scalePanK0 * scaleFactor);
    final t = _transform;
    _sourceEvent = sourceEvent;
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }
    final next = _constrainRaw(
      k,
      fx - _scalePanLx * k,
      fy - _scalePanLy * k,
      ex0,
      ey0,
      ex1,
      ey1,
      t,
    );
    _applyZoom(next);
    return true;
  }

  /// Ends an active unified scale-and-pan gesture.
  void handleScalePanEnd({Object? sourceEvent}) {
    if (!_scalePanActive) return;
    _scalePanActive = false;
    _sourceEvent = sourceEvent;
    _gestureEnd();
  }

  /// zoom.js:303 `dblclicked`: zooms in by `2×` (or out by `0.5×` when
  /// [shiftKey] is `true`) around [point], animating if [duration] > 0.
  bool handleDoubleTap(
    ZoomPoint point, {
    bool shiftKey = false,
    Object? sourceEvent,
  }) {
    if (!_isDefaultFilter && !_filter(sourceEvent)) return false;
    final t0 = _transform;
    final px = point.$1;
    final py = point.$2;
    final lx = (px - t0.x) / t0.k;
    final ly = (py - t0.y) / t0.k;
    final k1 = _clampScale(t0.k * (shiftKey ? 0.5 : 2.0));
    final double ex0;
    final double ey0;
    final double ex1;
    final double ey1;
    if (_isStaticExtent) {
      ex0 = _ex0;
      ey0 = _ey0;
      ex1 = _ex1;
      ey1 = _ey1;
    } else {
      final e = _extentFn();
      ex0 = e.$1.$1;
      ey0 = e.$1.$2;
      ex1 = e.$2.$1;
      ey1 = e.$2.$2;
    }
    final t1 = _constrainRaw(
      k1,
      px - lx * k1,
      py - ly * k1,
      ex0,
      ey0,
      ex1,
      ey1,
      t0,
    );
    if (sourceEvent != null) _noEvent(sourceEvent);
    transform(
      t1,
      point: point,
      sourceEvent: sourceEvent,
      animate: duration > 0,
    );
    return true;
  }

  /// Interrupts any active animated transition or pending wheel idle timer,
  /// emitting `'end'` if a gesture was active.
  void interrupt({Object? sourceEvent}) {
    if (sourceEvent != null) _sourceEvent = sourceEvent;
    _interruptTransition();
    if (_wheelTimer != null) {
      _wheelTimer!.stop();
      _wheelTimer = null;
      _hasWheelPoint = false;
      _gestureEnd();
    }
    if (_scalePanActive) {
      _scalePanActive = false;
      _gestureEnd();
    }
    if (_p0Id != null || _p1Id != null) {
      _p0Id = null;
      _p1Id = null;
      _gestureEnd();
    }
  }

  /// Stops all active timers cleanly without emitting further callbacks.
  void dispose() {
    _transitionTimer?.stop();
    _transitionTimer = null;
    _wheelTimer?.stop();
    _wheelTimer = null;
    _hasWheelPoint = false;
    _scalePanActive = false;
    _p0Id = null;
    _p1Id = null;
    _active = 0;
  }

  void _interruptTransition() {
    if (_transitionTimer != null) {
      _transitionTimer!.stop();
      _transitionTimer = null;
      _gestureEnd();
    }
  }

  void _schedule(
    ZoomTransform target, {
    required double duration,
    ZoomPoint? point,
    Object? sourceEvent,
  }) {
    _interruptTransition();
    final e = extent;
    final p = point ?? _centroid(e);
    final w = math.max(e.$2.$1 - e.$1.$1, e.$2.$2 - e.$1.$2);
    final a = _transform;
    final b = target;

    _sourceEvent = sourceEvent;
    _gestureStart();

    if (w > 0) {
      final aInv = a.invert(p);
      final bInv = b.invert(p);
      final viewInterp = interpolate(
        (aInv.$1, aInv.$2, w / a.k),
        (bInv.$1, bInv.$2, w / b.k),
      );
      _transitionTimer = timer((elapsed) {
        final rawT = elapsed >= duration ? 1.0 : (elapsed / duration);
        if (rawT >= 1.0) {
          _transitionTimer?.stop();
          _transitionTimer = null;
          _sourceEvent = sourceEvent;
          _applyZoom(b);
          _gestureEnd();
        } else {
          final u = easing(rawT < 0 ? 0 : rawT);
          final (ux, uy, wi) = viewInterp(u);
          final k = w / wi;
          _sourceEvent = sourceEvent;
          _applyZoom(ZoomTransform(k, p.$1 - ux * k, p.$2 - uy * k));
        }
      });
    } else {
      _transitionTimer = timer((elapsed) {
        final rawT = elapsed >= duration ? 1.0 : (elapsed / duration);
        if (rawT >= 1.0) {
          _transitionTimer?.stop();
          _transitionTimer = null;
          _sourceEvent = sourceEvent;
          _applyZoom(b);
          _gestureEnd();
        } else {
          final u = easing(rawT < 0 ? 0 : rawT);
          final k = a.k + (b.k - a.k) * u;
          final x = a.x + (b.x - a.x) * u;
          final y = a.y + (b.y - a.y) * u;
          _sourceEvent = sourceEvent;
          _applyZoom(ZoomTransform(k, x, y));
        }
      });
    }
  }

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double _clampScale(double k) {
    if (k < _minScale) return _minScale;
    if (k > _maxScale) return _maxScale;
    return k;
  }

  /// Constrains raw unboxed `(k, x, y)` against viewport extent
  /// `(ex0, ey0, ex1, ey1)` and `translateExtent`, allocating at most one
  /// [ZoomTransform] (or returning [existing] unchanged).
  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  ZoomTransform _constrainRaw(
    double k,
    double x,
    double y,
    double ex0,
    double ey0,
    double ex1,
    double ey1,
    ZoomTransform existing,
  ) {
    if (!_isDefaultConstrain) {
      final candidate = (k == existing.k && x == existing.x && y == existing.y)
          ? existing
          : ZoomTransform(k, x, y);
      return _constrain(
        candidate,
        ((ex0, ey0), (ex1, ey1)),
        ((_tx0, _ty0), (_tx1, _ty1)),
      );
    }

    var fx = x;
    var fy = y;
    if (!(_unboundedTranslate &&
        k > 0 &&
        (k + fx + fy + ex0 + ey0 + ex1 + ey1) * 0 == 0)) {
      final invK = 1.0 / k;
      final double dx0;
      final double dx1;
      final double dy0;
      final double dy1;
      if (invK * 0 == 0) {
        dx0 = (ex0 - fx) * invK - _tx0;
        dx1 = (ex1 - fx) * invK - _tx1;
        dy0 = (ey0 - fy) * invK - _ty0;
        dy1 = (ey1 - fy) * invK - _ty1;
      } else {
        dx0 = (ex0 - fx) / k - _tx0;
        dx1 = (ex1 - fx) / k - _tx1;
        dy0 = (ey0 - fy) / k - _ty0;
        dy1 = (ey1 - fy) / k - _ty1;
      }
      final dx = _clampAxis(dx0, dx1);
      final dy = _clampAxis(dy0, dy1);
      if (dx != 0 || dy != 0) {
        fx += k * dx;
        fy += k * dy;
      }
    }

    return k == existing.k && fx == existing.x && fy == existing.y
        ? existing
        : ZoomTransform(k, fx, fy);
  }

  ZoomPoint _centroid(ZoomExtent e) =>
      ((e.$1.$1 + e.$2.$1) * 0.5, (e.$1.$2 + e.$2.$2) * 0.5);

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void _gestureStart() {
    if (++_active == 1 && _hasListeners) {
      _emit(ZoomEventType.start);
    }
  }

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void _applyZoom(ZoomTransform next, {bool skipPointerReinvert = false}) {
    if (!skipPointerReinvert) {
      if (_p0Id != null) {
        _l0x = (_p0x - next.x) / next.k;
        _l0y = (_p0y - next.y) / next.k;
      }
      if (_p1Id != null) {
        _l1x = (_p1x - next.x) / next.k;
        _l1y = (_p1y - next.y) / next.k;
      }
    }
    _transform = next;
    _target?.storedTransform = next;
    if (_hasListeners) _emit(ZoomEventType.zoom);
  }

  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void _gestureEnd() {
    if (_active > 0 && --_active == 0 && _hasListeners) {
      _emit(ZoomEventType.end);
    }
  }

  void _emit(ZoomEventType type) {
    _listeners.call(
      type.name,
      ZoomEvent(
        type,
        transform: _transform,
        target: this,
        sourceEvent: _sourceEvent,
        dispatch: _listeners,
      ),
    );
  }
}
