// Original code, not ported from D3: a scroll position on whole device pixels.

import 'package:material_ui/material_ui.dart';

/// Gives each scroll view below it a position that moves by whole device
/// pixels only.
///
/// The web engine keeps the triangles of a filled path between frames only
/// while the path keeps its fraction of a device pixel. A scroll by a fraction
/// of a device pixel makes Skia triangulate each visible path again on each
/// frame. On a Pixel 8a, 2000 rectangles in one path take 2.6 ms per frame on
/// whole-pixel steps and 12 ms on fractional steps.
///
/// ```dart
/// DevicePixelScroll(child: ListView(children: cards))
/// ```
class const DevicePixelScroll({
  /// The page. Its vertical scroll views with no controller use the
  /// controller of this widget.
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  /// Puts [child] under a primary scroll controller of whole-pixel positions.
  this;

  @override
  State<DevicePixelScroll> createState() => _DevicePixelScrollState();
}

class _DevicePixelScrollState() extends State<DevicePixelScroll> {
  final _controller = _DevicePixelScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller.devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return PrimaryScrollController(
      controller: _controller,
      automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
      child: widget.child,
    );
  }
}

class _DevicePixelScrollController() extends ScrollController {
  double devicePixelRatio = 1;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _DevicePixelScrollPosition(
    controller: this,
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _DevicePixelScrollPosition({
  required final _DevicePixelScrollController controller,
  required super.physics,
  required super.context,
  super.initialPixels,
  super.keepScrollOffset,
  super.oldPosition,
  super.debugLabel,
}) extends ScrollPositionWithSingleContext {
  // The part of the drag that the rounding kept back, in logical pixels.
  double _carry = 0;

  double _snap(double value) {
    final ratio = controller.devicePixelRatio;
    return (value * ratio).roundToDouble() / ratio;
  }

  @override
  double setPixels(double newPixels) => super.setPixels(_snap(newPixels));

  @override
  void forcePixels(double value) => super.forcePixels(_snap(value));

  @override
  void applyUserOffset(double delta) {
    final wanted = delta + _carry;
    final before = pixels;
    super.applyUserOffset(wanted);
    final limit = 1 / controller.devicePixelRatio;
    _carry = (wanted - (before - pixels)).clamp(-limit, limit);
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    _carry = 0;
    super.beginActivity(newActivity);
  }
}
