// Ported from d3-brush v3.0.0 src/brush.js (ISC, Mike Bostock).

part of 'index.dart';

/// The dimensions controlled by a brush.
enum BrushMode() {
  /// Two-dimensional rectangle.
  xy,

  /// Horizontal interval.
  x,

  /// Vertical interval.
  y,
}

/// A hit-tested region of the brush.
enum BrushHandle() {
  /// Outside the interactive extent.
  none,

  /// Empty area, used to create a selection.
  overlay,

  /// Interior, used to move the selection.
  selection,

  /// North edge.
  n,

  /// South edge.
  s,

  /// East edge.
  e,

  /// West edge.
  w,

  /// North-west corner.
  nw,

  /// North-east corner.
  ne,

  /// South-west corner.
  sw,

  /// South-east corner.
  se,
}

/// Immutable bounds in local logical pixels, ordered left/top/right/bottom.
final class const BrushExtent(
  /// Left boundary.
  final double x0,

  /// Top boundary.
  final double y0,

  /// Right boundary.
  final double x1,

  /// Bottom boundary.
  final double y1,
) {
  /// Creates an extent. A behavior validates finite, ordered coordinates.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushExtent &&
          other.x0 == x0 &&
          other.y0 == y0 &&
          other.x1 == x1 &&
          other.y1 == y1;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(x0, y0, x1, y1);

  @override
  String toString() =>
      'BrushExtent(${_numberText(x0)}, ${_numberText(y0)}, '
      '${_numberText(x1)}, ${_numberText(y1)})';
}

/// An immutable selection snapshot, either an interval or a rectangle.
///
/// Two snapshots with the same coordinates are equal.
sealed class const BrushSelection() {
  /// Base constructor for the two native selection forms.
  this;
}

/// A rectangular selection in local coordinates.
final class const BrushSelection2D(
  /// Left coordinate.
  final double x0,

  /// Top coordinate.
  final double y0,

  /// Right coordinate.
  final double x1,

  /// Bottom coordinate.
  final double y1,
) extends BrushSelection {
  /// Creates a rectangular snapshot.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushSelection2D &&
          other.x0 == x0 &&
          other.y0 == y0 &&
          other.x1 == x1 &&
          other.y1 == y1;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(x0, y0, x1, y1);

  @override
  String toString() =>
      'BrushSelection2D(${_numberText(x0)}, ${_numberText(y0)}, '
      '${_numberText(x1)}, ${_numberText(y1)})';
}

/// An interval on the axis chosen by the behavior.
final class const BrushSelection1D(
  /// Lower coordinate.
  final double v0,

  /// Upper coordinate.
  final double v1,
) extends BrushSelection {
  /// Creates an interval snapshot.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushSelection1D && other.v0 == v0 && other.v1 == v1;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(v0, v1);

  @override
  String toString() =>
      'BrushSelection1D(${_numberText(v0)}, ${_numberText(v1)})';
}

/// The text of [v] with no `.0` for a whole number and `0` for -0, the same
/// on each platform (D3 ADR 0007 section 4).
String _numberText(double v) =>
    v == v.truncateToDouble() && v.abs() < 9007199254740992
    ? v.toInt().toString()
    : v.toString();

/// Creates a two-dimensional brush.
BrushBehavior brush() => BrushBehavior();

/// Creates a horizontal brush.
BrushBehavior brushX() => BrushBehavior(mode: BrushMode.x);

/// Creates a vertical brush.
BrushBehavior brushY() => BrushBehavior(mode: BrushMode.y);

// DIVERGES(d3-brush): adapt-brush-typed-api, a behavior, not an SVG node.
/// Returns the current immutable selection of [controller].
BrushSelection? brushSelection(BrushController controller) =>
    controller.selection;

/// Native controller spelling of the upstream behavior.
typedef BrushController = BrushBehavior;

