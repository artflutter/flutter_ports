// Original code, not ported from d3-brush: Flutter integration.

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/d3_brush.dart';
import 'package:flutter_d3_ease_port/d3_ease.dart';

/// Owns a pure brush and exposes immutable selection values to Flutter.
///
/// View lifecycle notifications during build wait until the frame ends.
/// The underlying behavior's event listeners remain synchronous. The
/// controller observes the behavior through a change listener, so a gesture
/// builds no [BrushEvent] unless the app registers an event listener.
final class D3BrushController({BrushBehavior? behavior})
    extends ChangeNotifier
    implements ValueListenable<BrushSelection?> {
  /// Creates a notifier. Ownership of [behavior] transfers to this controller.
  this {
    this.behavior.addChangeListener(_changed);
  }

  /// The pure Dart state machine.
  final BrushBehavior behavior = behavior ?? brush();

  WidgetsBinding? _binding;
  bool _notificationPending = false;
  bool _disposed = false;

  @override
  BrushSelection? get value => behavior.selection;

  void _changed() {
    if (_disposed) return;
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

  /// Moves the brush programmatically, as [BrushBehavior.move]: with a
  /// positive [duration] in milliseconds, [ease] shapes the time of the move,
  /// by default the `easeCubic` of d3-transition.
  void move(
    BrushSelection? selection, {
    double duration = 0,
    EaseFunction ease = easeCubic,
  }) => behavior.move(selection, duration: duration, ease: ease);

  /// Clears the brush.
  void clear() => behavior.clear();

  @override
  void dispose() {
    _disposed = true;
    behavior
      ..removeChangeListener(_changed)
      ..dispose();
    super.dispose();
  }
}

// DIVERGES(d3-brush): adapt-brush-overlay, typed style for the SVG attributes.
/// Immutable colors and widths for a native brush overlay.
///
/// The default is the look of upstream (brush.js:182-203): a `#777` selection
/// at fill opacity 0.3 with a white outline and crisp edges, and invisible
/// handles. Two styles with equal fields are equal, so a style made in a
/// build method repaints nothing when it does not change.
@immutable
final class const BrushStyle({
  /// Selection fill; upstream `#777` at `fill-opacity` 0.3.
  final Color fill = const Color.fromRGBO(0x77, 0x77, 0x77, 0.3),

  /// Selection outline; upstream `#fff`.
  final Color border = const Color(0xFFFFFFFF),

  /// Handle fill. Transparent by default, as upstream: the handles are
  /// invisible hit regions. Another color paints the handle regions once,
  /// under the outline.
  final Color handle = const Color(0x00000000),

  /// Outline width in logical pixels; 0 draws no outline.
  final double borderWidth = 1,

  /// Whether the selection is drawn with no anti-aliasing, as upstream
  /// `shape-rendering: crispEdges`.
  final bool crispEdges = true,
}) {
  /// Creates brush styling.
  this;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrushStyle &&
          other.fill == fill &&
          other.border == border &&
          other.handle == handle &&
          other.borderWidth == borderWidth &&
          other.crispEdges == crispEdges;

  @override
  int get hashCode =>
      Object.hash(fill, border, handle, borderWidth, crispEdges);

  @override
  String toString() {
    final width =
        borderWidth == borderWidth.truncateToDouble() &&
            borderWidth.abs() < 9007199254740992
        ? borderWidth.toInt().toString()
        : borderWidth.toString();
    return 'BrushStyle(fill: $fill, border: $border, handle: $handle, '
        'borderWidth: $width, crispEdges: $crispEdges)';
  }
}

// DIVERGES(d3-brush): adapt-brush-overlay, Canvas rects for the SVG rects.
/// Direct Canvas overlay; Paint objects are retained between frames.
///
/// As upstream, the selection is one filled and stroked rectangle, and a
/// selection of zero width or height draws nothing. A visible
/// [BrushStyle.handle] paints the union of the handle regions once, before
/// the outline, so the outline stays visible.
final class D3BrushPainter({
  /// Source of selection geometry.
  required final D3BrushController controller,

  /// Appearance of the overlay.
  final BrushStyle style = const BrushStyle(),
}) extends CustomPainter {
  /// Creates a painter driven solely by [controller] notifications.
  this : super(repaint: controller);

  final Paint _fill = Paint()
    ..color = style.fill
    ..isAntiAlias = !style.crispEdges;
  final Paint _border = Paint()
    ..color = style.border
    ..style = PaintingStyle.stroke
    ..strokeWidth = style.borderWidth
    ..isAntiAlias = !style.crispEdges;
  final Paint _handle = Paint()..color = style.handle;
  final bool _paintsBorder = style.borderWidth > 0;
  final bool _paintsHandles = style.handle.a != 0;

  /// Paints the union of the handle rects of brush.js:268-273. The four
  /// edge handles cover the corner handles, so the union is the selection
  /// grown by half the size, less the selection shrunk by half the size.
  void _paintHandles(
    Canvas canvas,
    BrushMode mode,
    double size,
    double a,
    double b,
    double c,
    double d,
  ) {
    final h = size / 2;
    switch (mode) {
      case BrushMode.xy:
        if (c - a > size && d - b > size) {
          // A frame: one stroked rect, with square corners.
          _handle
            ..style = PaintingStyle.stroke
            ..strokeWidth = size;
          canvas.drawRect(Rect.fromLTRB(a, b, c, d), _handle);
          return;
        }
      case BrushMode.x:
        if (c - a > size) {
          _handle.style = PaintingStyle.fill;
          canvas
            ..drawRect(Rect.fromLTRB(a - h, b - h, a + h, d + h), _handle)
            ..drawRect(Rect.fromLTRB(c - h, b - h, c + h, d + h), _handle);
          return;
        }
      case BrushMode.y:
        if (d - b > size) {
          _handle.style = PaintingStyle.fill;
          canvas
            ..drawRect(Rect.fromLTRB(a - h, b - h, c + h, b + h), _handle)
            ..drawRect(Rect.fromLTRB(a - h, d - h, c + h, d + h), _handle);
          return;
        }
    }
    // The handles overlap: their union is the grown rect.
    _handle.style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTRB(a - h, b - h, c + h, d + h), _handle);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final brush = controller.behavior;
    if (!brush.hasSelection) return;
    final a = brush.x0;
    final b = brush.y0;
    final c = brush.x1;
    final d = brush.y1;
    // An SVG rect of zero width or height renders nothing.
    final selection = c > a && d > b ? Rect.fromLTRB(a, b, c, d) : null;
    if (selection != null) canvas.drawRect(selection, _fill);
    if (_paintsHandles && brush.handleSize > 0) {
      _paintHandles(canvas, brush.mode, brush.handleSize, a, b, c, d);
    }
    if (selection != null && _paintsBorder) {
      canvas.drawRect(selection, _border);
    }
  }

  @override
  bool shouldRepaint(D3BrushPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.style != style;
}

/// Native mouse/touch brushing with keyboard focus and repaint-only overlays.
///
/// Until the app sets [BrushBehavior.extent], the extent is the laid-out size
/// of the view and follows it, as upstream defaults to the size of the SVG
/// element; an extent that the app sets stays, in the child's local
/// coordinates.
///
/// A mouse shows the cursors of upstream: a crosshair over the empty extent,
/// a move cursor over the selection and a resize cursor over each handle.
/// During a gesture, the cursor of its handle follows the flips, and Space
/// shows the move cursor. The cursor changes only when its kind changes, with
/// no rebuild of the view.
///
/// The view claims the gesture arena only for a pointer that the brush
/// accepts. A pointer that it rejects (the [BrushBehavior.filter],
/// [BrushBehavior.touchable], outside the rects of the brush, a second
/// pointer) stays
/// with the other gestures, so a parent scroll view still scrolls.
///
/// During a gesture, only Shift, Alt and Space act, and only when
/// [BrushBehavior.keyModifiers] was true at its start, as upstream: the view
/// reads them from [HardwareKeyboard], so they work without focus. With
/// focus and no gesture, the arrow keys nudge the selection and Escape,
/// Delete and Backspace clear it; with no selection, the keys pass on. A
/// mouse down takes focus, as a browser mousedown does; another pointer takes
/// it only when no widget has it, so a text field keeps its focus. Removing
/// the view or giving it another controller ends only its own gesture, so
/// views that share a controller do not end each other's gestures. When the
/// app ends the gesture of the view (for example by
/// [BrushBehavior.handlePointerCancel]) while its pointer is down, the view
/// lets that pointer go: it takes the next pointer, and the old pointer drives
/// no other gesture.
class const D3BrushView({
  /// Selection controller, owned by the caller.
  required final D3BrushController controller,

  /// Plot beneath the brush overlay.
  required final Widget child,

  /// Overlay appearance.
  final BrushStyle style = const BrushStyle(),

  /// Accessible description.
  final String semanticLabel = 'Brush selection',
  super.key,
}) extends StatefulWidget {
  /// Creates the brush interaction surface.
  this;

  @override
  State<D3BrushView> createState() => _D3BrushViewState();
}

// DIVERGES(d3-brush): adapt-brush-native, the view size as the default extent.
/// The stack of the child and the overlay. It gives its laid-out size to
/// [onSize] at each layout.
final class const _HostStack({
  required final void Function(Size size) onSize,
  super.children,
}) extends Stack {
  this : super(fit: StackFit.passthrough);

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderHostStack(
    onSize,
    alignment: alignment,
    textDirection: textDirection ?? Directionality.maybeOf(context),
    fit: fit,
    clipBehavior: clipBehavior,
  );

  @override
  void updateRenderObject(BuildContext context, RenderStack renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderHostStack).onSize = onSize;
  }
}

