# d3-scale port performance

This file records the speed figures of `flutter_d3_scale_port` against upstream `d3-scale` v4.0.2
across Node.js, macOS native AOT, Flutter `--release` builds on macOS, iOS, and Android, desktop
browsers (Chrome, Firefox, Safari), and mobile browsers (Chrome and Firefox on Android). Each
faster form is recorded under row `adapt-scale-fast-forms` in [differences.md](differences.md) and
verified against literal generic/closure implementations and Node.js reference vectors by
`test/port/faster_forms_test.dart` and `test/port/reference_test.dart`.

## 1. Test bed

- Apple M3 Max, macOS 27.0.1, on AC power (2026-11-29).
- Flutter `beta` (3.50.0-0.4.pre, Dart 3.14.0), Node.js v24.22.1 (`darwin-arm64`).
- iPhone 17 Pro (`ios-arm64`) — Flutter AOT `--release` IPA (`Runner.app`).
- Pixel 8a, Android 17 (API 37) — Flutter AOT `--release` APK (`android-arm64`), Mobile Chrome 158,
  and Mobile Firefox 160.
- Desktop browsers on macOS: Chrome 158, Firefox 161, Safari 27.0.1.
- Instrument: `tool/bench/d3_scale_bench.dart` and `tool/bench/d3_scale_bench.mjs` run 25 identical
  workloads (`ns/op`, median across 9 timed CLI/native batches or 7 timed browser batches after
  warmup, lower is better):
  - 10,000 mappings each for `linear.call`, `linear.invert`, `linear.clamp`, `linear.round`,
    `linear.poly` (3-stop polylinear), `pow.call` (`exponent = 2`), `sqrt.call`, `log.call`,
    `symlog.call`, `radial.call`, `utc.call`, `utc.invert`, `sequential.call`, `diverging.call`,
    `quantize.call`, `quantile.call`, `threshold.call`, `ordinal.call`, `band.call`, and
    `point.call`.
  - 1,000 calls each for `linear.ticks`, `linear.tickFormat`, `linear.nice`, `log.ticks`, and
    `utc.ticks`.
- Baseline runs compile with `-Dd3_scale.baseline=true`, turning off all fast forms of row
  `adapt-scale-fast-forms` (falling back to literal `bimap`/`polymap` closures, `d3-array`
  `bisect`, per-call transform closures, and band-start lists).

## 2. Baseline vs optimized (macOS CLI: Node.js, AOT, dart2js, dart2wasm)

Optimizations applied (row `adapt-scale-fast-forms`):

1. **Lazy inline 2-point affine & shifted-affine continuous fast paths (`lib/src/continuous.dart`,
   `lib/src/time.dart`):** lazily computes fast-path coefficients on first `call`/`invert` (zero
   mutation overhead during `domain`/`range`/`nice`), using affine `m * x + b` for moderate numeric
   domains with exact endpoints, shifted affine `r0 + (x - d0) * slope` for `ScaleTime<double>` and
   large domains (avoiding cancellation at `~1e12` ms), and inline transform/clamp/round paths with
   zero closures. Speeds up `linear.call_10000` by **6.38×** on AOT (**4.88× faster than Node.js**),
   **7.95×** on `dart2js`, and **5.22×** on `dart2wasm`; speeds up `linear.invert_10000` by **7.01×**
   on AOT (**9.08× faster than Node.js**); and speeds up `utc.call_10000` by **2.77×** on AOT
   (**16.09× faster than Node.js**), **8.53×** on `dart2js`, and **4.65×** on `dart2wasm`.
2. **Closed-set `_Transform` dispatch & `exponent == 2` specialization (`lib/src/continuous.dart`,
   `lib/src/pow.dart`, `lib/src/math.dart`):** switches transform kinds inline without closure calls,
   specializes `exponent == 2` to `square`/`sqrt` instead of `Math.pow`, and uses fast non-negative
   `_log1pNonNeg` skipping Kahan division whenever `(1 + y) - 1 == y`. Cuts `pow.call_10000` by
   **2.08×** on AOT and **4.34×** on `dart2wasm`, and `radial.call_10000` by **2.79×** on AOT and
   **4.36×** on `dart2wasm`.
