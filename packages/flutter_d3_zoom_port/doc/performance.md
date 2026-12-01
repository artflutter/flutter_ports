# d3-zoom performance

Measured on 2026-12-01. All values are **nanoseconds per operation** (lower is better). Each workload warms for 150 ms, calibrates its batch size to at least 16 ms per batch (limiting timer-quantization noise on Firefox and Safari), runs 9 measured batches, and reports the median. A checksum sink consumes every result.

Three code bases execute the same 11 workloads:

- **Upstream**: pinned `third_party/d3-zoom` 3.0.0 in Node.js or in the same browser.
- **Baseline**: the first literal native Dart port, frozen in `test/port/baseline_zoom.dart` (per-point record `apply`/`invert`, lazy `.map().map().toList()` rescaling, allocating constrain/gesture steps).
- **Optimized**: the shipped `flutter_d3_zoom_port` package.

Raw samples (including min, max, and runtime/user-agent strings) are archived in [benchmark_results.json](benchmark_results.json).

## Environment

- Desktop: Apple M3 Max, macOS 27.0.1 (`arm64`), Flutter `3.50.0-0.4.pre`, Dart `3.14.0-315.3.beta`, Node.js `v24.22.1`.
- Mobile native (`flutter build --release`): connected iPhone (iOS 27.3 `arm64`) and Pixel 8a (Android 17 `arm64`).
- Desktop browsers: Chrome 158, Firefox 161, Safari 27.0.1 (`dart2js -O4` and `dart2wasm -O2`).
- Mobile browsers (Pixel 8a over `adb reverse`): Chrome Android and Firefox Android.

## Faster forms

1. **Batch `Float64List` transforms (`applyInto` / `invertInto`)**: hoists `k`, `x`, `y` and the reciprocal `1.0 / k` out of tight loops with zero record allocations. On Wasm, `invert.batch.1024` drops from 10.86 ns to 1.06 ns (10.21×).
2. **Zero-allocation `defaultZoomConstrain`**: unboxed local doubles, single FPU zero-product finiteness check for unbounded `translateExtent`, hoisted `1.0 / k`, and returning the receiver unchanged when `dx == 0 && dy == 0`.
3. **Fast `rescaleX` / `rescaleY` and zero-copy `rescaleXInto` / `rescaleYInto`**: specializes 2-point domains without lazy `.map()` chains, and allows frame-rate painters to update a retained scale in place without copying.
4. **Unboxed gesture slots in `ZoomBehavior`**: stores scale extents, translate extents, static viewport extents, wheel anchor, and active pointer coordinates in unboxed `double` fields, allocating at most one final `ZoomTransform` per wheel or pinch event.

## Summary (key workloads, ns/op: baseline → optimized)

| Target | `invert.batch.1024` | `constrain.unbounded` | `rescaleX.into` | `gesture.wheel` | `gesture.pinch` |
|---|---:|---:|---:|---:|---:|
| Node.js upstream | 2.53 | 10.19 | 119.35 | 24.25 | 20.76 |
| macOS CLI AOT | 1.23 → 1.26 | 6.09 → 2.08 | 262.55 → 70.66 | 31.96 → 29.07 | 34.55 → 19.51 |
| macOS CLI dart2js (Node) | 1.19 → 2.31 | 9.49 → 1.30 | 528.89 → 73.77 | 30.36 → 22.64 | 13.49 → 21.57 |
| macOS CLI dart2wasm (Node) | 10.86 → 1.06 | 8.68 → 4.81 | 570.01 → 98.55 | 35.28 → 18.52 | 10.46 → 15.09 |
| macOS Flutter release | 1.24 → 1.21 | 6.49 → 1.67 | 249.70 → 62.73 | 29.10 → 16.19 | 31.71 → 9.53 |
| iOS Flutter release | 0.90 → 0.88 | 4.71 → 1.19 | 172.06 → 59.29 | 21.42 → 13.20 | 24.23 → 6.86 |
| Android Flutter release | 1.76 → 1.77 | 10.94 → 2.64 | 312.27 → 124.08 | 47.52 → 23.11 | 46.05 → 23.51 |
| Chrome desktop JS | 1.18 → 1.15 | 4.49 → 1.30 | 421.85 → 75.16 | 18.77 → 20.04 | 9.47 → 19.53 |
| Chrome desktop Wasm | 6.32 → 1.04 | 3.78 → 3.67 | 183.68 → 48.79 | 18.52 → 18.12 | 9.09 → 13.84 |
| Firefox desktop JS | 46.50 → 6.47 | 68.25 → 51.21 | 3906.25 → 514.78 | 220.07 → 102.38 | 90.42 → 104.41 |
| Firefox desktop Wasm | 26.25 → 6.85 | 20.19 → 13.13 | 1953.13 → 325.52 | 106.15 → 64.82 | 50.08 → 34.09 |
| Safari desktop JS | 1.02 → 0.73 | 3.61 → 8.51 | 578.70 → 237.64 | 17.07 → 22.23 | 12.68 → 17.42 |
| Safari desktop Wasm | 10.85 → 1.19 | 5.54 → 4.74 | 229.78 → 70.70 | 28.78 → 19.20 | 15.50 → 11.69 |
| Chrome Android JS | 23.13 → 2.21 | 29.70 → 9.65 | 888.81 → 212.94 | 67.95 → 52.69 | 50.51 → 49.33 |
| Chrome Android Wasm | 15.17 → 1.43 | 8.49 → 4.40 | 344.21 → 95.60 | 36.99 → 29.18 | 19.96 → 26.67 |
| Firefox Android JS | 25.37 → 2.05 | 32.28 → 24.91 | 1388.89 → 270.56 | 89.29 → 57.44 | 54.05 → 48.34 |
| Firefox Android Wasm | 21.67 → 2.69 | 11.22 → 7.61 | 664.89 → 191.48 | 45.82 → 29.47 | 22.89 → 21.90 |

