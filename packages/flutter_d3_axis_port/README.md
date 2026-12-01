# flutter_d3_axis_port

A native, fully statically typed Dart and Flutter port of
[d3-axis](https://github.com/d3/d3-axis) **v3.0.0** — zero `dynamic`, zero
`Object?` escape hatches, zero JavaScript runtime, and zero DOM dependency.

- **Pure Dart layout engine** (`package:flutter_d3_axis_port/d3_axis.dart`):
  zero Flutter import. Computes typed immutable `AxisLayout<D>` and
  `AxisTick<D>` values, automatic band/point centering, formatted labels, SVG
  `domainPath()` strings, direct `Float64List` tick coordinate emission, and
  single-pass `CanvasPath` drawing.
- **Native Flutter Canvas renderer**
  (`package:flutter_d3_axis_port/flutter_d3_axis_port.dart`): re-exports
  `d3_axis.dart` and adds `paintAxis`, `AxisStyle`, `AxisPaintCache`, and
  `D3AxisPainter` for batched `dart:ui.Path` strokes, inward gridlines, and
  cached `TextPainter` tick labels.
- **Full `flutter_d3_scale_port` integration**: typed `AxisScale<D>` adapters,
  concrete `Axis.*` factories, and `.toAxisScale()` extensions for
  `ScaleLinear`, `ScaleLog`, `ScalePow` (`scaleSqrt`), `ScaleSymlog`,
  `ScaleIdentity`, `ScaleRadial`, `ScaleTime` (`scaleUtc`), `ScaleBand`,
  `ScalePoint`, and `ScaleOrdinal`.

## Quick Start

### Pure Dart (Layout, SVG Path & `CanvasPath`)

```dart
import 'package:flutter_d3_axis_port/d3_axis.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

void main() {
  final x = scaleLinear(domain: [0, 100], range: [0, 400]);
  final axis = axisBottom(x.toAxisScale())
    ..ticksCount(5)
    ..tickSizeOuter = 6;

  final layout = axis.layout();
  print(layout.domainPath()); // M0.5,6V0.5H400.5V6
  for (final tick in layout.ticks) {
    print('${tick.position}: ${tick.label}');
  }
}
```

### Flutter `Canvas` Painting

```dart
import 'package:flutter/widgets.dart' hide Axis;
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

Widget buildBottomAxis() {
  final x = scaleBand<String>(domain: ['Mon', 'Tue', 'Wed'], range: [0, 300])
    ..padding = 0.2;
  final layout = Axis.band(AxisOrientation.bottom, x).layout();

  return CustomPaint(
    size: const Size(320, 48),
    painter: D3AxisPainter<String>(
      layout: layout,
      origin: const Offset(10, 8),
      style: const AxisStyle(
        domainColor: Color(0xFF334155),
        labelStyle: TextStyle(color: Color(0xFF0F172A), fontSize: 11),
      ),
    ),
  );
}
```

## Performance Summary

Measured on 2026-12-01 (nanoseconds per operation, lower is better; median of
9 batches after 150 ms warmup). Full cross-platform tables (CLI, macOS/iOS/Android
`--release`, Desktop Chrome/Firefox/Safari, and Mobile Chrome/Firefox) are in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_axis_port/doc/performance.md).

### CLI & Native `--release` (ns/op)

| Workload | Node.js upstream | macOS `--release` | iOS `--release` | Android `--release` | Dart AOT vs base | Dart AOT vs Node |
|---|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 2,806 | **887** | **557** | **1,337** | 1.74× | 2.51× |
| `band.layout` | 4,276 | **633** | **430** | **857** | 3.45× | 5.59× |
| `time.layout` | 25,794 | **2,941** | **2,006** | **6,174** | 0.87× | 6.68× |
| `explicit50.layout` | 5,964 | **1,374** | **1,062** | **3,497** | 2.45× | 3.81× |
| `linear.positions` | 3,149 | **116** | **108** | **200** | 10.96× | 25.67× |
| `band.positions` | 6,056 | **280** | **204** | **413** | 9.50× | 16.81× |
| `linear.drawPath` | 4,889 | **139** | **118** | **238** | 8.24× | 25.23× |
| `band.drawPath` | 6,088 | **299** | **229** | **466** | 7.82× | 16.05× |
| `four.axes.frame` | 21,431 | **3,581** | **2,494** | **5,433** | 1.16× | 3.98× |

### Desktop & Mobile Web — Optimized (`dart2js -O4` / `dart2wasm -O2`, ns/op)

| Workload | Chrome Wasm | Safari JS | Firefox JS | Mobile Chrome Wasm | Mobile Firefox JS |
|---|---:|---:|---:|---:|---:|
| `linear.layout` | **700** | **1,000** | **3,750** | **1,308** | **2,667** |
| `band.layout` | **585** | **550** | **4,600** | **1,080** | **2,000** |
| `linear.positions` | **140** | **133** | **3,000** | **233** | **267** |
| `linear.drawPath` | **147** | **200** | **667** | **253** | **400** |
| `four.axes.frame` | **3,100** | **5,500** | **19,250** | **5,850** | **12,750** |

## Architecture & Differences

- Design decisions: [D3 ADR 0032](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0032-axis-native-forms.md)
- Documented upstream differences: [doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_axis_port/doc/differences.md)

## License

ISC — Copyright 2010-2021 Mike Bostock (see [LICENSE](LICENSE)).