3. **Flat `Float64List` polylinear and discretizing binary search (`lib/src/continuous.dart`,
   `lib/src/math.dart`, `lib/src/quantize.dart`, `lib/src/quantile.dart`, `lib/src/threshold.dart`,
   `lib/src/sequentialQuantile.dart`):** replaces per-segment closures and generic `List<double>`
   dispatch with unboxed `Float64List` binary search. Cuts `threshold.call_10000` by **10.17×** on
   AOT, **8.08×** on `dart2js`, and **9.75×** on `dart2wasm`; cuts `linear.poly_10000` by **3.05×**
   on `dart2js` and **2.78×** on `dart2wasm`; and cuts `quantize`/`quantile` by **1.48×–3.63×**.
4. **O(1) hash-index `ScaleBand`/`ScalePoint` arithmetic and zero-allocation
   `ScaleSequential`/`ScaleDiverging` (`lib/src/band.dart`, `lib/src/sequential.dart`,
   `lib/src/diverging.dart`):** computes `start + step * i` directly from the cached index without
   materializing a band-start list and maps sequential/diverging domains via precomputed reciprocals
   with inline branch clamping.

On macOS CLI benchmarks, **macOS AOT beats Node.js on 25/25 workloads** (up to **21.86× faster** on
`utc.ticks_1000` and **16.09× faster** on `utc.call_10000`), **`dart2wasm` beats Node.js on 25/25
workloads** (up to **21.64× faster** on `utc.call_10000`), and **`dart2js` beats Node.js on 24/25
workloads** (up to **29.04× faster** on `utc.invert_10000`).