## Full results

### macOS CLI AOT

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 1.23 | 1.85 | 0.67× |
| `invert.batch.1024` | 2.53 | 1.23 | 1.26 | 0.97× |
| `apply.scalar` | 0.76 | 0.98 | 1.96 | 0.50× |
| `invert.scalar` | 0.65 | 0.96 | 1.52 | 0.63× |
| `scale.translate` | 6.27 | 7.23 | 24.91 | 0.29× |
| `constrain.bounded` | 10.40 | 6.29 | 3.21 | 1.96× |
| `constrain.unbounded` | 10.19 | 6.09 | 2.08 | 2.93× |
| `rescaleX.linear` | 118.28 | 253.24 | 213.51 | 1.19× |
| `rescaleX.into` | 119.35 | 262.55 | 70.66 | 3.72× |
| `gesture.wheel` | 24.25 | 31.96 | 29.07 | 1.10× |
| `gesture.pinch` | 20.76 | 34.55 | 19.51 | 1.77× |

### macOS CLI dart2js in Node.js

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 1.50 | 1.94 | 0.77× |
| `invert.batch.1024` | 2.53 | 1.19 | 2.31 | 0.52× |
| `apply.scalar` | 0.76 | 0.92 | 0.76 | 1.21× |
| `invert.scalar` | 0.65 | 0.67 | 0.68 | 0.99× |
| `scale.translate` | 6.27 | 6.52 | 5.33 | 1.22× |
| `constrain.bounded` | 10.40 | 9.46 | 3.36 | 2.82× |
| `constrain.unbounded` | 10.19 | 9.49 | 1.30 | 7.32× |
| `rescaleX.linear` | 118.28 | 414.75 | 236.96 | 1.75× |
| `rescaleX.into` | 119.35 | 528.89 | 73.77 | 7.17× |
| `gesture.wheel` | 24.25 | 30.36 | 22.64 | 1.34× |
| `gesture.pinch` | 20.76 | 13.49 | 21.57 | 0.63× |

### macOS CLI dart2wasm in Node.js

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 8.34 | 1.04 | 8.05× |
| `invert.batch.1024` | 2.53 | 10.86 | 1.06 | 10.21× |
| `apply.scalar` | 0.76 | 1.34 | 0.86 | 1.56× |
| `invert.scalar` | 0.65 | 1.26 | 0.86 | 1.47× |
| `scale.translate` | 6.27 | 2.82 | 3.05 | 0.92× |
| `constrain.bounded` | 10.40 | 5.90 | 4.54 | 1.30× |
| `constrain.unbounded` | 10.19 | 8.68 | 4.81 | 1.80× |
| `rescaleX.linear` | 118.28 | 421.44 | 233.83 | 1.80× |
| `rescaleX.into` | 119.35 | 570.01 | 98.55 | 5.78× |
| `gesture.wheel` | 24.25 | 35.28 | 18.52 | 1.91× |
| `gesture.pinch` | 20.76 | 10.46 | 15.09 | 0.69× |

### macOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 1.25 | 1.19 | 1.05× |
| `invert.batch.1024` | 2.53 | 1.24 | 1.21 | 1.02× |
| `apply.scalar` | 0.76 | 0.97 | 0.98 | 0.99× |
| `invert.scalar` | 0.65 | 0.97 | 0.96 | 1.01× |
| `scale.translate` | 6.27 | 7.69 | 6.23 | 1.23× |
| `constrain.bounded` | 10.40 | 6.49 | 3.05 | 2.13× |
| `constrain.unbounded` | 10.19 | 6.49 | 1.67 | 3.90× |
| `rescaleX.linear` | 118.28 | 253.30 | 125.24 | 2.02× |
| `rescaleX.into` | 119.35 | 249.70 | 62.73 | 3.98× |
| `gesture.wheel` | 24.25 | 29.10 | 16.19 | 1.80× |
| `gesture.pinch` | 20.76 | 31.71 | 9.53 | 3.33× |

### iOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 0.91 | 0.88 | 1.03× |
| `invert.batch.1024` | 2.53 | 0.90 | 0.88 | 1.03× |
| `apply.scalar` | 0.76 | 0.73 | 0.73 | 1.00× |
| `invert.scalar` | 0.65 | 0.75 | 0.75 | 1.00× |
| `scale.translate` | 6.27 | 6.52 | 6.51 | 1.00× |
| `constrain.bounded` | 10.40 | 4.59 | 2.15 | 2.14× |
| `constrain.unbounded` | 10.19 | 4.71 | 1.19 | 3.96× |
| `rescaleX.linear` | 118.28 | 183.45 | 99.34 | 1.85× |
| `rescaleX.into` | 119.35 | 172.06 | 59.29 | 2.90× |
| `gesture.wheel` | 24.25 | 21.42 | 13.20 | 1.62× |
| `gesture.pinch` | 20.76 | 24.23 | 6.86 | 3.53× |

### Android Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.75 | 1.74 | 1.78 | 0.98× |
| `invert.batch.1024` | 2.53 | 1.76 | 1.77 | 1.00× |
| `apply.scalar` | 0.76 | 1.76 | 1.78 | 0.99× |
| `invert.scalar` | 0.65 | 2.06 | 1.95 | 1.06× |
| `scale.translate` | 6.27 | 12.59 | 12.78 | 0.99× |
| `constrain.bounded` | 10.40 | 10.87 | 4.82 | 2.26× |
| `constrain.unbounded` | 10.19 | 10.94 | 2.64 | 4.14× |
| `rescaleX.linear` | 118.28 | 311.95 | 215.28 | 1.45× |
| `rescaleX.into` | 119.35 | 312.27 | 124.08 | 2.52× |
| `gesture.wheel` | 24.25 | 47.52 | 23.11 | 2.06× |
| `gesture.pinch` | 20.76 | 46.05 | 23.51 | 1.96× |

### Chrome desktop JS

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 1.63 | 0.99 | 1.22 | 0.81× |
| `invert.batch.1024` | 1.63 | 1.18 | 1.15 | 1.03× |
| `apply.scalar` | 0.78 | 0.78 | 0.77 | 1.02× |
| `invert.scalar` | 0.64 | 0.68 | 0.67 | 1.01× |
| `scale.translate` | 3.70 | 4.04 | 3.90 | 1.03× |
| `constrain.bounded` | 6.78 | 4.60 | 3.22 | 1.43× |
| `constrain.unbounded` | 6.48 | 4.49 | 1.30 | 3.46× |
| `rescaleX.linear` | 79.97 | 411.88 | 242.78 | 1.70× |
| `rescaleX.into` | 80.22 | 421.85 | 75.16 | 5.61× |
| `gesture.wheel` | 19.46 | 18.77 | 20.04 | 0.94× |
| `gesture.pinch` | 13.85 | 9.47 | 19.53 | 0.48× |

### Chrome desktop Wasm

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 1.63 | 2.34 | 1.03 | 2.27× |
| `invert.batch.1024` | 1.63 | 6.32 | 1.04 | 6.06× |
| `apply.scalar` | 0.78 | 0.78 | 0.77 | 1.00× |
| `invert.scalar` | 0.64 | 0.75 | 0.76 | 0.99× |
| `scale.translate` | 3.70 | 1.91 | 1.96 | 0.97× |
| `constrain.bounded` | 6.78 | 3.80 | 3.40 | 1.12× |
| `constrain.unbounded` | 6.48 | 3.78 | 3.67 | 1.03× |
| `rescaleX.linear` | 79.97 | 185.03 | 117.27 | 1.58× |
| `rescaleX.into` | 80.22 | 183.68 | 48.79 | 3.76× |
| `gesture.wheel` | 19.46 | 18.52 | 18.12 | 1.02× |
| `gesture.pinch` | 13.85 | 9.09 | 13.84 | 0.66× |

