# d3-ease performance

Measured on 2026-12-01 between 02:00 and 04:30. The values are **nanoseconds per evaluation**
(lower is better). Each case sweeps 1024 values of `t` from 0 to 1. After 200 ms of warmup, nine
batches of 2000 sweeps run, and the table gives the median batch. A checksum consumes each
result. The same workload runs on three code bases:

- **Upstream**: d3-ease 3.0.1 at the pin, in Node.js or in the same browser.
- **Baseline**: the first literal port, frozen in `test/port/baseline_ease.dart`. Each
  parameterized easing is a closure of a `custom` function, as upstream, and each power is
  `math.pow`. The first baseline run came before the optimized code existed.
- **Optimized**: the package.

`tool/bench/run_bench.dart` builds and runs each target, and `tool/bench/report.dart` writes
[benchmark_results.json](benchmark_results.json) (the raw data, with the user agents, the
minimum and the maximum of each case) and the tables below.

## Environment

- Apple M3 Max, macOS 27.0.1. Flutter 3.50.0-0.4.pre, Dart 3.14.0-315.3.beta.
- Node.js v24.22.1 (V8 13.6), darwin-arm64.
- iPhone 17 Pro (iOS 27.3) and Pixel 8a (Android 17), Flutter release builds.
- The CLI rows use `dart compile exe`, `dart compile js -O4` and `dart compile wasm -O2`; the JS
  and Wasm builds run in Node.js.
- The browser rows use the same JS and Wasm builds in a page: Chrome 158, Firefox 161 and
  Safari 27.0.1 on the Mac, Chrome 158 and Firefox 160 on the Pixel. The Pixel loads the page
  through `adb reverse`, because Chrome on Android blocks a LAN address.

## How to read the tables

- Firefox and Safari clamp `performance.now()` to 1 ms. A batch has 2,048,000 evaluations, so
  their values are multiples of about 0.49 ns. A difference of one or two steps is not a result.
- In Chrome, the second dart2js page of one browser session ran up to 8 times slower than the
  first page, also with the same code: the optimized JS build of `linear` took 3.0 ns as the
  second page and 0.7 ns as the first page. The first matrix always ran the baseline first, so
  it was not fair. Thus the optimized JS column of each browser comes from a first page in a new
  browser session (`?label=<browser>-first&mode=js-opt`). The baseline JS is always a first page.
- Each value is one run of nine batches. The Chrome desktop leg ran three times and agreed.
  A difference under about 10% can be noise.
- The "Node.js desktop" column of the native and CLI rows is the desktop Node.js value. It is a
  reference workload, not a value of the same hardware.

## Faster forms

D3 ADR 0031 item 5 and the row `adapt-ease-fast-forms` give the forms:

1. A whole exponent from 0 to 32 multiplies in place of `Math.pow` (`_power` of
   `lib/src/poly.dart`). The exponents 2, 3 and 4 are unrolled. The loop and `math.pow` stay out
   of line on the VM and with dart2wasm, so that the kernel inlines. Before this split, the
   exponent 4 took 3.3 ns on AOT; after it, 1.4 ns. On AOT, `poly.in.3` is 5 times faster, and
   `poly.out.4` 9 times.
2. Each parameterized easing is a const object of a final class, with the values of the
   upstream closure as fields. A direct call replaces a closure call. On AOT, `back.inOut` is 5.6
   times faster, the elastic easings 1.6 times, and the creation of an easing 2.4 to 3.6 times.
3. `EaseBackInOut` keeps `s + 1`, and the default elastic objects keep the doubles of upstream:
   a call computes no `asin`, and a creation of a default computes nothing.
4. The kernels carry the `prefer-inline` pragmas of the VM, dart2js and dart2wasm. With dart2wasm,
   the baseline calls cost 7 to 25 ns; the optimized calls cost 0.7 to 3 ns, except the cases with
   `pow`, `sin` and `cos`.

`easeExp` keeps `pow(2, -10t)`: `exp(t·ln 2)` would change `tpmt(1)` from exactly 0.

## Slower cases

These optimized values are slower than the baseline by more than 10%, in the final matrix:

