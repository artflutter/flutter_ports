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
}

/// An immutable selection snapshot, either an interval or a rectangle.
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
}

/// Creates a two-dimensional brush.
BrushBehavior brush() => BrushBehavior();

/// Creates a horizontal brush.
BrushBehavior brushX() => BrushBehavior(mode: BrushMode.x);

/// Creates a vertical brush.
BrushBehavior brushY() => BrushBehavior(mode: BrushMode.y);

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
  // The parameter initializes a validating setter, not a stored field.
  // ignore: use_declaring_parameters
  BrushExtent extent = const BrushExtent(0, 0, 1, 1),
}) {
  /// Creates a behavior with a validated extent and fixed axis mode.
  this {
    this.extent = extent;
  }

  BrushExtent _extent = const BrushExtent(0, 0, 1, 1);

  /// Interactive bounds. Changing them does not implicitly move the selection.
  BrushExtent get extent => _extent;
  set extent(BrushExtent value) {
    if (!value.x0.isFinite ||
        !value.y0.isFinite ||
        !value.x1.isFinite ||
        !value.y1.isFinite ||
        value.x0 > value.x1 ||
        value.y0 > value.y1) {
      throw ArgumentError.value(value, 'extent', 'must be finite and ordered');
    }
    _extent = value;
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

  /// Typed input filter; the default rejects Control and non-primary buttons.
  bool Function(BrushInput) filter = _defaultFilter;
  static bool _defaultFilter(BrushInput event) =>
      !event.ctrl && event.button == 0;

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

  void _emit(
    BrushEventType type,
    BrushInput? input, [
    BrushGestureMode? gesture,
  ]) {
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

  void _assign(BrushSelection? value) {
    if (value == null) {
      _present = false;
      _snapshot = null;
      return;
    }
    switch (value) {
      case BrushSelection2D():
        if (mode != BrushMode.xy) {
          throw ArgumentError('An axis brush needs BrushSelection1D');
        }
        _validate(value.x0, value.y0, value.x1, value.y1);
        _set(value.x0, value.y0, value.x1, value.y1);
      case BrushSelection1D():
        if (mode == BrushMode.xy) {
          throw ArgumentError('A 2D brush needs BrushSelection2D');
        }
        _validate(value.v0, 0, value.v1, 0);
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

  timers.D3Timer? _timer;
  bool _animating = false;
  int _epoch = 0;
  int _moveDepth = 0;

  /// Stops an animated movement, emitting its final end event.
  void interrupt() {
    _epoch++;
    _timer?.stop();
    _timer = null;
    if (_animating) {
      _animating = false;
      _emit(BrushEventType.end, null);
    }
  }

  /// Moves programmatically, emitting start, brush and end in order.
  /// A positive duration interpolates non-null selections using d3-timer.
  void move(
    BrushSelection? value, {
    BrushInput? sourceEvent,
    double duration = 0,
  }) {
    if (!duration.isFinite || duration < 0) {
      throw ArgumentError.value(duration, 'duration');
    }
    final old = selection;
    final a = _x0;
    final b = _y0;
    final c = _x1;
    final d = _y1;
    _assign(value); // Validate before interrupting an existing animation.
    final ta = _x0;
    final tb = _y0;
    final tc = _x1;
    final td = _y1;
    _assign(old);
    interrupt();
    _assign(value);
    if (duration > 0 && old != null && value != null) {
      _assign(old);
      final ix0 = interpolateNumber(a, ta);
      final iy0 = interpolateNumber(b, tb);
      final ix1 = interpolateNumber(c, tc);
      final iy1 = interpolateNumber(d, td);
      _animating = true;
      final epoch = _epoch;
      _emit(BrushEventType.start, sourceEvent);
      if (epoch != _epoch) return;
      _timer = timers.timer((elapsed) {
        if (epoch != _epoch) return;
        final t = math.min<double>(1, elapsed / duration);
        _set(ix0(t), iy0(t), ix1(t), iy1(t));
        _emit(BrushEventType.brush, sourceEvent);
        if (epoch != _epoch) return;
        if (t == 1) {
          _timer?.stop();
          _timer = null;
          _animating = false;
          _emit(BrushEventType.end, sourceEvent);
        }
      });
    } else {
      final nested = _active || _moveDepth > 0;
      _moveDepth++;
      try {
        _emit(
          nested ? BrushEventType.brush : BrushEventType.start,
          sourceEvent,
        );
        _emit(BrushEventType.brush, sourceEvent);
      } finally {
        _moveDepth--;
        if (!nested) _emit(BrushEventType.end, sourceEvent);
      }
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
    if (points.length.isOdd || mask.length < points.length ~/ 2) {
      throw ArgumentError('Expected pairs and one output byte per point');
    }
    var count = 0;
    final useX = mode != BrushMode.y;
    final useY = mode != BrushMode.x;
    final a = _x0;
    final b = _y0;
    final c = _x1;
    final d = _y1;
    for (var i = 0, j = 0; i < points.length; i += 2, j++) {
      final selected =
          _present &&
          (!useX || points[i] >= a && points[i] <= c) &&
          (!useY || points[i + 1] >= b && points[i + 1] <= d);
      mask[j] = selected ? 1 : 0;
      if (selected) count++;
    }
    return count;
  }

  /// Hit-tests handles before the selection, then the creation overlay.
  BrushHandle hitTest(double x, double y) {
    if (!x.isFinite ||
        !y.isFinite ||
        x < extent.x0 ||
        x > extent.x1 ||
        y < extent.y0 ||
        y > extent.y1) {
      return BrushHandle.none;
    }
    if (_present) {
      final h = handleSize / 2;
      final w = mode != BrushMode.y && (x - _x0).abs() <= h;
      final e = mode != BrushMode.y && (x - _x1).abs() <= h;
      final n = mode != BrushMode.x && (y - _y0).abs() <= h;
      final s = mode != BrushMode.x && (y - _y1).abs() <= h;
      if (s && e) return BrushHandle.se;
      if (s && w) return BrushHandle.sw;
      if (n && e) return BrushHandle.ne;
      if (n && w) return BrushHandle.nw;
      if (x >= _x0 - h && x <= _x1 + h) {
        if (s) return BrushHandle.s;
        if (n) return BrushHandle.n;
      }
      if (y >= _y0 - h && y <= _y1 + h) {
        if (e) return BrushHandle.e;
        if (w) return BrushHandle.w;
      }
      if (x >= _x0 && x <= _x1 && y >= _y0 && y <= _y1) {
        return BrushHandle.selection;
      }
    }
    return BrushHandle.overlay;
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
  double _currentX = 0;
  double _currentY = 0;
  int _sx = 0;
  int _sy = 0;
  int _lock = 0;
  bool _shift = false;
  // keyModifiers at the gesture start, and the modifier keys reported last.
  bool _keys = false;
  bool _altKey = false;
  bool _shiftKey = false;
  bool _spaceKey = false;

  /// Whether a pointer gesture is active.
  bool get isActive => _active;

  /// Current handle, including flips when crossing the opposite edge.
  BrushHandle get activeHandle => _handle;

  // max(lo, min(hi, v)) of upstream: lo wins when lo > hi, as for a selection
  // larger than the extent.
  static double _clamp(double v, double lo, double hi) {
    final m = v > hi ? hi : v;
    return m < lo ? lo : m;
  }

  /// Begins a gesture, returning whether the input was accepted.
  bool handlePointerDown(double x, double y, {BrushInput? sourceEvent}) {
    final input = sourceEvent ?? BrushInput(x: x, y: y);
    if (_active || !filter(input)) return false;
    var hit = hitTest(x, y);
    if (hit == BrushHandle.none) return false;
    interrupt();
    _keys = keyModifiers;
    if (_keys && input.meta) hit = BrushHandle.overlay;
    _active = true;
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
      _set(
        mode == BrushMode.y ? extent.x0 : x,
        mode == BrushMode.x ? extent.y0 : y,
        mode == BrushMode.y ? extent.x1 : x,
        mode == BrushMode.x ? extent.y1 : y,
      );
    }
    _a = _a1 = _x0;
    _b = _b1 = _y0;
    _c = _c1 = _x1;
    _d = _d1 = _y1;
    _dx = 0;
    _dy = 0;
    _emit(BrushEventType.start, input, _gesture);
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
    if (_lock == 1) {
      a = _x0;
      c = _x1;
    }
    if (_lock == 2) {
      b = _y0;
      d = _y1;
    }
    _a1 = a;
    _b1 = b;
    _c1 = c;
    _d1 = d;
    if (a == _x0 && b == _y0 && c == _x1 && d == _y1) return;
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

  /// Ends a gesture; a zero-area selection becomes null, as upstream.
  void handlePointerUp({BrushInput? sourceEvent}) {
    if (!_active) return;
    _active = false;
    if (_x0 == _x1 || _y0 == _y1) {
      _present = false;
      _snapshot = null;
    }
    _emit(BrushEventType.end, sourceEvent, _gesture);
    _handle = BrushHandle.none;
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
