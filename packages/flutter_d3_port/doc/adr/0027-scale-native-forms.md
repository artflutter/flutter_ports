# D3 ADR 0027: Native forms of d3-scale

- Status: accepted (2026-11-28): its code and the tests of section Tests pass.
- Date: 2026-11-28
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md), [D3 ADR 0010](0010-native-values-and-factories.md), [D3 ADR 0011](0011-interpolate-native-forms.md), [D3 ADR 0016](0016-format-native-forms.md), [D3 ADR 0017](0017-array-native-forms.md), [D3 ADR 0021](0021-time-native-forms.md), [D3 ADR 0025](0025-time-format-native-forms.md), [ADR 0011](../../../../docs/adr/0011-public-library-exports-every-file.md)

## Context

`d3-scale` 4.0.2 maps abstract data to visual values: continuous scales (`scaleLinear`, `scalePow`,
`scaleSqrt`, `scaleLog`, `scaleSymlog`, `scaleRadial`, `scaleIdentity`, `scaleTime`, `scaleUtc`),
sequential and diverging scales (`scaleSequential*`, `scaleDiverging*`,
`scaleSequentialQuantile`), discretizing scales (`scaleQuantize`, `scaleQuantile`,
`scaleThreshold`), ordinal scales (`scaleOrdinal`, `scaleBand`, `scalePoint`, `scaleImplicit`) and
the number tick format `tickFormat`. It depends on d3-array, d3-format, d3-interpolate, d3-time and
d3-time-format.

Upstream builds each scale as a closure with function properties that are getters and setters by
`arguments.length`, shares private module functions (`transformer`, `linearish`, `loggish`,
`powish`, `symlogish`, `nice`, `initRange`, `initInterpolator`), coerces every domain value with
`+x`, interpolates any range value with the generic `d3.interpolate`, returns `undefined` for
unknown inputs, stores either the symbol `scaleImplicit` or any value in `ordinal.unknown()`, and
takes JS `Date` values (or numbers) in the time scales. `src/colors.js` is not imported by any
module (n/a).

Following [D3 ADR 0007](0007-native-dart-forms.md) (zero JS runtime),
[D3 ADR 0008](0008-module-packages.md) (one package per D3 module) and
[D3 ADR 0009](0009-native-spec-harness.md) (native `package:test` specs and Node.js reference
tests), `d3-scale` 4.0.2 is ported as the package `flutter_d3_scale_port`, with **zero
`dynamic`**, **zero `Object?` escape hatches where generics apply**, **zero JS runtime** and no
Flutter import in `package:flutter_d3_scale_port/d3_scale.dart`.

## Decision

1. **One library, the modules as parts.** `lib/src/index.dart` (the port of `src/index.js`) is
   the library; each other module of `src/` is a `part` of it at its mapped path
   (`src/linear.js` → `lib/src/linear.dart`), as the quadtree port does. The scales share their
   private engine, as the upstream modules share their non-exported functions, with no public
   "protected" API. `d3_scale.dart` exports `src/index.dart` and `src/upstream.dart` (ADR 0011);
   `flutter_d3_scale_port.dart` re-exports `d3_scale.dart` and adds no Flutter wrapper. The
   dependencies are the ports of the upstream dependencies: `flutter_d3_array_port`,
   `flutter_d3_format_port`, `flutter_d3_interpolate_port`, `flutter_d3_time_port` and
   `flutter_d3_time_format_port`.