- `poly.in.2.5` (a non-integer exponent) in Firefox desktop JS, Chrome Android JS and Firefox
  Android JS: 8.3 → 12.7, 14.6 → 20.8 and 17.6 → 21.5 ns. Both builds call `Math.pow`. An extra
  build that moved `Math.pow` into the inlined kernel gave the same 12.2 ns in Firefox, so the
  call level is not the cause. The code stays as measured.
- `bounce.inOut` in Chrome Android JS: 2.4 → 10.7 ns in two runs. The dart2js output of both
  builds is one loop with two calls of `bounceOut`; the optimized build adds one call level, which
  V8 inlines on the desktop (1.2 ns). It is an engine result on that device.
- `elastic.out` in Firefox Android JS: 26.9 → 45.9 ns. The first matrix gave 26.4 ns for the same
  code, so this value is noise.
- `back.inOut` with dart2js in Node.js: 0.80 → 1.80 ns. Chrome desktop gives 0.78 → 0.78 ns.

## Demo page

`tool/bench/run_bench.dart demo` adds the Ease page to the harness. The entry shows the elastic
easing and records the `FrameTiming` of 600 frames after 120 frames of warmup, in a profile build.
The widget test `apps/d3_demo/test/ease_page_test.dart` proves the rebuild counts: over 120
frames, the page, the controls, the chips and the sliders rebuild 0 times, the static curve and
lane layers repaint 0 times, the curve path builds 0 times, and only the readout and the two
motion layers update.

| Device | Frames | Build p50 | Build p95 | Build max | Raster p50 | Raster p95 | Raster max | Over 8.33 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| macOS, M3 Max | 657 | 0.69 ms | 1.08 ms | 3.14 ms | 1.27 ms | 1.83 ms | 3.35 ms | 0 |
| Pixel 8a | 711 | 2.10 ms | 3.50 ms | 4.82 ms | 3.85 ms | 4.96 ms | 5.59 ms | 0 |

## Full results

### macOS CLI AOT

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 0.67 | 0.70 | 0.96× |
| `quad.inOut` | 0.82 | 0.70 | 0.70 | 1.00× |
| `cubic.inOut` | 0.78 | 0.72 | 0.80 | 0.91× |
| `poly.in.3` | 7.74 | 4.86 | 0.93 | 5.25× |
| `poly.inOut.3` | 9.21 | 4.82 | 0.85 | 5.67× |
| `poly.in.2.5` | 8.02 | 11.14 | 8.41 | 1.32× |
| `poly.out.4` | 13.00 | 12.08 | 1.36 | 8.91× |
| `sin.inOut` | 6.33 | 3.73 | 3.87 | 0.96× |
| `exp.inOut` | 7.26 | 9.76 | 6.53 | 1.49× |
| `circle.inOut` | 0.77 | 0.96 | 0.95 | 1.01× |
| `bounce.out` | 2.42 | 0.90 | 0.89 | 1.01× |
| `bounce.inOut` | 3.17 | 1.26 | 1.27 | 0.99× |
| `back.inOut` | 1.28 | 4.87 | 0.81 | 6.00× |
| `elastic.out` | 14.48 | 14.70 | 9.41 | 1.56× |
| `elastic.inOut` | 15.21 | 16.15 | 10.42 | 1.55× |
| `create.poly` | 13.92 | 22.21 | 5.67 | 3.91× |
| `create.elastic` | 48.27 | 86.38 | 34.35 | 2.51× |

