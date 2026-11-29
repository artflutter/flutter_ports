# flutter_d3_scale_port

A native, pure-Dart, fully statically typed port of
[d3-scale](https://github.com/d3/d3-scale) **4.0.2**: continuous (`ScaleLinear`, `ScalePow`,
`ScaleLog`, `ScaleSymlog`, `ScaleRadial`, `ScaleIdentity`), native `DateTime` time scales
(`ScaleTime`, `scaleTime`, `scaleUtc`), sequential & diverging scales (`ScaleSequential`,
`ScaleSequentialLog`, `ScaleSequentialPow`, `ScaleSequentialSymlog`, `ScaleSequentialQuantile`,
`ScaleDiverging`, `ScaleDivergingLog`, `ScaleDivergingPow`, `ScaleDivergingSymlog`), discretizing
scales (`ScaleQuantize`, `ScaleQuantile`, `ScaleThreshold`), ordinal & layout scales
(`ScaleOrdinal`, `ScaleBand`, `ScalePoint`, `scaleImplicit`), and `tickFormat` — with **zero
`dynamic`**, **zero Flutter import**, and **zero JavaScript runtime**.

```dart
import 'package:flutter_d3_scale_chromatic_port/d3_scale_chromatic.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';

// 1. Continuous linear scale with nice(), ticks(), and invert()
final x = scaleLinear(domain: [0, 96], range: [0, 800]).nice();
x(25); // 200.0
x.invert(200); // 25.0
x.ticks(5).map(x.tickFormat(5)); // ['0', '20', '40', '60', '80', '100']

// 2. Native DateTime UTC time scale
final t = scaleUtc(
  domain: [DateTime.utc(2024), DateTime.utc(2025)],
  range: [0, 600],
);
t(DateTime.utc(2024, 7)); // ~298.36
t.invert(300); // 2024-07-02 00:00:00.000Z

// 3. Band scale for bar charts
final bars = scaleBand<String>(domain: ['A', 'B', 'C'], range: [0, 300])
  ..padding = 0.2;
bars('B'); // start position in px
bars.bandwidth; // bar width in px

// 4. Sequential color scale with d3-scale-chromatic (typed Rgb!)
final color = scaleSequential(interpolateViridis, domain: [0, 100]);
final mid = color(50); // Rgb
```

## Installing

```sh
dart pub add flutter_d3_scale_port
```

- **Pure Dart (zero Flutter import):**
  `import 'package:flutter_d3_scale_port/d3_scale.dart';`
  (or `import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';`)
  Compiles cleanly for Dart VM, native AOT, JavaScript (`dart2js`), and WebAssembly (`dart2wasm`).

## API

- **Continuous numeric scales:** `ScaleLinear<R>` (`scaleLinear`, `scaleLinearOf<R>`),
  `ScalePow<R>` (`scalePow`, `scalePowOf<R>`, `scaleSqrt`, `scaleSqrtOf<R>`), `ScaleLog<R>`
  (`scaleLog`, `scaleLogOf<R>`), `ScaleSymlog<R>` (`scaleSymlog`, `scaleSymlogOf<R>`),
  `ScaleRadial` (`scaleRadial`), `ScaleIdentity` (`scaleIdentity`).
- **Time scales:** `ScaleTime<R>` (`scaleTime`, `scaleTimeOf<R>`, `scaleUtc`, `scaleUtcOf<R>`)
  with native `DateTime` domains, `ticks`/`ticksByInterval`, `nice`/`niceByInterval`, `tickFormat`,
  and `invert`.
- **Sequential & diverging scales:** `ScaleSequential<R>` (`scaleSequential`, `scaleSequentialLog`,
  `scaleSequentialPow`, `scaleSequentialSqrt`, `scaleSequentialSymlog`),
  `ScaleSequentialQuantile<R>` (`scaleSequentialQuantile`), `ScaleDiverging<R>` (`scaleDiverging`,
  `scaleDivergingLog`, `scaleDivergingPow`, `scaleDivergingSqrt`, `scaleDivergingSymlog`) taking
  typed `Interpolator<R>` (`R Function(double t)`).
- **Discretizing scales:** `ScaleQuantize<R>` (`scaleQuantize`, `scaleQuantizeOf<R>`,
  `invertExtent(R) -> (double, double)`), `ScaleQuantile<R>` (`scaleQuantile`, `quantiles()`,
  `invertExtent(R) -> (double, double)`), `ScaleThreshold<D extends Comparable<Object>, R>`
  (`scaleThreshold`, `scaleThresholdOf<D, R>`, `invertExtent(R) -> (D?, D?)`).
- **Ordinal & layout scales:** `ScaleOrdinal<D, R>` (`scaleOrdinal`, sealed `OrdinalUnknown<R>`
  with `scaleImplicit` / `OrdinalUnknownValue<R>`), `ScaleBand<D>` (`scaleBand`, `bandwidth`,
  `step`, `padding`/`paddingInner`/`paddingOuter`, `align`, `round`), `ScalePoint<D>`
  (`scalePoint`).
- **Formatting:** `tickFormat(num start, num stop, num count, [String? specifier])`.

## Performance

Benchmarked on Apple M3 Max (Node.js v24.22.1, macOS CLI/Flutter AOT, Chrome 158, Firefox 161,
Safari 27.0.1), iPhone 17 Pro (iOS AOT `--release`), and Pixel 8a (Android 17 AOT `--release`,
Mobile Chrome 158, Mobile Firefox 160). All values are median **ns/op** (lower is better; see
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_scale_port/doc/performance.md)
for the complete 25-case breakdown including baseline vs optimized).