// DIVERGES(d3-brush): adapt-brush-native, scalar controller replaces DOM state.
/// Typed brush state machine. Coordinates are local logical pixels.
///
/// Pointer changes are clamped to [extent]. As upstream, programmatic [move]
/// accepts coordinates outside it. One controller owns one selection.
final class BrushBehavior({
  /// Dimensions controlled by this brush.
  final BrushMode mode = BrushMode.xy,

  /// Interactive bounds; null keeps the default extent ([handleResize]).
  BrushExtent? extent,
}) {
  /// Creates a behavior with a fixed axis mode. A given [extent] is
  /// validated and stays; with none, the extent is the default extent.
  this {
    if (extent != null) this.extent = extent;
  }

  BrushExtent _extent = const BrushExtent(0, 0, 1, 1);
  bool _defaultExtent = true;

  /// Interactive bounds. Changing them does not implicitly move the selection.
  ///
  /// Until an app sets them, they are the default extent: `(0, 0, 1, 1)`,
  /// then the size that a host gives to [handleResize], as upstream
  /// `defaultExtent` is the size of the SVG element (brush.js:112-119).
  BrushExtent get extent => _extent;
  set extent(BrushExtent value) {
    _checkExtent(value);
    _extent = value;
    _defaultExtent = false;
  }

  static void _checkExtent(BrushExtent value) {
    if (!value.x0.isFinite ||
        !value.y0.isFinite ||
        !value.x1.isFinite ||
        !value.y1.isFinite ||
        value.x0 > value.x1 ||
        value.y0 > value.y1) {
      throw ArgumentError.value(value, 'extent', 'must be finite and ordered');
    }
  }

  // DIVERGES(d3-brush): adapt-brush-native, the host size as the extent.
  /// Host input: the laid-out size of the view in its local logical pixels.
  ///
  /// Until an app sets [extent], the extent becomes `(0, 0, width, height)`,
  /// as upstream `defaultExtent` reads the width and height of the SVG
  /// element (brush.js:112-119). An axis brush then spans its selection
  /// across the new extent and keeps its interval, as upstream `brush.move`
  /// of the brush's own selection after a new size; no event is emitted. An
  /// [extent] that the app set stays.
  void handleResize(double width, double height) {
    final value = BrushExtent(0, 0, width, height);
    _checkExtent(value);
    if (!_defaultExtent || value == _extent) return;
    _extent = value;
    if (!_present) return;
    // The cross axis of an axis brush is the extent (brush.js:28, 35), also
    // in the start bounds of an active gesture, which a move copies.
    if (mode == BrushMode.x) {
      _y0 = _b = 0;
      _y1 = _d = height;
    } else if (mode == BrushMode.y) {
      _x0 = _a = 0;
      _x1 = _c = width;
    }
  }

  double _handleSize = 6;

  /// Width of the resize hit regions, including corners.
  double get handleSize => _handleSize;
  set handleSize(double value) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(value, 'handleSize');
    }
    _handleSize = value;
  }

  /// Enables Alt, Shift, Meta and Space gesture modifiers. A gesture reads it
  /// at its start, as upstream adds its key listeners then.
  bool keyModifiers = true;

  // DIVERGES(d3-brush): adapt-brush-typed-api, typed fields, no accessors.
  /// Typed input filter; the default rejects Control and non-primary buttons.
  bool Function(BrushInput) filter = _defaultFilter;
  static bool _defaultFilter(BrushInput event) =>
      !event.ctrl && event.button == 0;

  // DIVERGES(d3-brush): adapt-brush-native, a flag of the behavior.
  /// Whether a touch can start a gesture, as upstream `brush.touchable`.
  ///
  /// When false, [handlePointerDown] rejects an input of kind
  /// [BrushPointerKind.touch] before the [filter], so the touch stays with
  /// the host (a parent scroll view). Upstream defaults to the touch support
  /// of the device; a device that sends a touch has it, so the default is true.
  bool touchable = true;

  final Dispatch<BrushEvent> _dispatch = dispatch<BrushEvent>([
    'start',
    'brush',
    'end',
  ]);

  // DIVERGES(d3-brush): adapt-brush-fast, no event for a type with no listener.
  // The listener names of each type, by BrushEventType.index. An added name
  // follows the typename rules of Dispatch.on; after a removal, a name stays
  // only while Dispatch holds its listener. Bit i of _observed is set while
  // type i has a name.
  final List<Set<String>> _names = List.generate(
    BrushEventType.values.length,
    (_) => <String>{},
    growable: false,
  );
  int _observed = 0;

  // DIVERGES(d3-brush): adapt-brush-typed-api, on returns nothing.
  /// Registers a lifecycle listener, with optional dispatch namespace.
  void on(String typename, void Function(BrushEvent)? listener) {
    _dispatch.on(typename, listener);
    if (listener != null) {
      _addNames(typename, listener);
    } else {
      for (final type in BrushEventType.values) {
        _names[type.index].removeWhere(
          (name) => _dispatch.onGet('${type.name}.$name') == null,
        );
      }
    }
    _observed = 0;
    for (final type in BrushEventType.values) {
      if (_names[type.index].isNotEmpty) _observed |= 1 << type.index;
    }
  }

  // Dispatch.on splits the typenames at its whitespace, and the name is the
  // text after the first dot.
  void _addNames(String typenames, void Function(BrushEvent) listener) {
    var start = 0;
    for (var i = 0; i <= typenames.length; i++) {
      if (i < typenames.length && !_space(typenames.codeUnitAt(i))) continue;
      if (i > start) {
        final token = typenames.substring(start, i);
        final dot = token.indexOf('.');
        final type = dot < 0 ? token : token.substring(0, dot);
        if (type.isNotEmpty) {
          final name = dot < 0 ? '' : token.substring(dot + 1);
          assert(
            identical(_dispatch.onGet('$type.$name'), listener),
            'The typename rules of Dispatch.on changed',
          );
          _names[BrushEventType.values.byName(type).index].add(name);
        }
      }
      start = i + 1;
    }
  }

  // The whitespace of Dispatch.on, the JavaScript `\s` of d3-dispatch.
  static bool _space(int c) =>
      c == 32 ||
      (c >= 9 && c <= 13) ||
      c == 160 ||
      c == 0x1680 ||
      (c >= 0x2000 && c <= 0x200a) ||
      c == 0x2028 ||
      c == 0x2029 ||
      c == 0x202f ||
      c == 0x205f ||
      c == 0x3000 ||
      c == 0xfeff;

  /// Returns a listener registered for a typename.
  void Function(BrushEvent)? onGet(String typename) =>
      _dispatch.onGet(typename);

  /// Removes listeners matching a typename or namespace.
  void onRemove(String typename) => on(typename, null);

  /// Whether a lifecycle listener is registered.
  ///
  /// When false, the behavior builds no [BrushEvent], so an input host can
  /// pass no `sourceEvent` to [handlePointerMove].
  bool get hasListeners => _observed != 0;

  // DIVERGES(d3-brush): adapt-brush-fast, null skips the empty listener loop.
  // Replaced, never changed in place: a call in progress keeps its List.
  List<void Function()>? _changeListeners;

  /// Adds [listener], called at each start, brush and end without a
  /// [BrushEvent]. A host that repaints from the scalar bounds uses it.
  void addChangeListener(void Function() listener) =>
      _changeListeners = [...?_changeListeners, listener];

  /// Removes the first registration of [listener].
  void removeChangeListener(void Function() listener) {
    final listeners = _changeListeners;
    if (listeners == null) return;
    final index = listeners.indexOf(listener);
    if (index < 0) return;
    _changeListeners = listeners.length == 1
        ? null
        : ([...listeners]..removeAt(index));
  }

  bool _present = false;
  double _x0 = 0;
  double _y0 = 0;
  double _x1 = 0;
  double _y1 = 0;
  BrushSelection? _snapshot;

  /// Current immutable snapshot, cached until coordinates change.
  BrushSelection? get selection => !_present
      ? null
      : _snapshot ??= switch (mode) {
          BrushMode.xy => BrushSelection2D(_x0, _y0, _x1, _y1),
          BrushMode.x => BrushSelection1D(_x0, _x1),
          BrushMode.y => BrushSelection1D(_y0, _y1),
        };

  /// Whether a non-null selection exists, without materializing a snapshot.
  bool get hasSelection => _present;

  /// Left selection bound (use only when [hasSelection]).
  double get x0 => _x0;

  /// Top selection bound (use only when [hasSelection]).
  double get y0 => _y0;

  /// Right selection bound (use only when [hasSelection]).
  double get x1 => _x1;

  /// Bottom selection bound (use only when [hasSelection]).
  double get y1 => _y1;

  @pragma('vm:prefer-inline')
  void _emit(
    BrushEventType type,
    BrushInput? input, [
    BrushGestureMode? gesture,
  ]) {
    final changed = _changeListeners;
    if (changed != null) {
      for (var i = 0; i < changed.length; i++) {
        changed[i]();
      }
    }
    if ((_observed & (1 << type.index)) == 0) return;
    _dispatch.call(
      type.name,
      BrushEvent(
        type,
        selection: selection,
        mode: mode,
        target: this,
        sourceEvent: input,
        gestureMode: gesture,
      ),
    );
  }

  void _set(double a, double b, double c, double d) {
    _present = true;
    _x0 = a;
    _y0 = b;
    _x1 = c;
    _y1 = d;
    _snapshot = null;
  }

  // Throws for a selection of the other dimension, or with bounds that are
  // not finite and ordered, before any change.
  void _check(BrushSelection? value) {
    switch (value) {
      case null:
        return;
      case BrushSelection2D():
        if (mode != BrushMode.xy) {
          throw ArgumentError('An axis brush needs BrushSelection1D');
        }
        _validate(value.x0, value.y0, value.x1, value.y1);
      case BrushSelection1D():
        if (mode == BrushMode.xy) {
          throw ArgumentError('A 2D brush needs BrushSelection2D');
        }
        _validate(value.v0, 0, value.v1, 0);
    }
  }

  // Sets a checked selection: dim.input of upstream, an axis selection takes
  // the extent on the other axis.
  void _assign(BrushSelection? value) {
    switch (value) {
      case null:
        _present = false;
        _snapshot = null;
      case BrushSelection2D():
        _set(value.x0, value.y0, value.x1, value.y1);
      case BrushSelection1D():
        if (mode == BrushMode.x) {
          _set(value.v0, extent.y0, value.v1, extent.y1);
        } else {
          _set(extent.x0, value.v0, extent.x1, value.v1);
        }
    }
  }

  static void _validate(double a, double b, double c, double d) {
    if (!a.isFinite ||
        !b.isFinite ||
        !c.isFinite ||
        !d.isFinite ||
        a > c ||
        b > d) {
      throw ArgumentError('Selection coordinates must be finite and ordered');
    }
  }

  // The emitter of brush.js: the gesture, the moves and the animated moves
  // share one lifecycle. _owners is Emitter.active and _starting is
  // Emitter.starting.
  int _owners = 0;
  bool _starting = false;

  // The animated moves that did not end, in creation order: the schedules of
  // d3-transition on the brush node.
  final List<_BrushTransition> _transitions = [];
  int _transitionIds = 0;

  // Emitter.beforestart of brush.js.
  void _beforestart() {
    if (++_owners == 1) _starting = true;
  }

  // Emitter.start of brush.js: start for the first owner, else brush.
  void _start(BrushInput? input, [BrushGestureMode? gesture]) {
    if (_starting) {
      _starting = false;
      _emit(BrushEventType.start, input, gesture);
    } else {
      _emit(BrushEventType.brush, input);
    }
  }

  // Emitter.end of brush.js: end when the last owner ends.
  void _end(BrushInput? input, [BrushGestureMode? gesture]) {
    if (_owners > 0 && --_owners == 0) {
      _emit(BrushEventType.end, input, gesture);
    }
  }

  /// Interrupts the animated moves, as the `interrupt` of d3-transition on the
  /// brush does: a move that started ends its lifecycle, and a move that did
  /// not start never starts. A move that a listener starts meanwhile goes on.
  void interrupt() {
    final transitions = _transitions;
    if (transitions.isEmpty) return;
    final last = transitions.last._id;
    while (transitions.isNotEmpty && transitions.first._id <= last) {
      final transition = transitions.first;
      // DIVERGES(d3-brush): adapt-brush-transition, a move ends once it starts.
      final started =
          transition._state.index >= _TransitionState.starting.index;
      transition._stop();
      if (started) _end(null);
    }
  }

  /// Moves programmatically, emitting start, brush and end in order.
  ///
  /// A gesture, a move and an animated move share one lifecycle, as in
  /// d3-brush: while a gesture runs, a move emits brush for its start and
  /// leaves the end to the gesture.
  ///
  /// With a positive [duration] in milliseconds, the move is the d3-transition
  /// `selection.transition().duration(duration).ease(ease)` of brush.move: it
  /// starts at the next d3-timer frame with the selection of that time, and
  /// [ease] shapes its time, by default the `easeCubic` of d3-transition. A
  /// move to or from null sets its end selection at the start and ends after
  /// [duration]. A later move, a pointer down and [interrupt] interrupt it.
  void move(
    BrushSelection? value, {
    BrushInput? sourceEvent,
    double duration = 0,
    EaseFunction ease = easeCubic,
  }) {
    if (!duration.isFinite || duration < 0) {
      throw ArgumentError.value(duration, 'duration');
    }
    _check(value);
    if (duration > 0) {
      _transitions.add(
        _BrushTransition(
          this,
          ++_transitionIds,
          value,
          duration,
          ease,
          sourceEvent,
        ),
      );
      return;
    }
    _beforestart();
    // DIVERGES(d3-brush): adapt-brush-transition, a throwing listener ends it.
    try {
      interrupt();
      _assign(value);
      _start(sourceEvent);
      _emit(BrushEventType.brush, sourceEvent);
    } finally {
      _end(sourceEvent);
    }
  }

  /// Clears the selection with the same lifecycle as [move].
  void clear({BrushInput? sourceEvent}) => move(null, sourceEvent: sourceEvent);

  /// Inclusive point containment without allocating a selection snapshot.
  bool contains(double x, double y) =>
      _present &&
      (mode == BrushMode.y || x >= _x0 && x <= _x1) &&
      (mode == BrushMode.x || y >= _y0 && y <= _y1);

  // DIVERGES(d3-brush): adapt-brush-fast, caller-owned unboxed buffers.
  /// Writes one byte per interleaved point into [mask]; returns selected count.
  /// No allocations, including when repeatedly called with the same buffers.
  int filterInto(Float64List points, Uint8List mask) {
    final length = points.length;
    final n = length >> 1;
    if (length.isOdd || mask.length < n) {
      throw ArgumentError('Expected pairs and one output byte per point');
    }
    if (!_present) {
      mask.fillRange(0, n, 0);
      return 0;
    }
    // One loop for each mode, which reads each coordinate that it tests once.
    final a = _x0;
    final b = _y0;
    final c = _x1;
    final d = _y1;
    var count = 0;
    switch (mode) {
      case BrushMode.xy:
        for (var i = 0, j = 0; i < length; i += 2, j++) {
          final x = points[i];
          final y = points[i + 1];
          final m = x >= a && x <= c && y >= b && y <= d ? 1 : 0;
          mask[j] = m;
          count += m;
        }
      case BrushMode.x:
        for (var i = 0, j = 0; i < length; i += 2, j++) {
          final x = points[i];
          final m = x >= a && x <= c ? 1 : 0;
          mask[j] = m;
          count += m;
        }
      case BrushMode.y:
        for (var i = 1, j = 0; i < length; i += 2, j++) {
          final y = points[i];
          final m = y >= b && y <= d ? 1 : 0;
          mask[j] = m;
          count += m;
        }
    }
    return count;
  }

  // DIVERGES(d3-brush): adapt-brush-native, rect geometry, not a DOM hit test.
  /// Hit-tests the rectangles that brush.js draws, the topmost first: the
  /// handles, the selection, then the overlay of the extent.
  ///
  /// A handle reaches `handleSize / 2` past its selection edge, and the
  /// handles and the selection can lie outside the extent, as upstream. A
  /// rectangle with no width or height is hit nowhere, as an SVG rect of zero
  /// size: a `handleSize` of 0 has no handles.
  @pragma('vm:prefer-inline')
  BrushHandle hitTest(double x, double y) {
    if (!x.isFinite || !y.isFinite) return BrushHandle.none;
    if (_present) {
      // Double operands avoid num-to-double calls on dart2wasm.
      final h = handleSize / 2.0;
      if (h > 0.0) {
        // The handles and the selection lie in the selection grown by h.
        if (x >= _x0 - h && x <= _x1 + h && y >= _y0 - h && y <= _y1 + h) {
          final w = mode != BrushMode.y && (x - _x0).abs() <= h;
          final e = mode != BrushMode.y && (x - _x1).abs() <= h;
          final n = mode != BrushMode.x && (y - _y0).abs() <= h;
          final s = mode != BrushMode.x && (y - _y1).abs() <= h;
          // The order of the handles of brush.js, the last on top: n, w,
          // e, s, nw, ne, sw, se.
          if (s) {
            if (e) return BrushHandle.se;
            return w ? BrushHandle.sw : BrushHandle.s;
          }
          if (n) {
            if (e) return BrushHandle.ne;
            return w ? BrushHandle.nw : BrushHandle.n;
          }
          if (e) return BrushHandle.e;
          if (w) return BrushHandle.w;
          // The handles cover a selection of zero size, so this test needs
          // no size check.
          if (x >= _x0 && x <= _x1 && y >= _y0 && y <= _y1) {
            return BrushHandle.selection;
          }
        }
      } else if (x >= _x0 &&
          x <= _x1 &&
          y >= _y0 &&
          y <= _y1 &&
          _x0 < _x1 &&
          _y0 < _y1) {
        return BrushHandle.selection;
      }
    }
    final extent = _extent;
    if (x < extent.x0 || x > extent.x1 || y < extent.y0 || y > extent.y1) {
      return BrushHandle.none;
    }
    return extent.x0 < extent.x1 && extent.y0 < extent.y1
        ? BrushHandle.overlay
        : BrushHandle.none;
  }

  bool _active = false;
  BrushHandle _handle = BrushHandle.none;
  BrushGestureMode _gesture = BrushGestureMode.handle;
  // The pointer at the gesture start, point0 of upstream.
  double _px = 0;
  double _py = 0;
  // The anchors w0, n0, e0 and s0 of upstream.
  double _a = 0;
  double _b = 0;
  double _c = 0;
  double _d = 0;
  // The w1, n1, e1, s1, dx and dy of the last move step. The modifier keys
  // derive the anchors from them, as upstream.
  double _a1 = 0;
  double _b1 = 0;
  double _c1 = 0;
  double _d1 = 0;
  double _dx = 0;
  double _dy = 0;
  // The selection of started() in brush.js: the selection read before the
  // locks of the last move step that found one. A move step compares with it,
  // and the Shift lock reads it, also after a listener clears the selection.
  double _selW = 0;
  double _selN = 0;
  double _selE = 0;
  double _selS = 0;
  double _currentX = 0;
  double _currentY = 0;
  int _sx = 0;
  int _sy = 0;
  int _lock = 0;
  bool _shift = false;
  // keyModifiers at the gesture start, and the modifier keys reported last.
  bool _keys = false;
  // The number of the last gesture that handlePointerDown began.
  int _gestureId = 0;
  bool _altKey = false;
  bool _shiftKey = false;
  bool _spaceKey = false;

  /// Whether a pointer gesture is active.
  bool get isActive => _active;

  /// Current handle, including flips when crossing the opposite edge.
  BrushHandle get activeHandle => _handle;

  /// The mode of the active gesture, as the upstream `mode` of `started`:
  /// it follows Alt and Space (brush.js:340, 520, 529, 553, 563, 567). Read
  /// it while [isActive].
  BrushGestureMode get gestureMode => _gesture;

  /// [keyModifiers] as the active gesture read it at its start, the `keys` of
  /// upstream `started`: the gesture takes the modifier keys only when it is
  /// true, as upstream adds its key listeners at the start of a gesture
  /// (brush.js:403-405). A host reads it in place of [keyModifiers] while
  /// [isActive].
  bool get gestureKeyModifiers => _keys;

  // DIVERGES(d3-brush): adapt-brush-native, a number for each gesture.
  /// The number of the last gesture that [handlePointerDown] began; each
  /// accepted pointer down takes the next number. A host that begins a
  /// gesture reads it then, and owns that gesture while [isActive] and the
  /// number stays: an app that ends the gesture by [handlePointerCancel],
  /// [handlePointerUp] or [dispose] ends it for the host too, as upstream
  /// binds the listeners of each gesture to that gesture (brush.js:396-405).
  int get gestureId => _gestureId;

  // max(lo, min(hi, v)) of upstream: lo wins when lo > hi, as for a selection
  // larger than the extent.
  static double _clamp(double v, double lo, double hi) {
    final m = v > hi ? hi : v;
    return m < lo ? lo : m;
  }

  /// Begins a gesture, returning whether the input was accepted.
  bool handlePointerDown(double x, double y, {BrushInput? sourceEvent}) {
    final input = sourceEvent ?? BrushInput(x: x, y: y);
    // DIVERGES(d3-brush): adapt-brush-native, one gesture for each behavior.
    if (_active ||
        (!touchable && input.kind == BrushPointerKind.touch) ||
        !filter(input)) {
      return false;
    }
    var hit = hitTest(x, y);
    if (hit == BrushHandle.none) return false;
    // brush.js reads the selection before its interrupt: a listener of the
    // interrupt that moves the selection does not move the anchors.
    var a = _x0;
    var b = _y0;
    var c = _x1;
    var d = _y1;
    interrupt();
    if (_active) {
      // A listener of the interrupt began a gesture. As in brush.js, where
      // the emitter of this gesture replaces its emitter, this gesture takes
      // the pointer and that one never ends.
      _active = false;
      _owners--;
    }
    _beforestart();
    _keys = keyModifiers;
    if (_keys && input.meta) hit = BrushHandle.overlay;
    _active = true;
    _gestureId++;
    _handle = hit;
    _px = x;
    _py = y;
    _lock = 0;
    _currentX = x;
    _currentY = y;
    _sx = mode == BrushMode.y
        ? 0
        : switch (hit) {
            BrushHandle.n || BrushHandle.s => 0,
            BrushHandle.w || BrushHandle.nw || BrushHandle.sw => -1,
            _ => 1,
          };
    _sy = mode == BrushMode.x
        ? 0
        : switch (hit) {
            BrushHandle.e || BrushHandle.w => 0,
            BrushHandle.n || BrushHandle.nw || BrushHandle.ne => -1,
            _ => 1,
          };
    _gesture = hit == BrushHandle.selection
        ? BrushGestureMode.drag
        : _keys && input.alt
        ? BrushGestureMode.center
        : BrushGestureMode.handle;
    _shift = _keys && input.shift && _sx != 0 && _sy != 0;
    // A mousedown of upstream reports Alt and Shift, not Space.
    _altKey = input.alt;
    _shiftKey = input.shift;
    _spaceKey = false;
    if (hit == BrushHandle.overlay) {
      a = mode == BrushMode.y ? extent.x0 : x;
      b = mode == BrushMode.x ? extent.y0 : y;
      c = mode == BrushMode.y ? extent.x1 : x;
      d = mode == BrushMode.x ? extent.y1 : y;
      _set(a, b, c, d);
    }
    _a = _a1 = _selW = a;
    _b = _b1 = _selN = b;
    _c = _c1 = _selE = c;
    _d = _d1 = _selS = d;
    _dx = 0;
    _dy = 0;
    _start(input, _gesture);
    return true;
  }

  /// Updates a gesture. Unchanged positions emit no brush event.
  void handlePointerMove(double x, double y, {BrushInput? sourceEvent}) {
    if (!_active || !x.isFinite || !y.isFinite) return;
    if (_shift && _lock == 0) {
      _lock = (x - _currentX).abs() > (y - _currentY).abs() ? 2 : 1;
    }
    _currentX = x;
    _currentY = y;
    _move(sourceEvent);
  }

  // The move step of upstream, from the pointer, the anchors and the gesture
  // mode. A modifier key runs it with no pointer change. Inlined in the
  // pointer path: 7.35 to 6.95 ns per move in the AOT bench.
  @pragma('vm:prefer-inline')
  void _move(BrushInput? sourceEvent) {
    var dx = _currentX - _px;
    var dy = _currentY - _py;
    var a = _a;
    var b = _b;
    var c = _c;
    var d = _d;
    switch (_gesture) {
      case BrushGestureMode.drag || BrushGestureMode.space:
        if (_sx != 0) {
          dx = _clamp(dx, extent.x0 - a, extent.x1 - c);
          a += dx;
          c += dx;
        }
        if (_sy != 0) {
          dy = _clamp(dy, extent.y0 - b, extent.y1 - d);
          b += dy;
          d += dy;
        }
      case BrushGestureMode.handle:
        if (_sx < 0) {
          dx = _clamp(dx, extent.x0 - a, extent.x1 - a);
          a += dx;
        } else if (_sx > 0) {
          dx = _clamp(dx, extent.x0 - c, extent.x1 - c);
          c += dx;
        }
        if (_sy < 0) {
          dy = _clamp(dy, extent.y0 - b, extent.y1 - b);
          b += dy;
        } else if (_sy > 0) {
          dy = _clamp(dy, extent.y0 - d, extent.y1 - d);
          d += dy;
        }
      case BrushGestureMode.center:
        if (_sx != 0) {
          a = _clamp(a - dx * _sx, extent.x0, extent.x1);
          c = _clamp(c + dx * _sx, extent.x0, extent.x1);
        }
        if (_sy != 0) {
          b = _clamp(b - dy * _sy, extent.y0, extent.y1);
          d = _clamp(d + dy * _sy, extent.y0, extent.y1);
        }
    }
    _dx = dx;
    _dy = dy;
    if (c < a) {
      final t = a;
      a = c;
      c = t;
      final t0 = _a;
      _a = _c;
      _c = t0;
      _sx = -_sx;
      _handle = switch (_handle) {
        BrushHandle.e => BrushHandle.w,
        BrushHandle.w => BrushHandle.e,
        BrushHandle.ne => BrushHandle.nw,
        BrushHandle.nw => BrushHandle.ne,
        BrushHandle.se => BrushHandle.sw,
        BrushHandle.sw => BrushHandle.se,
        _ => _handle,
      };
    }
    if (d < b) {
      final t = b;
      b = d;
      d = t;
      final t0 = _b;
      _b = _d;
      _d = t0;
      _sy = -_sy;
      _handle = switch (_handle) {
        BrushHandle.n => BrushHandle.s,
        BrushHandle.s => BrushHandle.n,
        BrushHandle.ne => BrushHandle.se,
        BrushHandle.se => BrushHandle.ne,
        BrushHandle.nw => BrushHandle.sw,
        BrushHandle.sw => BrushHandle.nw,
        _ => _handle,
      };
    }
    // Refresh the selection here, as brush.js does before the locks and
    // comparison; keep these loads and stores out of the geometry above.
    if (_present) {
      _selW = _x0;
      _selN = _y0;
      _selE = _x1;
      _selS = _y1;
    }
    if (_lock == 1) {
      a = _selW;
      c = _selE;
    }
    if (_lock == 2) {
      b = _selN;
      d = _selS;
    }
    _a1 = a;
    _b1 = b;
    _c1 = c;
    _d1 = d;
    if (a == _selW && b == _selN && c == _selE && d == _selS) return;
    _set(a, b, c, d);
    _emit(BrushEventType.brush, sourceEvent, _gesture);
  }

  // DIVERGES(d3-brush): adapt-brush-native, key reports replace key listeners.
  /// Reports the modifier keys that are down during a gesture.
  ///
  /// Each key that changed since the last report, or since the pointer down,
  /// acts as one keydown or keyup of upstream, in the order Shift, Alt, Space:
  /// Alt resizes about the center, Space translates, and a Shift release ends
  /// the axis lock. The pointer down reports Alt and Shift, as a mousedown of
  /// upstream does, but not Space: a Space that is down then acts at its next
  /// report, as the key repeat of a browser does. Each brush event of a switch
  /// carries [sourceEvent], the key input, as upstream carries the key event.
  void handleModifiers({
    bool alt = false,
    bool shift = false,
    bool space = false,
    BrushInput? sourceEvent,
  }) {
    if (!_active || !_keys) return;
    if (shift != _shiftKey) {
      _shiftKey = shift;
      if (shift) {
        _keydowned(_BrushKey.shift, sourceEvent);
      } else {
        _keyupped(_BrushKey.shift, alt, sourceEvent);
      }
    }
    if (!_active) return;
    if (alt != _altKey) {
      _altKey = alt;
      if (alt) {
        _keydowned(_BrushKey.alt, sourceEvent);
      } else {
        _keyupped(_BrushKey.alt, alt, sourceEvent);
      }
    }
    if (!_active) return;
    if (space != _spaceKey) {
      _spaceKey = space;
      if (space) {
        _keydowned(_BrushKey.space, sourceEvent);
      } else {
        _keyupped(_BrushKey.space, alt, sourceEvent);
      }
    }
  }

  // The keydowned listener of upstream.
  void _keydowned(_BrushKey key, BrushInput? sourceEvent) {
    switch (key) {
      case _BrushKey.shift:
        _shift = _sx != 0 && _sy != 0;
      case _BrushKey.alt:
        if (_gesture == BrushGestureMode.handle) {
          if (_sx != 0) {
            _c = _c1 - _dx * _sx;
            _a = _a1 + _dx * _sx;
          }
          if (_sy != 0) {
            _d = _d1 - _dy * _sy;
            _b = _b1 + _dy * _sy;
          }
          _gesture = BrushGestureMode.center;
          _move(sourceEvent);
        }
      case _BrushKey.space:
        if (_gesture == BrushGestureMode.handle ||
            _gesture == BrushGestureMode.center) {
          if (_sx < 0) {
            _c = _c1 - _dx;
          } else if (_sx > 0) {
            _a = _a1 - _dx;
          }
          if (_sy < 0) {
            _d = _d1 - _dy;
          } else if (_sy > 0) {
            _b = _b1 - _dy;
          }
          _gesture = BrushGestureMode.space;
          _move(sourceEvent);
        }
    }
  }

  // The keyupped listener of upstream; [altKey] is event.altKey.
  void _keyupped(_BrushKey key, bool altKey, BrushInput? sourceEvent) {
    switch (key) {
      case _BrushKey.shift:
        if (_shift) {
          _lock = 0;
          _shift = false;
          _move(sourceEvent);
        }
      case _BrushKey.alt:
        if (_gesture == BrushGestureMode.center) {
          if (_sx < 0) {
            _c = _c1;
          } else if (_sx > 0) {
            _a = _a1;
          }
          if (_sy < 0) {
            _d = _d1;
          } else if (_sy > 0) {
            _b = _b1;
          }
          _gesture = BrushGestureMode.handle;
          _move(sourceEvent);
        }
      case _BrushKey.space:
        if (_gesture == BrushGestureMode.space) {
          if (altKey) {
            if (_sx != 0) {
              _c = _c1 - _dx * _sx;
              _a = _a1 + _dx * _sx;
            }
            if (_sy != 0) {
              _d = _d1 - _dy * _sy;
              _b = _b1 + _dy * _sy;
            }
            _gesture = BrushGestureMode.center;
          } else {
            if (_sx < 0) {
              _c = _c1;
            } else if (_sx > 0) {
              _a = _a1;
            }
            if (_sy < 0) {
              _d = _d1;
            } else if (_sy > 0) {
              _b = _b1;
            }
            _gesture = BrushGestureMode.handle;
          }
          _move(sourceEvent);
        }
    }
  }

  /// Ends a gesture; a zero-area selection becomes null, as upstream. While an
  /// animated move runs in the lifecycle of the gesture, its end emits end.
  void handlePointerUp({BrushInput? sourceEvent}) {
    if (!_active) return;
    _active = false;
    _handle = BrushHandle.none;
    if (_x0 == _x1 || _y0 == _y1) {
      _present = false;
      _snapshot = null;
    }
    // An end listener can begin the next gesture.
    _end(sourceEvent, _gesture);
  }

  /// Cancels input ownership, preserving the last nonempty selection.
  void handlePointerCancel({BrushInput? sourceEvent}) =>
      handlePointerUp(sourceEvent: sourceEvent);

  /// Translates with arrow-key deltas, preserving size and clamping to extent.
  void nudge(double dx, double dy, {BrushInput? sourceEvent}) {
    if (!_present || !dx.isFinite || !dy.isFinite) return;
    final tx = mode == BrushMode.y
        ? 0.0
        : _clamp(dx, extent.x0 - _x0, extent.x1 - _x1);
    final ty = mode == BrushMode.x
        ? 0.0
        : _clamp(dy, extent.y0 - _y0, extent.y1 - _y1);
    move(switch (mode) {
      BrushMode.xy => BrushSelection2D(_x0 + tx, _y0 + ty, _x1 + tx, _y1 + ty),
      BrushMode.x => BrushSelection1D(_x0 + tx, _x1 + tx),
      BrushMode.y => BrushSelection1D(_y0 + ty, _y1 + ty),
    }, sourceEvent: sourceEvent);
  }

  /// Stops timers and active input. Registered listeners remain attached.
  void dispose() {
    interrupt();
    handlePointerCancel();
  }
}

