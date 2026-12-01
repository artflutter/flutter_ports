## 0.1.0

- Initial release: native, fully statically typed Dart and Flutter port of
  `d3-zoom` 3.0.0.
- Pure Dart library (`package:flutter_d3_zoom_port/d3_zoom.dart`) with
  immutable `ZoomTransform`, `zoomIdentity`, batch `applyInto` / `invertInto`,
  typed `rescaleX` / `rescaleY` (and zero-copy `rescaleXInto` / `rescaleYInto`)
  for `flutter_d3_scale_port` continuous and time scales, `ZoomBehavior` /
  `ZoomController`, extent & scale clamping, `Dispatch<ZoomEvent>` events, and
  smooth `interpolateZoom` transitions driven by `flutter_d3_timer_port`.
- Flutter integration (`package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart`)
  with `ZoomTransform.toMatrix4()`, `D3ZoomController`, and `D3ZoomView`
  supporting mouse wheel, trackpad pinch/pan, drag pan, two-finger touch
  pinch/pan, and double-tap zoom.