| Case | Node.js | AOT base → opt | AOT / Node | dart2js base → opt | dart2wasm base → opt |
|---|---:|---|---:|---|---|
| `linear.call_10000` | 64,431 | 84,184 → **13,200** (6.38×) | **0.20×** | 91,082 → **11,451** (7.95×) | 120,734 → **23,127** (5.22×) |
| `linear.invert_10000` | 118,315 | 91,398 → **13,033** (7.01×) | **0.11×** | 32,635 → **11,518** (2.83×) | 126,570 → **22,826** (5.54×) |
| `linear.clamp_10000` | 221,573 | 87,578 → **43,793** (2.00×) | **0.20×** | 139,000 → **49,896** (2.79×) | 136,813 → **39,061** (3.50×) |
| `linear.round_10000` | 209,285 | 92,844 → **41,375** (2.24×) | **0.20×** | 123,102 → **59,309** (2.08×) | 144,242 → **46,863** (3.08×) |
| `linear.poly_10000` | 261,304 | 104,281 → **62,469** (1.67×) | **0.24×** | 180,984 → **59,391** (3.05×) | 174,156 → **62,734** (2.78×) |
| `pow.call_10000` | 261,623 | 86,375 → **41,574** (2.08×) | **0.16×** | 156,961 → **112,305** (1.40×) | 189,008 → **43,582** (4.34×) |
| `sqrt.call_10000` | 242,477 | 82,957 → **41,520** (2.00×) | **0.17×** | 139,219 → **71,789** (1.94×) | 137,547 → **48,068** (2.86×) |
| `log.call_10000` | 379,628 | 110,383 → **56,670** (1.95×) | **0.15×** | 233,969 → **213,039** (1.10×) | 167,742 → **83,879** (2.00×) |
| `symlog.call_10000` | 471,998 | 154,750 → **96,363** (1.61×) | **0.20×** | 424,266 → **295,703** (1.43×) | 247,266 → **110,344** (2.24×) |
| `radial.call_10000` | 293,268 | 92,199 → **33,027** (2.79×) | **0.11×** | 140,570 → **59,984** (2.34×) | 131,969 → **30,288** (4.36×) |
| `utc.call_10000` | 556,904 | 96,051 → **34,617** (2.77×) | **0.06×** | 183,945 → **21,558** (8.53×) | 119,570 → **25,736** (4.65×) |
| `utc.invert_10000` | 691,095 | 116,473 → **47,867** (2.43×) | **0.07×** | 112,688 → **23,801** (4.73×) | 120,352 → **47,338** (2.54×) |
| `sequential.call_10000` | 72,099 | 44,973 → **44,311** (1.01×) | **0.61×** | 15,434 → **10,221** (1.51×) | 71,000 → **59,959** (1.18×) |
| `diverging.call_10000` | 86,604 | 46,195 → **44,273** (1.04×) | **0.51×** | 17,965 → **26,293** (0.68×) | 70,285 → **53,699** (1.31×) |
| `quantize.call_10000` | 128,006 | 102,246 → **64,754** (1.58×) | **0.51×** | 140,094 → **40,406** (3.47×) | 75,008 → **43,875** (1.71×) |
| `quantile.call_10000` | 111,197 | 72,871 → **49,131** (1.48×) | **0.44×** | 149,852 → **41,283** (3.63×) | 60,668 → **35,609** (1.70×) |
| `threshold.call_10000` | 104,846 | 608,563 → **59,818** (10.17×) | **0.57×** | 324,703 → **40,201** (8.08×) | 446,813 → **45,824** (9.75×) |
| `ordinal.call_10000` | 240,339 | 64,621 → **64,043** (1.01×) | **0.27×** | 81,359 → **79,766** (1.02×) | 134,781 → **133,000** (1.01×) |
| `band.call_10000` | 271,851 | 76,227 → **63,605** (1.20×) | **0.23×** | 109,770 → **96,523** (1.14×) | 136,328 → **142,367** (0.96×) |
| `point.call_10000` | 262,360 | 76,207 → **63,879** (1.19×) | **0.24×** | 110,527 → **85,555** (1.29×) | 135,680 → **141,664** (0.96×) |
| `linear.ticks_1000` | 76,517 | 35,039 → **35,688** (0.98×) | **0.47×** | 131,031 → 128,961 (1.02×) | 43,979 → **43,770** (1.00×) |
| `linear.tickFormat_1000` | 519,655 | 283,219 → **283,266** (1.00×) | **0.55×** | 229,547 → **215,555** (1.06×) | 253,281 → **250,828** (1.01×) |
| `linear.nice_1000` | 529,889 | 163,188 → **198,078** (0.82×) | **0.37×** | 190,125 → **212,617** (0.89×) | 192,773 → **175,766** (1.10×) |
| `log.ticks_1000` | 846,710 | 355,141 → **366,828** (0.97×) | **0.43×** | 195,219 → **184,734** (1.06×) | 220,078 → **216,063** (1.02×) |
| `utc.ticks_1000` | 5,002,771 | 222,469 → **228,805** (0.97×) | **0.05×** | 396,563 → **377,438** (1.05×) | 293,859 → **291,766** (1.01×) |

## 3. Native Flutter Release Builds: macOS, iOS & Android (ns/op)

Measured in standalone Flutter `--release` builds (`darwin-arm64`, `ios-arm64`, and
`android-arm64`):

- **macOS M3 Max Flutter AOT:** beats desktop M3 Max Node.js on **all 25/25 workloads** (up to
  **19.10× faster** on `utc.ticks_1000`, **14.95× faster** on `utc.call_10000`, **10.63× faster**
  on `utc.invert_10000`, and **9.13× faster** on `linear.invert_10000`).
- **iPhone 17 Pro iOS Flutter AOT:** beats desktop M3 Max Node.js on **all 25/25 workloads** (up to
  **23.96× faster** on `utc.ticks_1000`, **15.83× faster** on `utc.call_10000`, **10.15× faster**
  on `linear.invert_10000`, and **5.75× faster** on `linear.call_10000`).
- **Pixel 8a Android 17 Flutter AOT:** beats desktop M3 Max Node.js on **23/25 workloads**, and
  beats Mobile Chrome upstream JS on the same Pixel 8a on **all 25/25 workloads** (up to **18.22×
  faster** on `utc.ticks_1000`, **11.97× faster** on `radial.call_10000`, and **6.78× faster** on
  `pow.call_10000`).