/// A [RenderStack] that hit-tests a child at its origin with no offset.
///
/// Each mouse move hit-tests the whole tree again for the cursors
/// ([MouseTracker]). A [RenderStack] pushes the offset of each child, so the
/// cursor region and the child each built a new [Matrix4] at each move; here
/// both children are at the origin. The stack handles no event, so it adds no
/// hit-test entry of its own.
final class _RenderHostStack(
  var void Function(Size size) onSize, {
  super.alignment,
  super.textDirection,
  super.fit,
  super.clipBehavior,
}) extends RenderStack {
  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      size.contains(position) && hitTestChildren(result, position: position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final current = child;
      final data = current.parentData! as StackParentData;
      final offset = data.offset;
      final hit = offset.dx == 0 && offset.dy == 0
          ? current.hitTest(result, position: position)
          : result.addWithPaintOffset(
              offset: offset,
              position: position,
              hitTest: (result, transformed) =>
                  current.hitTest(result, position: transformed),
            );
      if (hit) return true;
      child = data.previousSibling;
    }
    return false;
  }
}

class _D3BrushViewState() extends State<D3BrushView> {
  final FocusNode _focus = FocusNode();

  // DIVERGES(d3-brush): adapt-brush-arena, rejected pointers stay with a host.
  /// Claims the gesture arena for the pointer of each gesture that the view
  /// begins, and for no other pointer: the [Listener] of the view adds the
  /// pointer at its down, once the brush accepted it. A [RawGestureDetector]
  /// would add two entries to the hit-test path of each pointer event.
  final EagerGestureRecognizer _arena = EagerGestureRecognizer();