### Firefox desktop JS

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.63 | 7.25 | 0.00 | Infinity× |
| `invert.batch.1024` | 2.94 | 46.50 | 6.47 | 7.18× |
| `apply.scalar` | 2.79 | 3.52 | 3.65 | 0.97× |
| `invert.scalar` | 2.53 | 2.62 | 4.68 | 0.56× |
| `scale.translate` | 29.03 | 55.28 | 20.05 | 2.76× |
| `constrain.bounded` | 44.97 | 87.38 | 60.59 | 1.44× |
| `constrain.unbounded` | 44.63 | 68.25 | 51.21 | 1.33× |
| `rescaleX.linear` | 427.25 | 3125.00 | 1541.94 | 2.03× |
| `rescaleX.into` | 408.50 | 3906.25 | 514.78 | 7.59× |
| `gesture.wheel` | 145.03 | 220.07 | 102.38 | 2.15× |
| `gesture.pinch` | 157.75 | 90.42 | 104.41 | 0.87× |

### Firefox desktop Wasm

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.63 | 5.88 | 6.71 | 0.88× |
| `invert.batch.1024` | 2.94 | 26.25 | 6.85 | 3.84× |
| `apply.scalar` | 2.79 | 5.23 | 5.05 | 1.03× |
| `invert.scalar` | 2.53 | 5.40 | 5.19 | 1.04× |
| `scale.translate` | 29.03 | 18.50 | 11.73 | 1.58× |
| `constrain.bounded` | 44.97 | 37.05 | 17.09 | 2.17× |
| `constrain.unbounded` | 44.63 | 20.19 | 13.13 | 1.54× |
| `rescaleX.linear` | 427.25 | 1157.41 | 959.43 | 1.21× |
| `rescaleX.into` | 408.50 | 1953.13 | 325.52 | 6.00× |
| `gesture.wheel` | 145.03 | 106.15 | 64.82 | 1.64× |
| `gesture.pinch` | 157.75 | 50.08 | 34.09 | 1.47× |

### Safari desktop JS

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 3.32 | 0.85 | 0.72 | 1.17× |
| `invert.batch.1024` | 3.32 | 1.02 | 0.73 | 1.39× |
| `apply.scalar` | 0.77 | 0.80 | 0.79 | 1.01× |
| `invert.scalar` | 0.87 | 0.83 | 0.84 | 0.99× |
| `scale.translate` | 7.57 | 7.74 | 7.90 | 0.98× |
| `constrain.bounded` | 9.20 | 9.41 | 11.14 | 0.84× |
| `constrain.unbounded` | 9.56 | 3.61 | 8.51 | 0.42× |
| `rescaleX.linear` | 50.12 | 591.86 | 457.76 | 1.29× |
| `rescaleX.into` | 47.37 | 578.70 | 237.64 | 2.44× |
| `gesture.wheel` | 25.55 | 17.07 | 22.23 | 0.77× |
| `gesture.pinch` | 21.23 | 12.68 | 17.42 | 0.73× |

### Safari desktop Wasm

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 3.32 | 1.56 | 1.22 | 1.28× |
| `invert.batch.1024` | 3.32 | 10.85 | 1.19 | 9.12× |
| `apply.scalar` | 0.77 | 0.89 | 0.89 | 1.00× |
| `invert.scalar` | 0.87 | 1.03 | 0.89 | 1.15× |
| `scale.translate` | 7.57 | 2.97 | 4.20 | 0.71× |
| `constrain.bounded` | 9.20 | 5.50 | 4.88 | 1.13× |
| `constrain.unbounded` | 9.56 | 5.54 | 4.74 | 1.17× |
| `rescaleX.linear` | 50.12 | 248.02 | 178.10 | 1.39× |
| `rescaleX.into` | 47.37 | 229.78 | 70.70 | 3.25× |
| `gesture.wheel` | 25.55 | 28.78 | 19.20 | 1.50× |
| `gesture.pinch` | 21.23 | 15.50 | 11.69 | 1.33× |