### macOS CLI dart2js in Node.js

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 0.69 | 0.70 | 0.99× |
| `quad.inOut` | 0.82 | 0.80 | 0.81 | 0.98× |
| `cubic.inOut` | 0.78 | 0.81 | 0.84 | 0.96× |
| `poly.in.3` | 7.74 | 7.81 | 0.78 | 10.00× |
| `poly.inOut.3` | 9.21 | 9.27 | 0.82 | 11.24× |
| `poly.in.2.5` | 8.02 | 7.85 | 8.29 | 0.95× |
| `poly.out.4` | 13.00 | 8.28 | 1.12 | 7.39× |
| `sin.inOut` | 6.33 | 6.43 | 6.24 | 1.03× |
| `exp.inOut` | 7.26 | 6.22 | 6.15 | 1.01× |
| `circle.inOut` | 0.77 | 0.81 | 0.80 | 1.01× |
| `bounce.out` | 2.42 | 0.92 | 0.94 | 0.98× |
| `bounce.inOut` | 3.17 | 1.28 | 1.21 | 1.06× |
| `back.inOut` | 1.28 | 0.80 | 1.80 | 0.45× |
| `elastic.out` | 14.48 | 13.42 | 13.41 | 1.00× |
| `elastic.inOut` | 15.21 | 14.33 | 14.47 | 0.99× |
| `create.poly` | 13.92 | 7.30 | 1.76 | 4.14× |
| `create.elastic` | 48.27 | 47.85 | 15.51 | 3.08× |

### macOS CLI dart2wasm in Node.js

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 6.70 | 0.73 | 9.24× |
| `quad.inOut` | 0.82 | 7.33 | 0.82 | 8.94× |
| `cubic.inOut` | 0.78 | 7.43 | 0.77 | 9.71× |
| `poly.in.3` | 7.74 | 25.16 | 0.73 | 34.33× |
| `poly.inOut.3` | 9.21 | 31.62 | 2.16 | 14.62× |
| `poly.in.2.5` | 8.02 | 25.07 | 8.80 | 2.85× |
| `poly.out.4` | 13.00 | 29.59 | 0.97 | 30.45× |
| `sin.inOut` | 6.33 | 12.19 | 6.51 | 1.87× |
| `exp.inOut` | 7.26 | 17.98 | 8.36 | 2.15× |
| `circle.inOut` | 0.77 | 7.34 | 1.10 | 6.68× |
| `bounce.out` | 2.42 | 7.43 | 1.01 | 7.39× |
| `bounce.inOut` | 3.17 | 9.43 | 2.79 | 3.38× |
| `back.inOut` | 1.28 | 8.12 | 1.07 | 7.61× |
| `elastic.out` | 14.48 | 27.50 | 14.46 | 1.90× |
| `elastic.inOut` | 15.21 | 35.74 | 17.10 | 2.09× |
| `create.poly` | 13.92 | 39.20 | 5.75 | 6.82× |
| `create.elastic` | 48.27 | 83.15 | 15.30 | 5.43× |

### macOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 0.67 | 0.68 | 0.98× |
| `quad.inOut` | 0.82 | 0.71 | 0.69 | 1.03× |
| `cubic.inOut` | 0.78 | 0.77 | 0.70 | 1.11× |
| `poly.in.3` | 7.74 | 4.84 | 1.13 | 4.27× |
| `poly.inOut.3` | 9.21 | 4.94 | 0.83 | 5.91× |
| `poly.in.2.5` | 8.02 | 10.24 | 8.29 | 1.24× |
| `poly.out.4` | 13.00 | 11.69 | 1.33 | 8.80× |
| `sin.inOut` | 6.33 | 3.71 | 3.68 | 1.01× |
| `exp.inOut` | 7.26 | 9.47 | 6.47 | 1.47× |
| `circle.inOut` | 0.77 | 0.96 | 0.93 | 1.03× |
| `bounce.out` | 2.42 | 0.90 | 0.88 | 1.02× |
| `bounce.inOut` | 3.17 | 1.24 | 1.24 | 1.00× |
| `back.inOut` | 1.28 | 4.60 | 0.84 | 5.48× |
| `elastic.out` | 14.48 | 14.87 | 9.65 | 1.54× |
| `elastic.inOut` | 15.21 | 15.83 | 10.66 | 1.48× |
| `create.poly` | 13.92 | 21.30 | 5.39 | 3.95× |
| `create.elastic` | 48.27 | 85.20 | 35.76 | 2.38× |

### iOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 0.58 | 0.60 | 0.98× |
| `quad.inOut` | 0.82 | 0.63 | 0.63 | 1.00× |
| `cubic.inOut` | 0.78 | 0.64 | 0.64 | 1.00× |
| `poly.in.3` | 7.74 | 5.32 | 0.61 | 8.79× |
| `poly.inOut.3` | 9.21 | 5.33 | 0.67 | 7.97× |
| `poly.in.2.5` | 8.02 | 8.57 | 6.39 | 1.34× |
| `poly.out.4` | 13.00 | 7.96 | 1.21 | 6.59× |
| `sin.inOut` | 6.33 | 3.34 | 3.35 | 1.00× |
| `exp.inOut` | 7.26 | 6.20 | 4.75 | 1.30× |
| `circle.inOut` | 0.77 | 0.80 | 0.81 | 0.99× |
| `bounce.out` | 2.42 | 0.75 | 0.76 | 1.00× |
| `bounce.inOut` | 3.17 | 0.93 | 0.96 | 0.96× |
| `back.inOut` | 1.28 | 5.42 | 0.69 | 7.80× |
| `elastic.out` | 14.48 | 12.35 | 7.44 | 1.66× |
| `elastic.inOut` | 15.21 | 13.49 | 7.98 | 1.69× |
| `create.poly` | 13.92 | 19.35 | 4.09 | 4.74× |
| `create.elastic` | 48.27 | 67.67 | 26.61 | 2.54× |

### Android Flutter release

| Case | Node.js desktop | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.66 | 1.73 | 1.72 | 1.01× |
| `quad.inOut` | 0.82 | 1.72 | 1.76 | 0.98× |
| `cubic.inOut` | 0.78 | 1.74 | 1.77 | 0.98× |
| `poly.in.3` | 7.74 | 7.80 | 1.72 | 4.53× |
| `poly.inOut.3` | 9.21 | 8.05 | 1.78 | 4.53× |
| `poly.in.2.5` | 8.02 | 17.65 | 14.07 | 1.25× |
| `poly.out.4` | 13.00 | 18.96 | 2.66 | 7.13× |
| `sin.inOut` | 6.33 | 7.90 | 7.77 | 1.02× |
| `exp.inOut` | 7.26 | 17.45 | 16.42 | 1.06× |
| `circle.inOut` | 0.77 | 2.00 | 2.02 | 0.99× |
| `bounce.out` | 2.42 | 1.73 | 1.76 | 0.98× |
| `bounce.inOut` | 3.17 | 2.12 | 2.23 | 0.95× |
| `back.inOut` | 1.28 | 8.00 | 1.81 | 4.42× |
| `elastic.out` | 14.48 | 31.81 | 24.92 | 1.28× |
| `elastic.inOut` | 15.21 | 33.65 | 26.51 | 1.27× |
| `create.poly` | 13.92 | 34.28 | 8.33 | 4.11× |
| `create.elastic` | 48.27 | 144.41 | 65.51 | 2.20× |

### Chrome desktop JS

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 3.42 | 0.68 | 0.64 | 1.08× |
| `quad.inOut` | 5.08 | 0.73 | 0.83 | 0.88× |
| `cubic.inOut` | 2.59 | 0.78 | 0.78 | 1.00× |
| `poly.in.3` | 8.54 | 7.81 | 0.73 | 10.67× |
| `poly.inOut.3` | 10.06 | 8.50 | 0.78 | 10.87× |
| `poly.in.2.5` | 8.64 | 7.86 | 7.96 | 0.99× |
| `poly.out.4` | 8.94 | 8.11 | 1.07 | 7.55× |
| `sin.inOut` | 7.32 | 6.20 | 6.30 | 0.98× |
| `exp.inOut` | 10.60 | 6.05 | 6.01 | 1.01× |
| `circle.inOut` | 1.46 | 0.73 | 0.78 | 0.94× |
| `bounce.out` | 5.22 | 0.93 | 0.93 | 1.00× |
| `bounce.inOut` | 5.71 | 1.32 | 1.22 | 1.08× |
| `back.inOut` | 1.42 | 0.78 | 0.78 | 1.00× |
| `elastic.out` | 17.38 | 11.72 | 11.62 | 1.01× |
| `elastic.inOut` | 18.41 | 12.79 | 12.06 | 1.06× |
| `create.poly` | 19.24 | 7.03 | 1.71 | 4.11× |
| `create.elastic` | 76.81 | 13.87 | 13.09 | 1.06× |