  // The pointer of the gesture that this view began, and its gestureId.
  int? _pointer;
  int _gesture = 0;
  int _button = 0;
  // Read at pointer down and at key events, not at each move.
  bool _alt = false;
  bool _ctrl = false;
  bool _meta = false;
  bool _shift = false;
  bool _space = false;

  /// The keys that change the mode of a gesture: Shift, Alt and Space, as
  /// upstream keydowned and keyupped (brush.js:510-577).
  static final Set<LogicalKeyboardKey> _modifierKeys = {
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.space,
  };

  // DIVERGES(d3-brush): adapt-brush-overlay, system cursors for SVG cursors.
  /// The cursors of brush.js:46-57 as system cursors: precise is the CSS
  /// `crosshair`, and the resize cursors are `ns`, `ew`, `nwse` and `nesw`.
  static MouseCursor _cursorOf(BrushHandle handle) => switch (handle) {
    BrushHandle.none => MouseCursor.defer,
    BrushHandle.overlay => SystemMouseCursors.precise,
    BrushHandle.selection => SystemMouseCursors.move,
    BrushHandle.n || BrushHandle.s => SystemMouseCursors.resizeUpDown,
    BrushHandle.e || BrushHandle.w => SystemMouseCursors.resizeLeftRight,
    BrushHandle.nw ||
    BrushHandle.se => SystemMouseCursors.resizeUpLeftDownRight,
    BrushHandle.ne ||
    BrushHandle.sw => SystemMouseCursors.resizeUpRightDownLeft,
  };