2. **Typed scale classes with getters and setters.** Each scale is a `final class`: `domain`,
   `range`, `clamp`, `interpolate`, `interpolator`, `unknown`, `exponent`, `base`, `constant`,
   `padding`, `paddingInner`, `paddingOuter`, `align` and `round` are getters and setters (a plain
   field where the setter has no effect beyond storing), so a chain of upstream reads
   `scaleLinear()..domain = [0, 100]..range = [0, 960]`. `nice`, `rangeRound` return the scale.
   The tick count is a `num` (upstream passes `Infinity` to `ticks` and to the log `tickFormat`).
   The hierarchy:
   - `ContinuousScale<D, R>` (abstract, the port of `transformer()`): `ScaleLinear<R>`,
     `ScalePow<R>`, `ScaleLog<R>`, `ScaleSymlog<R>` (`D = num`) and `ScaleTime<R>`
     (`D = DateTime`), with `R call(D)`, `D invert(num)`, `copy()`. `ScaleRadial` and
     `ScaleIdentity` are scales of numbers (`double call(num)`).
   - `ScaleSequential<R>` with the subclasses `ScaleSequentialLog<R>`, `ScaleSequentialPow<R>`,
     `ScaleSequentialSymlog<R>`; `ScaleDiverging<R>` with `ScaleDivergingLog<R>`,
     `ScaleDivergingPow<R>`, `ScaleDivergingSymlog<R>`; `ScaleSequentialQuantile<R>`.
   - `ScaleQuantize<R>` (`invertExtent(R) -> (double, double)`, `thresholds()`),
     `ScaleQuantile<R>` (`invertExtent(R) -> (double, double)`, `quantiles()`),
     `ScaleThreshold<D extends Comparable<Object>, R>` (`invertExtent(R) -> (D?, D?)`).
   - `ScaleOrdinal<D, R>` (`R? call(D)`), `ScaleBand<D>` and `ScalePoint<D>` (`double? call(D)`,
     `bandwidth`, `step`).
   - `linearish`, `loggish`, `powish` and `symlogish` are private mixins.

3. **Numeric and generic range constructors.** A factory whose upstream default range is
   numeric returns the scale of a `double` range: `scaleLinear`, `scalePow`, `scaleSqrt`,
   `scaleLog`, `scaleSymlog`, `scaleTime`, `scaleUtc`, `scaleQuantize` and `scaleThreshold`
   (`ScaleThreshold<num, double>`), with the inline fast forms of item 7. Its `...Of<R>` twin
   (`scaleLinearOf<R>`, `scalePowOf<R>`, `scaleSqrtOf<R>`, `scaleLogOf<R>`, `scaleSymlogOf<R>`,
   `scaleTimeOf<R>`, `scaleUtcOf<R>`, `scaleQuantizeOf<R>`, `scaleThresholdOf<D, R>`) takes a
   required typed range and an optional `InterpolatorFactory<R>` (default: the generic
   `interpolate<R>` of d3-interpolate, which interpolates numbers, d3-color colors, dates and
   lists). The other factories are generic: `scaleOrdinal<D, R>`, `scaleBand<D>`,
   `scalePoint<D>`, `scaleQuantile<R>`, and the sequential and diverging factories, which take a
   required `Interpolator<R>` (`R Function(double t)`), so `scaleSequential(interpolateViridis)`
   and `scaleDiverging(interpolateRdBu)` of d3-scale-chromatic infer `R = Rgb`. Upstream's
   identity default interpolator is `(t) => t`. The factories take the named parameters `domain`
   and `range` in place of the `arguments.length` switch of `initRange`. `rangeRound` of the
   continuous, sequential and diverging scales is an extension of the scales of a `double`
   range, since `interpolateRound` takes numbers. `invert` converts the range values to numbers
   (a number, or the time of a date; NaN otherwise), as upstream `+value`.

4. **Unknown values.** `unknown` is a nullable `R?` (`null` is upstream `undefined`). With no
   unknown value, an input that has no range value (a NaN input, an empty range) gives NaN when
   `R` admits a double (`double`, `num`, `Object`), else an `ArgumentError`, since a non-nullable
   `R` cannot hold `undefined`. The ordinal, band and point scales return `R?`/`double?`: an
   input outside their domain is routine there.

5. **The `scaleImplicit` sentinel.** `ordinal.unknown` is a `sealed class OrdinalUnknown<R>`:
   `ScaleImplicit` (an `OrdinalUnknown<Never>`, so the constant `scaleImplicit` is an
   `OrdinalUnknown<R>` for each `R`) or `OrdinalUnknownValue<R>(value)`. A `switch` on it is
   exhaustive. The domain index is a `HashMap<D, int>` keyed by `==` and `hashCode`, as the
   `InternMap` of upstream keys by the primitive value (dates by their time).