### Chrome desktop Wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 3.42 | 2.49 | 1.42 | 1.76× |
| `quad.inOut` | 5.08 | 3.42 | 1.95 | 1.75× |
| `cubic.inOut` | 2.59 | 3.17 | 1.90 | 1.67× |
| `poly.in.3` | 8.54 | 11.67 | 1.27 | 9.19× |
| `poly.inOut.3` | 10.06 | 20.70 | 1.27 | 16.30× |
| `poly.in.2.5` | 8.64 | 12.70 | 8.45 | 1.50× |
| `poly.out.4` | 8.94 | 17.77 | 0.93 | 19.15× |
| `sin.inOut` | 7.32 | 7.18 | 6.30 | 1.14× |
| `exp.inOut` | 10.60 | 9.37 | 7.81 | 1.20× |
| `circle.inOut` | 1.46 | 1.37 | 1.12 | 1.22× |
| `bounce.out` | 5.22 | 1.56 | 0.93 | 1.68× |
| `bounce.inOut` | 5.71 | 2.49 | 2.00 | 1.24× |
| `back.inOut` | 1.42 | 1.76 | 0.93 | 1.89× |
| `elastic.out` | 17.38 | 16.26 | 12.26 | 1.33× |
| `elastic.inOut` | 18.41 | 24.41 | 14.11 | 1.73× |
| `create.poly` | 19.24 | 23.10 | 3.86 | 5.99× |
| `create.elastic` | 76.81 | 43.41 | 13.96 | 3.11× |

### Firefox desktop JS

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.49 | 0.49 | 0.49 | 1.00× |
| `quad.inOut` | 0.98 | 0.98 | 0.98 | 1.00× |
| `cubic.inOut` | 0.98 | 0.98 | 0.98 | 1.00× |
| `poly.in.3` | 1.95 | 1.95 | 0.49 | 4.00× |
| `poly.inOut.3` | 2.93 | 2.93 | 2.93 | 1.00× |
| `poly.in.2.5` | 8.30 | 8.30 | 12.70 | 0.65× |
| `poly.out.4` | 1.95 | 2.44 | 1.95 | 1.25× |
| `sin.inOut` | 3.42 | 3.42 | 3.42 | 1.00× |
| `exp.inOut` | 8.79 | 6.84 | 8.79 | 0.78× |
| `circle.inOut` | 0.98 | 0.98 | 0.98 | 1.00× |
| `bounce.out` | 3.91 | 2.93 | 2.44 | 1.20× |
| `bounce.inOut` | 4.88 | 3.42 | 3.42 | 1.00× |
| `back.inOut` | 0.98 | 3.91 | 0.98 | 4.00× |
| `elastic.out` | 10.25 | 10.74 | 9.77 | 1.10× |
| `elastic.inOut` | 16.60 | 18.07 | 11.23 | 1.61× |
| `create.poly` | 14.16 | 14.16 | 7.32 | 1.93× |
| `create.elastic` | 64.45 | 70.80 | 11.23 | 6.30× |

### Firefox desktop Wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.49 | 5.86 | 0.49 | 12.00× |
| `quad.inOut` | 0.98 | 6.35 | 0.98 | 6.50× |
| `cubic.inOut` | 0.98 | 6.35 | 0.98 | 6.50× |
| `poly.in.3` | 1.95 | 16.11 | 0.49 | 33.00× |
| `poly.inOut.3` | 2.93 | 19.53 | 2.44 | 8.00× |
| `poly.in.2.5` | 8.30 | 24.41 | 11.72 | 2.08× |
| `poly.out.4` | 1.95 | 17.09 | 1.95 | 8.75× |
| `sin.inOut` | 3.42 | 9.77 | 5.86 | 1.67× |
| `exp.inOut` | 8.79 | 17.58 | 11.23 | 1.57× |
| `circle.inOut` | 0.98 | 5.86 | 0.98 | 6.00× |
| `bounce.out` | 3.91 | 6.35 | 0.98 | 6.50× |
| `bounce.inOut` | 4.88 | 9.28 | 2.93 | 3.17× |
| `back.inOut` | 0.98 | 6.84 | 0.98 | 7.00× |
| `elastic.out` | 10.25 | 27.34 | 13.67 | 2.00× |
| `elastic.inOut` | 16.60 | 34.18 | 17.09 | 2.00× |
| `create.poly` | 14.16 | 30.76 | 5.37 | 5.73× |
| `create.elastic` | 64.45 | 86.43 | 34.67 | 2.49× |

