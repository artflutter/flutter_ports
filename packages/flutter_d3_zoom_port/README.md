# flutter_d3_zoom_port

A fully statically typed, native Dart and Flutter port of
[d3-zoom](https://github.com/d3/d3-zoom) `3.0.0` (ISC).

- **100% pure Dart core (`package:flutter_d3_zoom_port/d3_zoom.dart`)**: zero
  Flutter imports — immutable `const ZoomTransform`, `zoomIdentity`,
  `zoomTransform`, batch `Float64List` transforms (`applyInto` / `invertInto`),
  typed `rescaleX` / `rescaleY` (plus zero-copy `rescaleXInto` / `rescaleYInto`)
  for `flutter_d3_scale_port` continuous and time scales, `ZoomBehavior`
  (`ZoomController`), extent & scale clamping, `Dispatch<ZoomEvent>` events
  (`'start'`, `'zoom'`, `'end'`), and smooth van Wijk & Nuij `interpolateZoom`
  transitions driven by `flutter_d3_timer_port`.
- **Native Flutter integration (`package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart`)**:
  `ZoomTransform.toMatrix4()` / `writeToMatrix4()`, `D3ZoomController`
  (`ChangeNotifier` + `ValueListenable<ZoomTransform>`), and `D3ZoomView`
  supporting mouse wheel (with `PointerSignalResolver` so parent scroll views
  stay still), desktop trackpad pinch/pan, drag pan, two-finger touch pinch/pan,
  and double-tap zoom with zero child widget rebuilds during gestures.
- **Zero `dynamic`, zero JS runtime**: compiles natively across Dart VM, AOT,
  Flutter macOS/iOS/Android, Chrome/Firefox/Safari JS, and WebAssembly.

## Quick start

### Pure Dart (`d3_zoom.dart`)

```dart
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_zoom_port/d3_zoom.dart';

void main() {
  final behavior = zoom()
    ..extent = const ((0, 0), (800, 600))
    ..scaleExtent = const (0.5, 16)
    ..translateExtent = const ((-200, -200), (1000, 800))
    ..on('start zoom end', (event) {
      print('${event.type.name}: ${event.transform}');
    });

  behavior
    ..scaleBy(2, point: const (400, 300))
    ..translateBy(25, -15);

  final x = scaleLinear(domain: const [0, 100], range: const [0, 800]);
  final rescaledX = behavior.currentTransform.rescaleX(x);
  print(rescaledX.domain);
}
```

### Flutter (`flutter_d3_zoom_port.dart`)

Drive a `CustomPainter(repaint: controller)` inside a `RepaintBoundary` so pan,
pinch, wheel, and `interpolateZoom` flights repaint at 60/120 fps with zero
widget rebuilds:

```dart
final controller = D3ZoomController()
  ..scaleExtent = const (0.5, 24)
  ..duration = 450;

D3ZoomView(
  controller: controller,
  child: RepaintBoundary(
    child: CustomPaint(
      painter: MyScatterPainter(controller),
      size: Size.infinite,
    ),
  ),
);
```

## Performance summary

Measured on 2026-12-01 (median **nanoseconds per operation**, lower is better;
**baseline → optimized** across 9 batches after 150 ms warmup). Full methodology,
per-case tables, and raw JSON archives live in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_zoom_port/doc/performance.md).

| Target | `invert.batch.1024` | `constrain.unbounded` | `rescaleX.into` | `gesture.wheel` | `gesture.pinch` |
|---|---:|---:|---:|---:|---:|
| Node.js upstream (`d3-zoom` 3.0.0) | 2.53 | 10.19 | 119.35 | 24.25 | 20.76 |
| macOS CLI AOT | 1.23 → 1.26 | 6.09 → 2.08 | 262.55 → 70.66 | 31.96 → 29.07 | 34.55 → 19.51 |
| macOS CLI dart2js (Node) | 1.19 → 2.31 | 9.49 → 1.30 | 528.89 → 73.77 | 30.36 → 22.64 | 13.49 → 21.57 |
| macOS CLI dart2wasm (Node) | 10.86 → 1.06 | 8.68 → 4.81 | 570.01 → 98.55 | 35.28 → 18.52 | 10.46 → 15.09 |
| macOS Flutter `--release` | 1.24 → 1.21 | 6.49 → 1.67 | 249.70 → 62.73 | 29.10 → 16.19 | 31.71 → 9.53 |
| iOS Flutter `--release` (iPhone) | 0.90 → 0.88 | 4.71 → 1.19 | 172.06 → 59.29 | 21.42 → 13.20 | 24.23 → 6.86 |
| Android Flutter `--release` (Pixel 8a) | 1.76 → 1.77 | 10.94 → 2.64 | 312.27 → 124.08 | 47.52 → 23.11 | 46.05 → 23.51 |
| Chrome desktop JS | 1.18 → 1.15 | 4.49 → 1.30 | 421.85 → 75.16 | 18.77 → 20.04 | 9.47 → 19.53 |
| Chrome desktop Wasm | 6.32 → 1.04 | 3.78 → 3.67 | 183.68 → 48.79 | 18.52 → 18.12 | 9.09 → 13.84 |
| Firefox desktop JS | 46.50 → 6.47 | 68.25 → 51.21 | 3906.25 → 514.78 | 220.07 → 102.38 | 90.42 → 104.41 |
| Firefox desktop Wasm | 26.25 → 6.85 | 20.19 → 13.13 | 1953.13 → 325.52 | 106.15 → 64.82 | 50.08 → 34.09 |
| Safari desktop JS | 1.02 → 0.73 | 3.61 → 8.51 | 578.70 → 237.64 | 17.07 → 22.23 | 12.68 → 17.42 |
| Safari desktop Wasm | 10.85 → 1.19 | 5.54 → 4.74 | 229.78 → 70.70 | 28.78 → 19.20 | 15.50 → 11.69 |
| Chrome Android JS (Pixel 8a) | 23.13 → 2.21 | 29.70 → 9.65 | 888.81 → 212.94 | 67.95 → 52.69 | 50.51 → 49.33 |
| Chrome Android Wasm (Pixel 8a) | 15.17 → 1.43 | 8.49 → 4.40 | 344.21 → 95.60 | 36.99 → 29.18 | 19.96 → 26.67 |
| Firefox Android JS (Pixel 8a) | 25.37 → 2.05 | 32.28 → 24.91 | 1388.89 → 270.56 | 89.29 → 57.44 | 54.05 → 48.34 |
| Firefox Android Wasm (Pixel 8a) | 21.67 → 2.69 | 11.22 → 7.61 | 664.89 → 191.48 | 45.82 → 29.47 | 22.89 → 21.90 |

## Design & parity

- Architecture decision: [D3 ADR 0035](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0035-zoom-native-forms.md)
- Documented port differences: [doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_zoom_port/doc/differences.md)
- License: ISC (`Copyright 2010-2021 Mike Bostock`).
