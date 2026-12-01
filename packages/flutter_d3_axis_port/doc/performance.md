# d3-axis performance

Measured on 2026-12-01. All values are **nanoseconds per operation** (lower is better): median of 9 batches after 150 ms warmup, with a checksum consuming every result. The same 10 workloads run on:

- **Upstream (Node.js)**: pinned `third_party/d3-axis` v3.0.0 + `third_party/d3-scale` in Node.js (DOM-free mock selection invoking every upstream callback).
- **Baseline**: frozen faithful port (`test/port/baseline_axis.dart`), calling `scale.copy()`, allocating per-call `center`/`number` closures, growable tick lists, and SVG string building.
- **Optimized**: `packages/flutter_d3_axis_port` (`lib/src/axis.dart`).

## Environment

- **Desktop / CLI**: Apple M3 Max, macOS 27.0.1, Flutter 3.50.0 / Dart 3.14.0, Node.js v24.
- **Native mobile (`--release`)**: iPhone (iOS 27.3, `ios_arm64`) and Pixel 8a (Android 17, `android_arm64`).
- **CLI builds**: `dart compile exe`, `dart compile js -O4` (in Node.js), `dart compile wasm -O2` (in Node.js).
- **Browsers**: Desktop Chrome, Firefox, and Safari on macOS; Mobile Chrome and Firefox on Pixel 8a (same `-O4` JS and `-O2` Wasm builds).

## Optimizations

Documented in D3 ADR 0032 (`adapt-axis-fast-forms`):

1. **Zero-closure tick layout generation**: eliminates per-call `scale.copy()` (which copied `ScaleBand` hash maps on every frame) and per-call `center`/`number` closures; computes `bandShift` inline once and passes `String` labels directly without closure or interpolation.
2. **Pre-sized tick lists & single-pass `Float64List`**: allocates a fixed-length `List<AxisTick<D>>` and `Float64List` together in one pass inside `layout()`, eliminating list growth and secondary position extraction.
3. **Direct `Float64List` coordinate emission**: `Axis.computeTickPositions()` writes projected coordinates directly to a `Float64List` with zero `AxisTick` or label allocations.
4. **Single-pass `CanvasPath` / `UiPathContext` batching**: `Axis.drawTo(context)` and `AxisLayout.draw(context)` emit the domain spine and all tick segments directly into `CanvasPath` in one pass without building intermediate SVG strings.

## CLI (macOS M3 Max — ns/op)

| Workload | Node.js upstream | AOT base | AOT opt | AOT vs base | AOT vs Node | JS base | JS opt | Wasm base | Wasm opt |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 2806 | 1940 | **1117** | 1.74× | 2.51× | 1806 | **1318** | 1492 | **960** |
| `log.layout` | 9354 | 5885 | **5138** | 1.15× | 1.82× | 10867 | **4762** | 5004 | **4415** |
| `band.layout` | 4276 | 2635 | **765** | 3.45× | 5.59× | 2353 | **676** | 1685 | **934** |
| `time.layout` | 25794 | 3349 | **3859** | 0.87× | 6.68× | 10310 | **5245** | 3833 | **3378** |
| `explicit50.layout` | 5964 | 3831 | **1565** | 2.45× | 3.81× | 2144 | **1093** | 2362 | **1700** |
| `linear.positions` | 3149 | 1345 | **123** | 10.96× | 25.67× | 4548 | **359** | 1443 | **201** |
| `band.positions` | 6056 | 3424 | **360** | 9.50× | 16.81× | 2640 | **477** | 1914 | **521** |
| `linear.drawPath` | 4889 | 1597 | **194** | 8.24× | 25.23× | 3689 | **280** | 1442 | **224** |
| `band.drawPath` | 6088 | 2966 | **379** | 7.82× | 16.05× | 3628 | **394** | 1966 | **570** |
| `four.axes.frame` | 21431 | 6245 | **5385** | 1.16× | 3.98× | 11603 | **6568** | 5849 | **3764** |

## Native Flutter `--release` (ns/op)

| Workload | Node.js desktop | macOS base | macOS opt | macOS speedup | iOS base | iOS opt | iOS speedup | Android base | Android opt | Android speedup |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 2806 | 1063 | **887** | 1.20× | 692 | **557** | 1.24× | 1625 | **1337** | 1.22× |
| `log.layout` | 9354 | 5060 | **4587** | 1.10× | 3477 | **3148** | 1.10× | 7358 | **6588** | 1.12× |
| `band.layout` | 4276 | 1413 | **633** | 2.23× | 1005 | **430** | 2.34× | 2325 | **857** | 2.71× |
| `time.layout` | 25794 | 3189 | **2941** | 1.08× | 2178 | **2006** | 1.09× | 6933 | **6174** | 1.12× |
| `explicit50.layout` | 5964 | 1738 | **1374** | 1.27× | 1375 | **1062** | 1.30× | 3055 | **3497** | 0.87× |
| `linear.positions` | 3149 | 1210 | **116** | 10.47× | 808 | **108** | 7.46× | 1916 | **200** | 9.58× |
| `band.positions` | 6056 | 1627 | **280** | 5.82× | 1213 | **204** | 5.94× | 2669 | **413** | 6.46× |
| `linear.drawPath` | 4889 | 1375 | **139** | 9.90× | 915 | **118** | 7.76× | 2094 | **238** | 8.81× |
| `band.drawPath` | 6088 | 1756 | **299** | 5.87× | 1232 | **229** | 5.39× | 2750 | **466** | 5.90× |
| `four.axes.frame` | 21431 | 4305 | **3581** | 1.20× | 3307 | **2494** | 1.33× | 7062 | **5433** | 1.30× |