// The modifier keys of the keydowned and keyupped listeners of upstream.
enum _BrushKey() {
  shift,
  alt,
  space,
}

// The states of a schedule, d3-transition src/transition/schedule.js:7-13.
enum _TransitionState() {
  created,
  scheduled,
  starting,
  started,
  running,
  ending,
  ended,
}

// DIVERGES(d3-brush): adapt-brush-transition, a duration is a transition.
// An animated move: the schedule of d3-transition src/transition/schedule.js
// with a delay of 0, and the start, interrupt, end and tween listeners of
// brush.move (brush.js:233-255). It runs on the d3-timer queue.
final class _BrushTransition(
  final BrushBehavior _brush,
  final int _id,
  final BrushSelection? _value,
  final double _duration,
  final EaseFunction _ease,
  final BrushInput? _sourceEvent,
) {
  this {
    _timer.restart(_schedule, 0, _time);
  }

  // The time of selection.transition(), and the timer of the schedule.
  final double _time = now();
  final D3Timer _timer = D3Timer();
  _TransitionState _state = _TransitionState.created;
  bool _tween = false;
  late final double Function(double t) _ix0;
  late final double Function(double t) _iy0;
  late final double Function(double t) _ix1;
  late final double Function(double t) _iy1;

  // schedule.js:61-67: the first frame starts the move.
  void _schedule(double elapsed) {
    _state = _TransitionState.scheduled;
    _timer.restart(_start, 0, _time);
    _start(elapsed);
  }

  // schedule.js:69-118.
  void _start(double elapsed) {
    if (_state != _TransitionState.scheduled) {
      // An error ended the frame of the start before the first tick: stop, as
      // upstream does, and end the lifecycle that the start began.
      final began = _state == _TransitionState.started;
      _stop();
      if (began) _brush._end(null);
      return;
    }
    for (final other in List.of(_brush._transitions)) {
      if (identical(other, this) || other._state == _TransitionState.ended) {
        continue;
      }
      // A move that started in this frame ticks once first (d3-transition#54).
      if (other._state == _TransitionState.started) {
        timeout(_start);
        return;
      }
      if (other._state == _TransitionState.running) {
        other._stop();
        _brush._end(null);
      } else if (other._id < _id) {
        other._stop();
      }
      if (_state != _TransitionState.scheduled) return;
    }
    // The first tick comes at the end of this frame (schedule.js:97-106).
    timeout((_) {
      if (_state == _TransitionState.started) {
        _state = _TransitionState.running;
        _timer.restart(_tick, 0, _time);
        _tick(elapsed);
      }
    });
    _state = _TransitionState.starting;
    _brush._beforestart();
    var started = false;
    try {
      _brush._start(_sourceEvent);
      started = true;
    } finally {
      // DIVERGES(d3-brush): adapt-brush-transition, a throwing start ends it.
      if (!started && _state == _TransitionState.starting) {
        _stop();
        _brush._end(null);
      }
    }
    if (_state != _TransitionState.starting) return;
    _state = _TransitionState.started;
    // The tween reads the selection now. A move to or from null sets the end
    // selection at once and has no tween (brush.js:254).
    final brush = _brush;
    final value = _value;
    if (!brush._present || value == null) {
      brush
        .._assign(value)
        .._emit(BrushEventType.brush, _sourceEvent);
      return;
    }
    final (x0, y0, x1, y1) = switch (value) {
      BrushSelection2D() => (value.x0, value.y0, value.x1, value.y1),
      BrushSelection1D() when brush.mode == BrushMode.x => (
        value.v0,
        brush.extent.y0,
        value.v1,
        brush.extent.y1,
      ),
      BrushSelection1D() => (
        brush.extent.x0,
        value.v0,
        brush.extent.x1,
        value.v1,
      ),
    };
    _ix0 = interpolateNumber(brush._x0, x0);
    _iy0 = interpolateNumber(brush._y0, y0);
    _ix1 = interpolateNumber(brush._x1, x1);
    _iy1 = interpolateNumber(brush._y1, y1);
    _tween = true;
  }

  // schedule.js:120-136. The move stops before its end event, so a listener
  // of the end cannot interrupt it again.
  void _tick(double elapsed) {
    final double t;
    if (elapsed < _duration) {
      t = _ease(elapsed / _duration);
    } else {
      _state = _TransitionState.ending;
      t = 1;
    }
    try {
      if (_tween) {
        // DIVERGES(d3-brush): adapt-brush-transition, the sourceEvent of move.
        _brush
          .._set(_ix0(t), _iy0(t), _ix1(t), _iy1(t))
          .._emit(BrushEventType.brush, _sourceEvent);
      }
    } finally {
      // DIVERGES(d3-brush): adapt-brush-transition, a throw still ends it.
      if (_state == _TransitionState.ending) {
        _stop();
        _brush._end(_sourceEvent);
      }
    }
  }

  // schedule.js:138-144.
  void _stop() {
    _state = _TransitionState.ended;
    _timer.stop();
    _brush._transitions.remove(this);
  }
}