  final ValueNotifier<MouseCursor> _cursor = ValueNotifier(MouseCursor.defer);
  // The region of the cursor of _cursor; null before the first one.
  BrushHandle? _region;
  // The last position of a mouse over the view; NaN when none is over it.
  double _mouseX = double.nan;
  double _mouseY = double.nan;

  /// Sets the cursor at the mouse, as upstream: the cursor of the rect under
  /// it (brush.js:171, 186, 199). During a gesture, the selection and the
  /// handles take no pointer, and the overlay shows the cursor of the handle
  /// of the gesture, which follows the flips and Space (brush.js:390-394,
  /// 469, 476, 530, 569). Outside the extent, the cursor of the content.
  void _updateCursor() {
    final b = widget.controller.behavior;
    final x = _mouseX;
    final y = _mouseY;
    final BrushHandle region;
    if (!b.isActive) {
      region = b.hitTest(x, y);
    } else {
      // Only the overlay of the extent takes the pointer (brush.js:390-391):
      // a handle that reaches past the extent shows no cursor of its own.
      final e = b.extent;
      region =
          x >= e.x0 &&
              x <= e.x1 &&
              y >= e.y0 &&
              y <= e.y1 &&
              e.x0 < e.x1 &&
              e.y0 < e.y1
          ? b.gestureMode == BrushGestureMode.space
                ? BrushHandle.selection
                : b.activeHandle
          : BrushHandle.none;
    }
    // The same region sets nothing: a move in it compares no cursors, and
    // a new cursor rebuilds only the cursor region, not the view.
    if (region == _region) return;
    _region = region;
    _cursor.value = _cursorOf(region);
  }

  /// Records the position of a pointer that shows a cursor, and its cursor.
  void _cursorAt(PointerEvent event) {
    if (event.kind != PointerDeviceKind.mouse &&
        event.kind != PointerDeviceKind.stylus) {
      return;
    }
    _mouseX = event.localPosition.dx;
    _mouseY = event.localPosition.dy;
    _updateCursor();
  }

  void _mouseExit(PointerExitEvent event) {
    _mouseX = double.nan;
    _mouseY = double.nan;
  }

  /// A selection that moves under a mouse at rest changes its cursor, as
  /// a browser updates the cursor of the element under it.
  void _selectionChanged() {
    if (_mouseX.isNaN || widget.controller.behavior.isActive) return;
    _updateCursor();
  }

  Size? _size;

  void _resized(Size size) {
    _size = size;
    widget.controller.behavior.handleResize(size.width, size.height);
  }