6. **`DateTime` time scales.** `ScaleTime<R>` takes and returns native `DateTime` values: local
   ones for `scaleTime`, UTC ones for `scaleUtc` (`invert`, `domain`, `ticks`), truncated to
   milliseconds as a JS `Date`. `ticks(count)` and `ticksByInterval(TimeInterval)`,
   `nice(count)` and `niceByInterval(TimeInterval?)` split the upstream count-or-interval
   argument; `tickFormat` returns `String Function(DateTime)` (the multi-scale format of
   d3-time-format by default). A `DateTime` is never invalid, so an inversion that gives no time
   (NaN) throws an `ArgumentError`.

7. **Fast forms (row `adapt-scale-fast-forms`).** A 2-point continuous scale of a `double`
   range with `interpolateNumber` or `interpolateRound` lazily precomputes its fast-path
   coefficients on first `call`/`invert` (so `domain`/`range`/`nice` mutations incur no extra
   overhead): unclamped identity scales use precomputed affine `m * x + b` coefficients (for
   moderate domains where both endpoints round exactly) or shifted affine `r0 + (x - d0) * slope`
   (for `ScaleTime<double>` and large domains, avoiding cancellation at `~1e12` ms), while
   clamped, rounded, and transformed 2-point scales inline the transform (`exponent == 2`
   specialized to `square`/`sqrt`) with zero closures. Polylinear numeric scales (`n > 2`) use
   flat `Float64List` domain/range/delta tables with inline binary search instead of per-segment
   closures. The transforms (log, pow, sqrt, square, symlog) are a closed set switched inline,
   not closures. The band and point scales look up the index in a hash map and compute
   `start + step * i` in O(1) with no list of band starts. The quantize, quantile, threshold,
   and sequential-quantile scales bisect an unboxed `Float64List` inline. The sequential and
   diverging scales multiply by precomputed reciprocals with no allocation.
   `--define=d3_scale.baseline=true` turns the fast forms off for the baseline columns of
   `doc/performance.md`. Dart lacks `Math.log10`, `Math.log2`, `Math.log1p` and `Math.expm1`: the
   port computes them with exact results for the powers of the base (log ticks depend on
   `floor(log10(1000)) == 3`) and Kahan's forms for `log1p` and `expm1`.

## Rejected

- One untyped `Scale` class with `Object?` domains and ranges: loses static typing of every call.
- `dynamic`-typed getter/setter methods of one argument (`domain([...])`): Dart has no
  `arguments.length`; getters and setters with cascades read as the upstream chains.
- Returning `R?` from the continuous scales: forces a null check on every call of a scale whose
  input is valid; NaN or an explicit `unknown` covers the NaN input.
- A public engine (`transformer`, `linearish` as public classes or `@protected` members of
  `package:meta`): the part files share the engine privately.
- Unconditional `m * x + b` on `ScaleTime<double>`: subtracting `m * d0` from `m * x` when
  `d0 ~ 1e12` ms loses ~10 bits of precision; shifted affine `r0 + (x - d0) * slope` avoids
  cancellation while keeping a single multiply-add.

## Consequences

- Upstream code such as `d3.scaleLinear([0, 100], [0, 960]).nice()` reads
  `scaleLinear(domain: [0, 100], range: [0, 960]).nice()` with full static types.
- Color scales take the typed interpolators of `flutter_d3_scale_chromatic_port` with no cast.
- All 19 upstream test files (433 cases), the Node.js reference parity tests and the faster-form
  twin tests run with no `dart:io` import on the VM (also with `--experimental-faster-testing`),
  in Chrome with JavaScript and with WebAssembly.

## Tests

- `packages/flutter_d3_scale_port/test/*_test.dart` (the 19 upstream test files, 433 cases)
- `packages/flutter_d3_scale_port/test/port/reference_test.dart` (Node.js d3-scale v4.0.2 parity)
- `packages/flutter_d3_scale_port/test/port/faster_forms_test.dart` (fast forms against the
  generic upstream forms)
- `packages/flutter_d3_scale_port/test/upstream_test.dart` (upstream pin and `.gitmodules`)
- `packages/flutter_d3_port/test/port/d3/index_test.dart` (bundle re-export test)