### Safari desktop JS

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.49 | 0.49 | 0.49 | 1.00× |
| `quad.inOut` | 0.49 | 0.49 | 0.49 | 1.00× |
| `cubic.inOut` | 0.49 | 0.49 | 0.49 | 1.00× |
| `poly.in.3` | 0.98 | 0.98 | 0.49 | 2.00× |
| `poly.inOut.3` | 0.98 | 0.98 | 0.49 | 2.00× |
| `poly.in.2.5` | 6.84 | 6.84 | 6.84 | 1.00× |
| `poly.out.4` | 1.95 | 1.95 | 0.98 | 2.00× |
| `sin.inOut` | 2.93 | 2.93 | 2.93 | 1.00× |
| `exp.inOut` | 5.37 | 4.88 | 4.88 | 1.00× |
| `circle.inOut` | 0.49 | 0.49 | 0.49 | 1.00× |
| `bounce.out` | 2.93 | 0.98 | 0.98 | 1.00× |
| `bounce.inOut` | 0.98 | 0.98 | 0.98 | 1.00× |
| `back.inOut` | 0.49 | 0.49 | 0.49 | 1.00× |
| `elastic.out` | 7.32 | 7.32 | 7.32 | 1.00× |
| `elastic.inOut` | 8.30 | 8.30 | 8.30 | 1.00× |
| `create.poly` | 5.86 | 2.93 | 1.95 | 1.50× |
| `create.elastic` | 27.34 | 8.79 | 8.79 | 1.00× |

### Safari desktop Wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.49 | 3.42 | 0.49 | 7.00× |
| `quad.inOut` | 0.49 | 4.39 | 2.44 | 1.80× |
| `cubic.inOut` | 0.49 | 3.91 | 0.98 | 4.00× |
| `poly.in.3` | 0.98 | 12.21 | 0.49 | 25.00× |
| `poly.inOut.3` | 0.98 | 18.07 | 3.42 | 5.29× |
| `poly.in.2.5` | 6.84 | 21.48 | 13.67 | 1.57× |
| `poly.out.4` | 1.95 | 15.14 | 1.46 | 10.33× |
| `sin.inOut` | 2.93 | 11.23 | 8.30 | 1.35× |
| `exp.inOut` | 5.37 | 18.55 | 14.16 | 1.31× |
| `circle.inOut` | 0.49 | 4.88 | 2.44 | 2.00× |
| `bounce.out` | 2.93 | 2.93 | 0.98 | 3.00× |
| `bounce.inOut` | 0.98 | 5.86 | 3.42 | 1.71× |
| `back.inOut` | 0.49 | 4.39 | 0.98 | 4.50× |
| `elastic.out` | 7.32 | 25.88 | 19.53 | 1.32× |
| `elastic.inOut` | 8.30 | 33.20 | 22.46 | 1.48× |
| `create.poly` | 5.86 | 19.53 | 4.39 | 4.44× |
| `create.elastic` | 27.34 | 78.13 | 45.90 | 1.70× |

