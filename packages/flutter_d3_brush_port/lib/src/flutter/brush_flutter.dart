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
/// The underlying behavior's event listeners remain synchronous.
final class D3BrushController({BrushBehavior? behavior})
    extends ChangeNotifier
    implements ValueListenable<BrushSelection?> {
  /// Creates a notifier. Ownership of [behavior] transfers to this controller.
  this {
    this.behavior.on('start.flutter brush.flutter end.flutter', _changed);
  }

  /// The pure Dart state machine.
  final BrushBehavior behavior = behavior ?? brush();

  WidgetsBinding? _binding;
  bool _notificationPending = false;
  bool _disposed = false;

  @override
  BrushSelection? get value => behavior.selection;

  void _changed(BrushEvent event) {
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
      ..onRemove('.flutter')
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

class _D3BrushViewState() extends State<D3BrushView> {
  final FocusNode _focus = FocusNode();
  int? _pointer;

  @override
  void initState() {
    super.initState();
    widget.controller._binding = WidgetsBinding.instance;
  }

  BrushInput _input(PointerEvent e) => BrushInput(
    x: e.localPosition.dx,
    y: e.localPosition.dy,
    button: e.buttons == 0 || e.buttons == kPrimaryButton ? 0 : 1,
    alt: HardwareKeyboard.instance.isAltPressed,
    ctrl: HardwareKeyboard.instance.isControlPressed,
    meta: HardwareKeyboard.instance.isMetaPressed,
    shift: HardwareKeyboard.instance.isShiftPressed,
    space: HardwareKeyboard.instance.isLogicalKeyPressed(
      LogicalKeyboardKey.space,
    ),
  );

  // A key input has no position.
  BrushInput _keyInput() => BrushInput(
    alt: HardwareKeyboard.instance.isAltPressed,
    ctrl: HardwareKeyboard.instance.isControlPressed,
    meta: HardwareKeyboard.instance.isMetaPressed,
    shift: HardwareKeyboard.instance.isShiftPressed,
    space: HardwareKeyboard.instance.isLogicalKeyPressed(
      LogicalKeyboardKey.space,
    ),
  );

  @override
  void didUpdateWidget(D3BrushView oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.controller._binding = WidgetsBinding.instance;
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.behavior.handlePointerCancel();
      _pointer = null;
    }
  }

  @override
  void dispose() {
    widget.controller.behavior.handlePointerCancel();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final b = widget.controller.behavior;
    final input = _keyInput();
    // Modifier handling precedes key-specific actions.
    b.handleModifiers(
      alt: input.alt,
      shift: input.shift,
      space: input.space,
      sourceEvent: input,
    );
    final key = event.logicalKey;
    if (b.isActive &&
        b.keyModifiers &&
        (key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.shiftLeft ||
            key == LogicalKeyboardKey.shiftRight ||
            key == LogicalKeyboardKey.altLeft ||
            key == LogicalKeyboardKey.altRight)) {
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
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
        key == LogicalKeyboardKey.delete) {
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
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_pointer != null) return;
            if (widget.controller.behavior.handlePointerDown(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: _input(event),
            )) {
              _pointer = event.pointer;
              _focus.requestFocus();
            }
          },
          onPointerMove: (event) {
            if (_pointer != event.pointer) return;
            widget.controller.behavior.handlePointerMove(
              event.localPosition.dx,
              event.localPosition.dy,
              sourceEvent: _input(event),
            );
          },
          onPointerUp: (event) {
            if (_pointer != event.pointer) return;
            _pointer = null;
            widget.controller.behavior.handlePointerUp(
              sourceEvent: _input(event),
            );
          },
          onPointerCancel: (event) {
            if (_pointer != event.pointer) return;
            _pointer = null;
            widget.controller.behavior.handlePointerCancel(
              sourceEvent: _input(event),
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
