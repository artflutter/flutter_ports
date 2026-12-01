// Original code, not ported from D3: whole-device-pixel scroll wrapper.

import 'package:material_ui/material_ui.dart';

/// Gives scroll views below it a primary [ScrollController] that snaps scroll
/// positions to whole device pixels for crisp, zero-retriangulation web
/// scrolling.
class const DevicePixelScroll({
  /// The subtree whose primary vertical scroll view uses whole-pixel positions.
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  /// Wraps [child] with a whole-device-pixel [PrimaryScrollController].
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
  void absorb(ScrollPosition other) {
    _carry = 0;
    super.absorb(other);
  }
}
