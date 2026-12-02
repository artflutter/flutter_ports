// Original code, not ported from d3-brush: Flutter integration.

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/d3_brush.dart';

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

  /// Moves the brush programmatically.
  void move(BrushSelection? selection, {double duration = 0}) =>
      behavior.move(selection, duration: duration);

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

/// Immutable colors and widths for a native brush overlay.
final class const BrushStyle({
  /// Selection fill.
  final Color fill = const Color(0x33777777),

  /// Selection outline.
  final Color border = const Color(0xFFFFFFFF),

  /// Handle fill.
  final Color handle = const Color(0xFF777777),

  /// Outline width in logical pixels.
  final double borderWidth = 1,
}) {
  /// Creates brush styling.
  this;
}

/// Direct Canvas overlay; Paint objects are retained between frames.
final class D3BrushPainter({
  /// Source of selection geometry.
  required final D3BrushController controller,

  /// Appearance of the overlay.
  final BrushStyle style = const BrushStyle(),
}) extends CustomPainter {
  /// Creates a painter driven solely by [controller] notifications.
  this : super(repaint: controller);

  final Paint _fill = Paint()..color = style.fill;
  final Paint _border = Paint()
    ..color = style.border
    ..style = PaintingStyle.stroke
    ..strokeWidth = style.borderWidth;
  final Paint _handle = Paint()..color = style.handle;
  final Float32List _line = Float32List(4);
  final Float32List _outline = Float32List(16);

  void _rectangle(
    Canvas canvas,
    double a,
    double b,
    double c,
    double d,
    Paint paint,
  ) {
    if (c <= a || d <= b) return;
    _line[0] = a;
    _line[1] = (b + d) / 2;
    _line[2] = c;
    _line[3] = _line[1];
    paint.strokeWidth = d - b;
    canvas.drawRawPoints(ui.PointMode.lines, _line, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final brush = controller.behavior;
    if (!brush.hasSelection) return;
    final a = brush.x0;
    final b = brush.y0;
    final c = brush.x1;
    final d = brush.y1;
    _rectangle(canvas, a, b, c, d, _fill);
    _outline[0] = a;
    _outline[1] = b;
    _outline[2] = c;
    _outline[3] = b;
    _outline[4] = c;
    _outline[5] = b;
    _outline[6] = c;
    _outline[7] = d;
    _outline[8] = c;
    _outline[9] = d;
    _outline[10] = a;
    _outline[11] = d;
    _outline[12] = a;
    _outline[13] = d;
    _outline[14] = a;
    _outline[15] = b;
    canvas.drawRawPoints(ui.PointMode.lines, _outline, _border);
    final h = brush.handleSize / 2;
    if (brush.mode != BrushMode.x) {
      _rectangle(canvas, a - h, b - h, c + h, b + h, _handle);
      _rectangle(canvas, a - h, d - h, c + h, d + h, _handle);
    }
    if (brush.mode != BrushMode.y) {
      _rectangle(canvas, a - h, b - h, a + h, d + h, _handle);
      _rectangle(canvas, c - h, b - h, c + h, d + h, _handle);
    }
  }

  @override
  bool shouldRepaint(D3BrushPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.style != style;
}

/// Native mouse/touch brushing with keyboard focus and repaint-only overlays.
/// Set [BrushBehavior.extent] in the child's local coordinates.
///
/// The view claims the gesture arena only for a pointer that the brush
/// accepts. A pointer that it rejects (the [BrushBehavior.filter],
/// [BrushBehavior.touchable], outside the extent, a second pointer) stays
/// with the other gestures, so a parent scroll view still scrolls.
///
/// During a gesture, only Shift, Alt and Space act, as upstream: the view
/// reads them from [HardwareKeyboard], so they work without focus. With
/// focus and no gesture, the arrow keys nudge the selection and Escape,
/// Delete and Backspace clear it; with no selection, the keys pass on. A
/// mouse down takes focus, as a browser mousedown does; another pointer takes
/// it only when no widget has it, so a text field keeps its focus. Removing
/// the view or giving it another controller ends only its own gesture, so
/// views that share a controller do not end each other's gestures.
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

// DIVERGES(d3-brush): adapt-brush-arena, rejected pointers stay with the host.
/// Claims the gesture arena only for the pointer that the brush accepted.
///
/// The [Listener] of the view is deeper in the hit-test path than the
/// listener of [RawGestureDetector], so it handles a pointer down first and
/// records the accepted pointer before this recognizer sees the event.
final class _AcceptedPointerRecognizer(
  final bool Function(int pointer) _accepted,
) extends EagerGestureRecognizer {
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _accepted(event.pointer) && super.isPointerAllowed(event);
}

class _D3BrushViewState() extends State<D3BrushView> {
  final FocusNode _focus = FocusNode();
  int? _pointer;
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

  @override
  void initState() {
    super.initState();
    widget.controller._binding = WidgetsBinding.instance;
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
  /// as upstream listens on the window (brush.js:403-405).
  bool _keyboard(KeyEvent event) {
    if (_pointer == null) return false;
    _readModifiers();
    final behavior = widget.controller.behavior;
    if (!behavior.isActive ||
        !behavior.keyModifiers ||
        !_modifierKeys.contains(event.logicalKey)) {
      return false;
    }
    behavior.handleModifiers(
      alt: _alt,
      shift: _shift,
      space: _space,
      sourceEvent: _keyInput(),
    );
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
        event.kind == ui.PointerDeviceKind.mouse &&
            widget.controller.behavior.keyModifiers) {
      _focus.requestFocus();
    }
  }

  /// Ends the gesture of this view, and only that one: views that share
  /// [controller] do not end each other's gestures.
  void _release(D3BrushController controller) {
    if (_pointer == null) return;
    _pointer = null;
    controller.behavior.handlePointerCancel();
  }

  bool _accepted(int pointer) => _pointer == pointer;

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

  static BrushPointerKind _kindOf(ui.PointerDeviceKind kind) => switch (kind) {
    ui.PointerDeviceKind.mouse => BrushPointerKind.mouse,
    ui.PointerDeviceKind.touch => BrushPointerKind.touch,
    ui.PointerDeviceKind.stylus => BrushPointerKind.stylus,
    ui.PointerDeviceKind.invertedStylus => BrushPointerKind.invertedStylus,
    ui.PointerDeviceKind.trackpad => BrushPointerKind.trackpad,
    ui.PointerDeviceKind.unknown => BrushPointerKind.unknown,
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
      _release(oldWidget.controller);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_keyboard);
    _release(widget.controller);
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
      return b.keyModifiers && _modifierKeys.contains(key)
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
      child: RawGestureDetector(
        gestures: {
          _AcceptedPointerRecognizer:
              GestureRecognizerFactoryWithHandlers<_AcceptedPointerRecognizer>(
                () => _AcceptedPointerRecognizer(_accepted),
                (_) {},
              ),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_pointer != null) return;
            _readModifiers();
            _button = _buttonOf(event.buttons);
            if (widget.controller.behavior.handlePointerDown(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: _input(event, _button),
            )) {
              _pointer = event.pointer;
              _takeFocus(event);
            }
          },
          onPointerMove: (event) {
            if (_pointer != event.pointer) return;
            final behavior = widget.controller.behavior;
            // The move reads no input metadata; only listeners see it.
            behavior.handlePointerMove(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: behavior.hasListeners ? _input(event, 0) : null,
            );
          },
          onPointerUp: (event) {
            if (_pointer != event.pointer) return;
            _pointer = null;
            widget.controller.behavior.handlePointerUp(
              sourceEvent: _input(event, _button),
            );
          },
          onPointerCancel: (event) {
            if (_pointer != event.pointer) return;
            _pointer = null;
            widget.controller.behavior.handlePointerCancel(
              sourceEvent: _input(event, _button),
            );
          },
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: D3BrushPainter(
                        controller: widget.controller,
                        style: widget.style,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