### Chrome Android JS

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 1.76 | 2.05 | 1.85 | 1.11× |
| `quad.inOut` | 1.86 | 1.76 | 2.15 | 0.82× |
| `cubic.inOut` | 1.81 | 1.76 | 1.90 | 0.92× |
| `poly.in.3` | 14.89 | 14.99 | 1.86 | 8.08× |
| `poly.inOut.3` | 16.85 | 16.41 | 1.81 | 9.08× |
| `poly.in.2.5` | 14.89 | 14.60 | 20.75 | 0.70× |
| `poly.out.4` | 15.87 | 15.77 | 2.05 | 7.69× |
| `sin.inOut` | 14.21 | 13.87 | 14.16 | 0.98× |
| `exp.inOut` | 24.85 | 17.33 | 17.68 | 0.98× |
| `circle.inOut` | 2.78 | 2.49 | 2.54 | 0.98× |
| `bounce.out` | 2.29 | 2.10 | 2.05 | 1.02× |
| `bounce.inOut` | 18.95 | 2.44 | 10.69 | 0.23× |
| `back.inOut` | 1.86 | 1.90 | 2.10 | 0.91× |
| `elastic.out` | 34.86 | 35.01 | 31.69 | 1.10× |
| `elastic.inOut` | 35.79 | 36.48 | 31.74 | 1.15× |
| `create.poly` | 27.44 | 26.66 | 6.25 | 4.27× |
| `create.elastic` | 109.13 | 125.68 | 33.30 | 3.77× |

### Chrome Android Wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 1.76 | 1.61 | 0.68 | 2.36× |
| `quad.inOut` | 1.86 | 2.00 | 1.12 | 1.78× |
| `cubic.inOut` | 1.81 | 2.00 | 0.93 | 2.16× |
| `poly.in.3` | 14.89 | 19.53 | 0.73 | 26.67× |
| `poly.inOut.3` | 16.85 | 29.98 | 2.88 | 10.41× |
| `poly.in.2.5` | 14.89 | 20.07 | 15.19 | 1.32× |
| `poly.out.4` | 15.87 | 30.42 | 1.32 | 23.07× |
| `sin.inOut` | 14.21 | 22.90 | 12.11 | 1.89× |
| `exp.inOut` | 24.85 | 19.68 | 17.58 | 1.12× |
| `circle.inOut` | 2.78 | 2.49 | 2.59 | 0.96× |
| `bounce.out` | 2.29 | 2.10 | 1.32 | 1.59× |
| `bounce.inOut` | 18.95 | 3.96 | 3.42 | 1.16× |
| `back.inOut` | 1.86 | 2.88 | 1.42 | 2.03× |
| `elastic.out` | 34.86 | 33.20 | 30.71 | 1.08× |
| `elastic.inOut` | 35.79 | 48.54 | 32.32 | 1.50× |
| `create.poly` | 27.44 | 32.86 | 6.79 | 4.84× |
| `create.elastic` | 109.13 | 81.98 | 30.86 | 2.66× |

### Firefox Android JS

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.98 | 0.98 | 0.98 | 1.00× |
| `quad.inOut` | 1.46 | 1.46 | 0.98 | 1.50× |
| `cubic.inOut` | 0.98 | 1.46 | 1.46 | 1.00× |
| `poly.in.3` | 3.91 | 3.91 | 0.98 | 4.00× |
| `poly.inOut.3` | 4.39 | 5.37 | 4.39 | 1.22× |
| `poly.in.2.5` | 15.63 | 17.58 | 21.48 | 0.82× |
| `poly.out.4` | 4.39 | 4.39 | 3.91 | 1.13× |
| `sin.inOut` | 7.81 | 15.14 | 7.81 | 1.94× |
| `exp.inOut` | 21.00 | 31.74 | 21.00 | 1.51× |
| `circle.inOut` | 1.95 | 1.46 | 1.95 | 0.75× |
| `bounce.out` | 7.32 | 13.18 | 5.37 | 2.45× |
| `bounce.inOut` | 9.77 | 14.16 | 7.32 | 1.93× |
| `back.inOut` | 1.46 | 8.30 | 1.46 | 5.67× |
| `elastic.out` | 26.37 | 26.86 | 45.90 | 0.59× |
| `elastic.inOut` | 34.67 | 37.60 | 47.85 | 0.79× |
| `create.poly` | 25.88 | 32.23 | 20.51 | 1.57× |
| `create.elastic` | 117.19 | 160.16 | 47.85 | 3.35× |

### Firefox Android Wasm