- **Native AOT:** both macOS M3 Max and iPhone 17 Pro Flutter AOT beat desktop Node.js on **all
  25/25 workloads** (up to **23.96× faster** on `utc.ticks_1000`, **15.83× faster** on
  `utc.call_10000`, and **10.15× faster** on `linear.invert_10000`); Pixel 8a Android AOT beats
  Mobile Chrome upstream JS on **all 25/25 workloads** (up to **18.22× faster**).
- **Web (`dart2wasm` & `dart2js`):** `dart2wasm` beats upstream JS on **all 25/25 workloads** in
  both Desktop Chrome (up to **22.74× faster**) and Mobile Chrome (up to **23.71× faster**), and
  `dart2js` beats upstream JS on **24/25** in Desktop Chrome (up to **38.24× faster**), **23/25**
  in Mobile Chrome (up to **50.59× faster**), **22/25** in Desktop & Mobile Firefox, and **21/25**
  in Safari.

### Native AOT vs Node.js (ns/op)

| Case | Node.js upstream | macOS AOT | iPhone 17 Pro iOS AOT | Pixel 8a Android AOT | Pixel Chrome JS |
|---|---:|---:|---:|---:|---:|
| `linear.call_10000` | 64,431 | **13,739** | **11,213** | **24,543** | 126,563 |
| `linear.invert_10000` | 118,315 | **12,964** | **11,659** | **24,396** | 160,937 |
| `linear.poly_10000` | 261,304 | **64,414** | **45,084** | **76,938** | 384,375 |
| `pow.call_10000` | 261,623 | **41,297** | **32,598** | **61,727** | 418,750 |
| `log.call_10000` | 379,628 | **56,113** | **46,432** | **109,449** | 462,500 |
| `symlog.call_10000` | 471,998 | **101,777** | **75,270** | **161,242** | 562,500 |
| `radial.call_10000` | 293,268 | **32,916** | **31,162** | **42,803** | 512,500 |
| `utc.call_10000` | 556,904 | **37,248** | **35,172** | 607,625 | 1,037,500 |
| `quantize.call_10000` | 128,006 | **67,926** | **48,652** | **83,199** | 212,500 |
| `threshold.call_10000` | 104,846 | **63,152** | **45,189** | **77,891** | 193,750 |
| `band.call_10000` | 271,851 | **68,785** | **59,141** | **129,203** | 440,625 |
| `utc.ticks_1000` | 5,002,771 | **261,875** | **208,797** | **537,750** | 9,800,000 |

### Desktop & Mobile Browsers (ns/op, `upstream / dart2js / dart2wasm`)

| Case | Chrome 158 | Firefox 161 | Safari 27.0.1 | Pixel Chrome 158 | Pixel Firefox 160 |
|---|---|---|---|---|---|
| `linear.call_10000` | 38,281 / **12,207** / 20,508 | 234,375 / 125,000 / **101,563** | 58,594 / 35,156 / **13,672** | 126,563 / **18,164** / 31,641 | 117,188 / 66,406 / **35,156** |
| `linear.invert_10000` | 107,031 / 25,586 / **19,727** | 312,500 / 125,000 / **93,750** | 42,969 / 31,250 / **13,672** | 160,937 / **18,162** / 31,639 | 203,125 / 66,406 / **35,156** |
| `linear.poly_10000` | 253,125 / **60,938** / 64,063 | 750,000 / 468,750 / **343,750** | 156,250 / 101,563 / **50,781** | 384,375 / 262,469 / **92,180** | 500,000 / 312,500 / **187,500** |
| `log.call_10000` | 284,375 / 148,438 / **66,406** | 875,000 / 812,500 / **562,500** | 171,875 / 125,000 / **101,563** | 462,500 / 296,875 / **131,234** | 468,750 / 343,750 / **281,250** |
| `utc.call_10000` | 537,500 / 30,469 / **23,633** | 750,000 / 156,250 / **125,000** | 437,500 / 42,969 / **15,625** | 1,037,500 / **20,508** / 43,754 | 468,750 / 85,938 / **58,594** |
| `quantize.call_10000` | 126,562 / 42,578 / **40,625** | 750,000 / 312,500 / **171,875** | 171,875 / **70,313** / **70,313** | 212,500 / 206,266 / **67,195** | 406,250 / 218,750 / **85,938** |
| `threshold.call_10000` | 103,906 / **39,844** / 42,574 | 937,500 / 281,250 / **218,750** | 109,375 / 70,313 / **46,875** | 193,750 / 203,125 / **61,719** | 343,750 / 203,125 / **109,375** |
| `band.call_10000` | 210,938 / **86,719** / 107,031 | 437,500 / **312,500** / 625,000 | **93,750** / 109,375 / 156,250 | 440,625 / **176,578** / 192,203 | 234,375 / **203,125** / 781,250 |
| `utc.ticks_1000` | 5,350,000 / 346,875 / **246,875** | 15,000,000 / **1,750,000** / 2,750,000 | 5,000,000 / 406,250 / **343,750** | 9,800,000 / 812,500 / **440,625** | 7,500,000 / **875,000** / 1,437,500 |

## Upstream

- Upstream: [d3/d3-scale](https://github.com/d3/d3-scale) `v4.0.2` (`d3ScaleVersion`).
- Differences from upstream:
  [doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_scale_port/doc/differences.md).
- Full benchmark report:
  [doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_scale_port/doc/performance.md).

## License

ISC (matching upstream `d3-scale`). See [LICENSE](LICENSE). This project is not affiliated with the
D3 project or Observable.