## Desktop Browsers — macOS M3 Max (ns/op)

### dart2js (`-O4`)

| Workload | Chrome base | Chrome opt | Firefox base | Firefox opt | Safari base | Safari opt |
|---|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 1825 | **1642** | 8000 | **3750** | 1417 | **1000** |
| `log.layout` | 4425 | **3775** | 55250 | **17250** | 4750 | **4250** |
| `band.layout` | 1660 | **810** | 6700 | **4600** | 1000 | **550** |
| `time.layout` | 4167 | **3700** | 15333 | **16667** | 4333 | **3667** |
| `explicit50.layout` | 1800 | **1167** | 6467 | **8867** | 1733 | **1000** |
| `linear.positions` | 2187 | **940** | 6267 | **3000** | 1933 | **133** |
| `band.positions` | 1915 | **520** | 8350 | **2500** | 1300 | **250** |
| `linear.drawPath` | 2320 | **420** | 6400 | **667** | 1733 | **200** |
| `band.drawPath` | 1890 | **315** | 16900 | **2650** | 1250 | **250** |
| `four.axes.frame` | 8775 | **6725** | 23750 | **19250** | 7000 | **5500** |

### dart2wasm (`-O2`)

| Workload | Chrome base | Chrome opt | Firefox base | Firefox opt | Safari base | Safari opt |
|---|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 892 | **700** | 7250 | **4583** | 1500 | **1167** |
| `log.layout` | 3525 | **3200** | 38000 | **27500** | 5750 | **5250** |
| `band.layout` | 1085 | **585** | 13100 | **4200** | 1550 | **800** |
| `time.layout` | 2800 | **2567** | 11333 | **14333** | 4000 | **3667** |
| `explicit50.layout` | 1520 | **1053** | 26667 | **12733** | 3267 | **2600** |
| `linear.positions` | 993 | **140** | 7800 | **1400** | 1600 | **133** |
| `band.positions` | 1170 | **330** | 17350 | **2300** | 1700 | **450** |
| `linear.drawPath` | 1067 | **147** | 17467 | **800** | 1667 | **133** |
| `band.drawPath` | 1205 | **385** | 7200 | **2300** | 1750 | **500** |
| `four.axes.frame` | 3825 | **3100** | 25500 | **23000** | 6250 | **5000** |

## Mobile Browsers — Pixel 8a (ns/op)

| Workload | Chrome JS base | Chrome JS opt | Chrome Wasm base | Chrome Wasm opt | Firefox JS base | Firefox JS opt | Firefox Wasm base | Firefox Wasm opt |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `linear.layout` | 3833 | **3592** | 1758 | **1308** | 3083 | **2667** | 4000 | **3083** |
| `log.layout` | 10075 | **8875** | 5925 | **5250** | 10500 | **9750** | 13750 | **13000** |
| `band.layout` | 4020 | **1670** | 2130 | **1080** | 3950 | **2000** | 3850 | **2050** |
| `time.layout` | 10067 | **8900** | 5133 | **4500** | 9667 | **9000** | 8333 | **7333** |
| `explicit50.layout` | 5800 | **4287** | 2773 | **3087** | 4133 | **3200** | 9400 | **7733** |
| `linear.positions` | 5433 | **1280** | 1880 | **233** | 4200 | **267** | 4400 | **400** |
| `band.positions` | 4295 | **1070** | 2045 | **665** | 5050 | **1400** | 4600 | **1250** |
| `linear.drawPath` | 5467 | **860** | 1933 | **253** | 4267 | **400** | 4800 | **467** |
| `band.drawPath` | 4130 | **640** | 2055 | **685** | 4750 | **1500** | 4650 | **1300** |
| `four.axes.frame` | 21025 | **17075** | 7125 | **5850** | 16250 | **12750** | 17250 | **12750** |

## Demo Page Optimization (`apps/d3_demo`)

The interactive 4-orientation `d3-axis` studio (`apps/d3_demo/lib/pages/axis_page.dart`) isolates its chart + 4-axis canvas inside a `RepaintBoundary` + `CustomPainter(repaint: controller.revision)`, reuses pre-allocated `Paint`/`Path` instances and `AxisPaintCache` (`TextPainter` cached by `(label, TextStyle, TextDirection)`), and scopes numeric readouts and sliders in narrow `ValueListenableBuilder`s. Verified by `apps/d3_demo/test/axis_page_test.dart`:

- Scrubbing domain pan across 30 frames: **0** page rebuilds, **0** scale chip rebuilds, **0** slider rebuilds.
- Scrubbing tick padding across 20 frames (unchanged labels): **0** redundant `TextPainter.layout()` calls.
- Scrubbing domain zoom across 15 frames: **0** page or chip rebuilds (only the active zoom slider and readout update).