### Chrome Android JS

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 9.71 | 2.74 | 2.16 | 1.27× |
| `invert.batch.1024` | 10.15 | 23.13 | 2.21 | 10.45× |
| `apply.scalar` | 1.87 | 1.85 | 1.89 | 0.98× |
| `invert.scalar` | 4.05 | 1.96 | 2.03 | 0.97× |
| `scale.translate` | 54.79 | 20.41 | 8.73 | 2.34× |
| `constrain.bounded` | 28.01 | 30.40 | 29.40 | 1.03× |
| `constrain.unbounded` | 28.68 | 29.70 | 9.65 | 3.08× |
| `rescaleX.linear` | 162.98 | 890.26 | 553.70 | 1.61× |
| `rescaleX.into` | 167.41 | 888.81 | 212.94 | 4.17× |
| `gesture.wheel` | 66.77 | 67.95 | 52.69 | 1.29× |
| `gesture.pinch` | 59.70 | 50.51 | 49.33 | 1.02× |

### Chrome Android Wasm

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 9.71 | 5.16 | 1.43 | 3.62× |
| `invert.batch.1024` | 10.15 | 15.17 | 1.43 | 10.61× |
| `apply.scalar` | 1.87 | 1.62 | 0.93 | 1.75× |
| `invert.scalar` | 4.05 | 1.79 | 1.78 | 1.01× |
| `scale.translate` | 54.79 | 2.81 | 2.89 | 0.97× |
| `constrain.bounded` | 28.01 | 8.33 | 16.90 | 0.49× |
| `constrain.unbounded` | 28.68 | 8.49 | 4.40 | 1.93× |
| `rescaleX.linear` | 162.98 | 347.52 | 220.79 | 1.57× |
| `rescaleX.into` | 167.41 | 344.21 | 95.60 | 3.60× |
| `gesture.wheel` | 66.77 | 36.99 | 29.18 | 1.27× |
| `gesture.pinch` | 59.70 | 19.96 | 26.67 | 0.75× |

### Firefox Android JS

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.04 | 2.13 | 2.22 | 0.96× |
| `invert.batch.1024` | 2.64 | 25.37 | 2.05 | 12.36× |
| `apply.scalar` | 1.47 | 1.63 | 1.56 | 1.05× |
| `invert.scalar` | 2.31 | 1.93 | 1.96 | 0.98× |
| `scale.translate` | 17.38 | 25.60 | 9.57 | 2.68× |
| `constrain.bounded` | 33.54 | 32.62 | 27.38 | 1.19× |
| `constrain.unbounded` | 30.39 | 32.28 | 24.91 | 1.30× |
| `rescaleX.linear` | 169.35 | 1395.09 | 825.26 | 1.69× |
| `rescaleX.into` | 169.84 | 1388.89 | 270.56 | 5.13× |
| `gesture.wheel` | 73.01 | 89.29 | 57.44 | 1.55× |
| `gesture.pinch` | 58.83 | 54.05 | 48.34 | 1.12× |

### Firefox Android Wasm

| Case | Upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `apply.batch.1024` | 2.04 | 2.27 | 2.55 | 0.89× |
| `invert.batch.1024` | 2.64 | 21.67 | 2.69 | 8.05× |
| `apply.scalar` | 1.47 | 2.40 | 2.36 | 1.02× |
| `invert.scalar` | 2.31 | 2.55 | 2.58 | 0.99× |
| `scale.translate` | 17.38 | 11.50 | 7.31 | 1.57× |
| `constrain.bounded` | 33.54 | 10.51 | 8.70 | 1.21× |
| `constrain.unbounded` | 30.39 | 11.22 | 7.61 | 1.47× |
| `rescaleX.linear` | 169.35 | 616.78 | 457.49 | 1.35× |
| `rescaleX.into` | 169.84 | 664.89 | 191.48 | 3.47× |
| `gesture.wheel` | 73.01 | 45.82 | 29.47 | 1.55× |
| `gesture.pinch` | 58.83 | 22.89 | 21.90 | 1.05× |

## Runtime identification

- **macOS release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "macos_arm64"`
- **iOS release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "ios_arm64"`
- **Android release**: `3.14.0-315.3.beta (beta) (Thu Oct 22 14:42:43 2026 -0700) on "android_arm64"`
- **Chrome desktop**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36`
- **Firefox desktop**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:161.0) Gecko/20100101 Firefox/161.0`
- **Safari desktop**: `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0.1 Safari/605.1.15`
- **Chrome Android**: `Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36`
- **Firefox Android**: `Mozilla/5.0 (Android 17; Mobile; rv:160.0) Gecko/160.0 Firefox/160.0`