| Case | Upstream | Baseline | Optimized | Baseline / optimized |
|---|---:|---:|---:|---:|
| `linear` | 0.98 | 10.25 | 0.98 | 10.50× |
| `quad.inOut` | 1.46 | 11.23 | 1.46 | 7.67× |
| `cubic.inOut` | 0.98 | 11.23 | 1.46 | 7.67× |
| `poly.in.3` | 3.91 | 32.23 | 0.98 | 33.00× |
| `poly.inOut.3` | 4.39 | 37.11 | 5.86 | 6.33× |
| `poly.in.2.5` | 15.63 | 44.92 | 20.51 | 2.19× |
| `poly.out.4` | 4.39 | 33.20 | 3.42 | 9.71× |
| `sin.inOut` | 7.81 | 21.00 | 12.70 | 1.65× |
| `exp.inOut` | 21.00 | 37.60 | 24.41 | 1.54× |
| `circle.inOut` | 1.95 | 12.21 | 2.44 | 5.00× |
| `bounce.out` | 7.32 | 12.70 | 1.46 | 8.67× |
| `bounce.inOut` | 9.77 | 17.09 | 7.32 | 2.33× |
| `back.inOut` | 1.46 | 13.18 | 1.95 | 6.75× |
| `elastic.out` | 26.37 | 53.71 | 30.27 | 1.77× |
| `elastic.inOut` | 34.67 | 60.55 | 36.13 | 1.68× |
| `create.poly` | 25.88 | 62.99 | 9.77 | 6.45× |
| `create.elastic` | 117.19 | 165.04 | 59.57 | 2.77× |

### Summary

| Target | `poly.in.3` | `back.inOut` | `elastic.out` | `create.elastic` |
|---|---:|---:|---:|---:|
| Node.js upstream | 7.74 | 1.28 | 14.48 | 48.27 |
| macOS CLI AOT | 4.86 → 0.93 | 4.87 → 0.81 | 14.70 → 9.41 | 86.38 → 34.35 |
| macOS CLI dart2js in Node.js | 7.81 → 0.78 | 0.80 → 1.80 | 13.42 → 13.41 | 47.85 → 15.51 |
| macOS CLI dart2wasm in Node.js | 25.16 → 0.73 | 8.12 → 1.07 | 27.50 → 14.46 | 83.15 → 15.30 |
| macOS Flutter release | 4.84 → 1.13 | 4.60 → 0.84 | 14.87 → 9.65 | 85.20 → 35.76 |
| iOS Flutter release | 5.32 → 0.61 | 5.42 → 0.69 | 12.35 → 7.44 | 67.67 → 26.61 |
| Android Flutter release | 7.80 → 1.72 | 8.00 → 1.81 | 31.81 → 24.92 | 144.41 → 65.51 |
| Chrome desktop JS | 7.81 → 0.73 | 0.78 → 0.78 | 11.72 → 11.62 | 13.87 → 13.09 |
| Chrome desktop Wasm | 11.67 → 1.27 | 1.76 → 0.93 | 16.26 → 12.26 | 43.41 → 13.96 |
| Firefox desktop JS | 1.95 → 0.49 | 3.91 → 0.98 | 10.74 → 9.77 | 70.80 → 11.23 |
| Firefox desktop Wasm | 16.11 → 0.49 | 6.84 → 0.98 | 27.34 → 13.67 | 86.43 → 34.67 |
| Safari desktop JS | 0.98 → 0.49 | 0.49 → 0.49 | 7.32 → 7.32 | 8.79 → 8.79 |
| Safari desktop Wasm | 12.21 → 0.49 | 4.39 → 0.98 | 25.88 → 19.53 | 78.13 → 45.90 |
| Chrome Android JS | 14.99 → 1.86 | 1.90 → 2.10 | 35.01 → 31.69 | 125.68 → 33.30 |
| Chrome Android Wasm | 19.53 → 0.73 | 2.88 → 1.42 | 33.20 → 30.71 | 81.98 → 30.86 |
| Firefox Android JS | 3.91 → 0.98 | 8.30 → 1.46 | 26.86 → 45.90 | 160.16 → 47.85 |
| Firefox Android Wasm | 32.23 → 0.98 | 13.18 → 1.95 | 53.71 → 30.27 | 165.04 → 59.57 |