| Case | Node.js upstream | macOS M3 Max AOT | iPhone 17 Pro iOS AOT | Pixel 8a Android AOT | Pixel Chrome JS | Android AOT vs Pixel JS |
|---|---:|---:|---:|---:|---:|---:|
| `linear.call_10000` | 64,431 | **13,739** | **11,213** | **24,543** | 126,563 | **5.16× faster** |
| `linear.invert_10000` | 118,315 | **12,964** | **11,659** | **24,396** | 160,937 | **6.60× faster** |
| `linear.clamp_10000` | 221,573 | **43,316** | **33,121** | **59,064** | 284,375 | **4.81× faster** |
| `linear.round_10000` | 209,285 | **40,570** | **34,404** | **70,352** | 296,875 | **4.22× faster** |
| `linear.poly_10000` | 261,304 | **64,414** | **45,084** | **76,938** | 384,375 | **5.00× faster** |
| `pow.call_10000` | 261,623 | **41,297** | **32,598** | **61,727** | 418,750 | **6.78× faster** |
| `sqrt.call_10000` | 242,477 | **39,217** | **32,961** | **66,707** | 406,250 | **6.09× faster** |
| `log.call_10000` | 379,628 | **56,113** | **46,432** | **109,449** | 462,500 | **4.23× faster** |
| `symlog.call_10000` | 471,998 | **101,777** | **75,270** | **161,242** | 562,500 | **3.49× faster** |
| `radial.call_10000` | 293,268 | **32,916** | **31,162** | **42,803** | 512,500 | **11.97× faster** |
| `utc.call_10000` | 556,904 | **37,248** | **35,172** | 607,625 | 1,037,500 | **1.71× faster** |
| `utc.invert_10000` | 691,095 | **64,984** | **65,484** | **651,219** | 1,475,000 | **2.26× faster** |
| `sequential.call_10000` | 72,099 | **47,574** | **54,646** | 77,813 | 143,750 | **1.85× faster** |
| `diverging.call_10000` | 86,604 | **47,922** | **53,928** | **78,770** | 145,312 | **1.84× faster** |
| `quantize.call_10000` | 128,006 | **67,926** | **48,652** | **83,199** | 212,500 | **2.55× faster** |
| `quantile.call_10000` | 111,197 | **49,650** | **35,070** | **62,723** | 201,562 | **3.21× faster** |
| `threshold.call_10000` | 104,846 | **63,152** | **45,189** | **77,891** | 193,750 | **2.49× faster** |
| `ordinal.call_10000` | 240,339 | **66,414** | **56,875** | **143,109** | 418,750 | **2.93× faster** |
| `band.call_10000` | 271,851 | **68,785** | **59,141** | **129,203** | 440,625 | **3.41× faster** |
| `point.call_10000` | 262,360 | **67,797** | **62,410** | **137,031** | 425,000 | **3.10× faster** |
| `linear.ticks_1000` | 76,517 | **38,344** | **26,713** | **54,674** | 114,844 | **2.10× faster** |
| `linear.tickFormat_1000` | 519,655 | **323,047** | **204,164** | **485,703** | 900,000 | **1.85× faster** |
| `linear.nice_1000` | 529,889 | **223,250** | **171,305** | **297,984** | 937,500 | **3.15× faster** |
| `log.ticks_1000` | 846,710 | **386,047** | **311,563** | **566,813** | 968,750 | **1.71× faster** |
| `utc.ticks_1000` | 5,002,771 | **261,875** | **208,797** | **537,750** | 9,800,000 | **18.22× faster** |

## 4. Desktop & Mobile Browsers (ns/op)

Each cell shows `upstream JS / dart2js / dart2wasm` (fastest highlighted in bold):

- **Desktop Chrome 158:** `dart2wasm` beats upstream JS on **all 25/25 workloads** (up to **22.74×
  faster** on `utc.call_10000`, **22.62× faster** on `utc.invert_10000`, and **21.67× faster** on
  `utc.ticks_1000`); `dart2js` beats upstream JS on **24/25 workloads** (up to **38.24× faster** on
  `utc.invert_10000`).