  @override
  void initState() {
    super.initState();
    widget.controller._binding = WidgetsBinding.instance;
    widget.controller.addListener(_selectionChanged);
    HardwareKeyboard.instance.addHandler(_keyboard);
  }

  void _readModifiers() {
    final keyboard = HardwareKeyboard.instance;
    _alt = keyboard.isAltPressed;
    _ctrl = keyboard.isControlPressed;
    _meta = keyboard.isMetaPressed;
    _shift = keyboard.isShiftPressed;
    _space = keyboard.isLogicalKeyPressed(LogicalKeyboardKey.space);
  }

  /// Reads the keys during a gesture of this view, with or without focus,
  /// as upstream listens on the window (brush.js:403-405), when
  /// keyModifiers was true at the start of the gesture.
  bool _keyboard(KeyEvent event) {
    final behavior = widget.controller.behavior;
    if (_ownedPointer(behavior) == null) return false;
    _readModifiers();
    if (!behavior.gestureKeyModifiers ||
        !_modifierKeys.contains(event.logicalKey)) {
      return false;
    }
    behavior.handleModifiers(
      alt: _alt,
      shift: _shift,
      space: _space,
      sourceEvent: _keyInput(),
    );
    _updateCursor();
    // Handled, as upstream noevent: the key reaches no text input.
    return true;
  }

  /// Takes focus for the keys of the view. A mouse gesture listens to the
  /// keys, as upstream (brush.js:403-405), and a browser mousedown moves the
  /// focus too. Another pointer takes focus only when no widget has it: a
  /// touch keeps a text field focused and its soft keyboard open.
  void _takeFocus(PointerDownEvent event) {
    if (_focus.hasPrimaryFocus) return;
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null ||
        primary is FocusScopeNode ||
        event.kind == PointerDeviceKind.mouse &&
            widget.controller.behavior.gestureKeyModifiers) {
      _focus.requestFocus();
    }
  }

  /// The pointer of the gesture that this view began, while that gesture is
  /// active. A gesture can end by another path, such as a cancel of the app
  /// or the end of the behavior; then the view lets its pointer go, so that
  /// it takes the next pointer and the old one drives no other gesture.
  int? _ownedPointer(BrushBehavior behavior) {
    final pointer = _pointer;
    if (pointer != null &&
        (!behavior.isActive || behavior.gestureId != _gesture)) {
      _pointer = null;
      return null;
    }
    return pointer;
  }

  /// Ends the gesture of this view, and only that one: views that share
  /// [controller] do not end each other's gestures.
  void _release(D3BrushController controller) {
    if (_ownedPointer(controller.behavior) == null) return;
    _pointer = null;
    controller.behavior.handlePointerCancel();
  }

  /// The DOM `event.button` of the button that went down.
  static int _buttonOf(int buttons) => buttons & kPrimaryButton != 0
      ? 0
      : buttons & kMiddleMouseButton != 0
      ? 1
      : buttons & kSecondaryMouseButton != 0
      ? 2
      : buttons & kBackMouseButton != 0
      ? 3
      : buttons & kForwardMouseButton != 0
      ? 4
      : 0;

  static BrushPointerKind _kindOf(PointerDeviceKind kind) => switch (kind) {
    PointerDeviceKind.mouse => BrushPointerKind.mouse,
    PointerDeviceKind.touch => BrushPointerKind.touch,
    PointerDeviceKind.stylus => BrushPointerKind.stylus,
    PointerDeviceKind.invertedStylus => BrushPointerKind.invertedStylus,
    PointerDeviceKind.trackpad => BrushPointerKind.trackpad,
    PointerDeviceKind.unknown => BrushPointerKind.unknown,
  };

  BrushInput _input(PointerEvent e, int button) => BrushInput(
    x: e.localPosition.dx,
    y: e.localPosition.dy,
    button: button,
    kind: _kindOf(e.kind),
    alt: _alt,
    ctrl: _ctrl,
    meta: _meta,
    shift: _shift,
    space: _space,
  );

  // A key input has no position: the modifiers that _readModifiers read last.
  BrushInput _keyInput() => BrushInput(
    alt: _alt,
    ctrl: _ctrl,
    meta: _meta,
    shift: _shift,
    space: _space,
  );

  @override
  void didUpdateWidget(D3BrushView oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.controller._binding = WidgetsBinding.instance;
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_selectionChanged);
      _release(oldWidget.controller);
      widget.controller.addListener(_selectionChanged);
      final size = _size;
      if (size != null) {
        widget.controller.behavior.handleResize(size.width, size.height);
      }
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_keyboard);
    widget.controller.removeListener(_selectionChanged);
    _release(widget.controller);
    _arena.dispose();
    _cursor.dispose();
    _focus.dispose();
    super.dispose();
  }

  // DIVERGES(d3-brush): adapt-brush-native, added nudge and clear keys.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final b = widget.controller.behavior;
    final key = event.logicalKey;
    if (b.isActive) {
      // Upstream: during a gesture, only Shift, Alt and Space act (in
      // _keyboard), and they go no further; another key passes on.
      return b.gestureKeyModifiers && _modifierKeys.contains(key)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (event is KeyUpEvent || !b.hasSelection) return KeyEventResult.ignored;
    _readModifiers();
    final input = _keyInput();
    final step = input.shift ? 10.0 : 1.0;
    if (key == LogicalKeyboardKey.arrowLeft) {
      b.nudge(-step, 0, sourceEvent: input);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      b.nudge(step, 0, sourceEvent: input);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      b.nudge(0, -step, sourceEvent: input);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      b.nudge(0, step, sourceEvent: input);
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.backspace) {
      b.clear(sourceEvent: input);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.semanticLabel,
    child: Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerHover: _cursorAt,
        onPointerDown: (event) {
          final behavior = widget.controller.behavior;
          if (_ownedPointer(behavior) == null) {
            _readModifiers();
            _button = _buttonOf(event.buttons);
            if (behavior.handlePointerDown(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: _input(event, _button),
            )) {
              _pointer = event.pointer;
              _gesture = behavior.gestureId;
              _arena.addPointer(event);
              _takeFocus(event);
            }
          }
          _cursorAt(event);
        },
        onPointerMove: (event) {
          final behavior = widget.controller.behavior;
          if (_ownedPointer(behavior) == event.pointer) {
            // The move reads no input metadata; only listeners see it.
            behavior.handlePointerMove(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: behavior.hasListeners ? _input(event, 0) : null,
            );
          }
          _cursorAt(event);
        },
        onPointerUp: (event) {
          final behavior = widget.controller.behavior;
          if (_ownedPointer(behavior) == event.pointer) {
            _pointer = null;
            behavior.handlePointerUp(sourceEvent: _input(event, _button));
          }
          _cursorAt(event);
        },
        onPointerCancel: (event) {
          final behavior = widget.controller.behavior;
          if (_ownedPointer(behavior) == event.pointer) {
            _pointer = null;
            behavior.handlePointerCancel(sourceEvent: _input(event, _button));
          }
          _cursorAt(event);
        },
        child: _HostStack(
          onSize: _resized,
          children: [
            widget.child,
            Positioned.fill(
              child: RepaintBoundary(
                // Over the child, as the brush rects are over the plot:
                // its cursor wins, and outside the extent the cursor of
                // the child shows. A new cursor rebuilds this region
                // only and repaints only the overlay.
                child: ValueListenableBuilder<MouseCursor>(
                  valueListenable: _cursor,
                  builder: (context, cursor, child) => MouseRegion(
                    cursor: cursor,
                    // A mouse at rest over a new view gets a cursor.
                    onEnter: _cursorAt,
                    onExit: _mouseExit,
                    opaque: false,
                    child: child,
                  ),
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: D3BrushPainter(
                        controller: widget.controller,
                        style: widget.style,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