- **Pixel 8a Mobile Chrome 158:** `dart2wasm` beats upstream JS on **all 25/25 workloads** (up to
  **23.71× faster** on `utc.call_10000` and **22.24× faster** on `utc.ticks_1000`); `dart2js` beats
  upstream JS on **23/25 workloads** (up to **50.59× faster** on `utc.call_10000`).
- **Desktop Firefox 161:** `dart2js` beats upstream JS on **22/25 workloads** (up to **8.57×
  faster** on `utc.ticks_1000`); `dart2wasm` beats upstream JS on **18/25 workloads** (up to
  **8.00× faster** on `radial.call_10000`).
- **Desktop Safari 27.0.1:** `dart2js` beats upstream JS on **21/25 workloads** (up to **25.60×
  faster** on `utc.invert_10000`); `dart2wasm` beats upstream JS on **19/25 workloads** (up to
  **28.00× faster** on `utc.call_10000`).
- **Pixel 8a Mobile Firefox 160:** `dart2js` beats upstream JS on **22/25 workloads** (up to
  **8.57× faster** on `utc.ticks_1000`); `dart2wasm` beats upstream JS on **17/25 workloads** (up
  to **12.00× faster** on `radial.call_10000`).

| Case | Chrome 158 (up / js / wasm) | Firefox 161 (up / js / wasm) | Safari 27.0.1 (up / js / wasm) | Pixel Chrome 158 (up / js / wasm) | Pixel Firefox 160 (up / js / wasm) |
|---|---|---|---|---|---|
| `linear.call_10000` | 38,281 / **12,207** / 20,508 | 234,375 / 125,000 / **101,563** | 58,594 / 35,156 / **13,672** | 126,563 / **18,164** / 31,641 | 117,188 / 66,406 / **35,156** |
| `linear.invert_10000` | 107,031 / 25,586 / **19,727** | 312,500 / 125,000 / **93,750** | 42,969 / 31,250 / **13,672** | 160,937 / **18,162** / 31,639 | 203,125 / 66,406 / **35,156** |
| `linear.clamp_10000` | 210,938 / 49,609 / **35,938** | 500,000 / 343,750 / **281,250** | 70,313 / 58,594 / **29,297** | 284,375 / 167,172 / **61,719** | 343,750 / 187,500 / **140,625** |
| `linear.round_10000` | 170,313 / **32,422** / 40,629 | 468,750 / 437,500 / **281,250** | 93,750 / 54,688 / **35,156** | 296,875 / 143,734 / **70,313** | 343,750 / 234,375 / **140,625** |
| `linear.poly_10000` | 253,125 / **60,938** / 64,063 | 750,000 / 468,750 / **343,750** | 156,250 / 101,563 / **50,781** | 384,375 / 262,469 / **92,180** | 500,000 / 312,500 / **187,500** |
| `pow.call_10000` | 268,750 / 106,242 / **39,848** | 625,000 / 343,750 / **281,250** | 140,625 / 117,188 / **35,156** | 418,750 / 199,984 / **70,313** | 437,500 / 218,750 / **171,875** |
| `sqrt.call_10000` | 256,250 / 108,594 / **42,578** | 687,500 / 531,250 / **312,500** | 140,625 / 125,000 / **35,156** | 406,250 / 209,375 / **81,242** | 406,250 / 218,750 / **171,875** |
| `log.call_10000` | 284,375 / 148,438 / **66,406** | 875,000 / 812,500 / **562,500** | 171,875 / 125,000 / **101,563** | 462,500 / 296,875 / **131,234** | 468,750 / 343,750 / **281,250** |
| `symlog.call_10000` | 350,000 / 192,188 / **90,625** | 1,000,000 / 937,500 / **687,500** | 234,375 / 156,250 / **109,375** | 562,500 / 453,125 / **167,203** | 625,000 / 468,750 / **312,500** |
| `radial.call_10000` | 265,625 / 74,992 / **24,414** | 750,000 / 234,375 / **93,750** | 171,875 / 62,500 / **17,578** | 512,500 / 210,938 / **44,535** | 562,500 / 171,875 / **46,875** |
| `utc.call_10000` | 537,500 / 30,469 / **23,633** | 750,000 / 156,250 / **125,000** | 437,500 / 42,969 / **15,625** | 1,037,500 / **20,508** / 43,754 | 468,750 / 85,938 / **58,594** |
| `utc.invert_10000` | 918,750 / **24,023** / 40,625 | **27,344** / 468,750 / 343,750 | 500,000 / **19,531** / 42,969 | 1,475,000 / 179,688 / **87,492** | **19,531** / 312,500 / 281,250 |
| `sequential.call_10000` | 61,719 / **21,094** / 43,746 | 187,500 / **117,188** / 234,375 | 62,500 / **7,324** / 62,500 | 143,750 / 107,023 / **84,375** | 109,375 / **70,313** / 125,000 |
| `diverging.call_10000` | 77,344 / **24,023** / 38,281 | 250,000 / **156,250** / 234,375 | 70,313 / **7,813** / 70,313 | 145,312 / 114,070 / **72,664** | 125,000 / **93,750** / 125,000 |
| `quantize.call_10000` | 126,562 / 42,578 / **40,625** | 750,000 / 312,500 / **171,875** | 171,875 / **70,313** / **70,313** | 212,500 / 206,266 / **67,195** | 406,250 / 218,750 / **85,938** |
| `quantile.call_10000` | 106,250 / 38,281 / **33,203** | 562,500 / 281,250 / **156,250** | 125,000 / 50,781 / **39,063** | 201,562 / 196,891 / **54,688** | 343,750 / 203,125 / **70,313** |
| `threshold.call_10000` | 103,906 / **39,844** / 42,574 | 937,500 / 281,250 / **218,750** | 109,375 / 70,313 / **46,875** | 193,750 / 203,125 / **61,719** | 343,750 / 203,125 / **109,375** |
| `ordinal.call_10000` | 189,062 / **84,375** / 107,031 | 500,000 / **375,000** / 562,500 | **93,750** / 156,250 / 140,625 | 418,750 / **179,688** / 201,547 | 234,375 / **218,750** / 375,000 |
| `band.call_10000` | 210,938 / **86,719** / 107,031 | 437,500 / **312,500** / 625,000 | **93,750** / 109,375 / 156,250 | 440,625 / **176,578** / 192,203 | 234,375 / **203,125** / 781,250 |
| `point.call_10000` | 203,125 / **96,875** / 102,344 | 437,500 / **312,500** / 625,000 | **93,750** / 109,375 / 156,250 | 425,000 / 389,047 / **201,563** | 234,375 / **187,500** / 312,500 |
| `linear.ticks_1000` | 63,281 / 206,234 / **43,359** | 234,375 / **203,125** / 234,375 | 203,125 / 54,688 / **46,875** | 114,844 / 506,188 / **64,836** | 132,813 / **117,188** / **117,188** |
| `linear.tickFormat_1000` | 468,750 / **187,500** / 220,313 | 1,625,000 / **1,000,000** / 1,375,000 | 437,500 / **218,750** / 437,500 | 900,000 / 456,250 / **396,906** | 1,000,000 / **625,000** / 1,125,000 |
| `linear.nice_1000` | 487,500 / 204,688 / **109,375** | 812,500 / 1,125,000 / **625,000** | 187,500 / 406,250 / **156,250** | 937,500 / 537,500 / **212,500** | 531,250 / 687,500 / **375,000** |
| `log.ticks_1000` | 606,250 / 182,813 / **176,547** | **468,750** / 1,125,000 / 1,250,000 | 468,750 / **218,750** / 281,250 | 968,750 / 518,813 / **281,250** | **343,750** / 687,500 / 625,000 |
| `utc.ticks_1000` | 5,350,000 / 346,875 / **246,875** | 15,000,000 / **1,750,000** / 2,750,000 | 5,000,000 / 406,250 / **343,750** | 9,800,000 / 812,500 / **440,625** | 7,500,000 / **875,000** / 1,437,500 |
