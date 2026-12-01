# D3 ADR 0031: Native forms of d3-ease

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md)

## Context

d3-ease 3.0.1 exports 31 easing functions. Nine of them are functions with function properties:
`polyIn.exponent(e)`, `backIn.overshoot(s)`, `elasticIn.amplitude(a)` and
`elasticIn.period(p)` return a new function of the same kind. Each function coerces its argument
with `+t`. A Dart port must give each of these forms a static type, with no `dynamic`, no
`Object?` parameter and no JS runtime. Flutter animates with a `Curve`, so an app also needs each
easing as a `Curve`. d3-ease is BSD-3-Clause, with two copyright lines.

## Decision

1. `typedef EaseFunction = double Function(double t);`. A plain easing (linear, quad, cubic,
   sin, exp, circle, bounce) is a top-level function of its module file, for example
   `double quadIn(double t)`.
2. A parameterized easing is a const object of a final callable class:
   `EasePolyIn`, `EasePolyOut` and `EasePolyInOut` of the sealed `EasePoly` (`exponent(num e)`),
   the three classes of the sealed `EaseBack` (`overshoot(num s)`) and the three classes of the
   sealed `EaseElastic` (`amplitude(num a)`, `period(num p)`). Each parameter method returns the
   class of its receiver: `easeElasticOut.amplitude(1.2).period(0.4)` is an `EaseElasticOut`.
   The three families implement `Ease`, the interface with `double call(double t)`.
3. `lib/src/index.dart` holds each of the 31 exports as a constant of its module easing:
   `const EaseFunction easeQuad = quadInOut;`, `const EasePolyIn easePolyIn = polyIn;`. An
   alias is identical to its target, as `strictEqual` upstream.
4. An object keeps the values of the upstream closure as final fields: the exponent, the
   overshoot, `Math.max(1, a)`, `p / tau` and the phase `asin(1 / a) * p`. The default elastic
   objects are const, with the doubles of upstream as literals.
5. The faster forms: a whole exponent from 0 to 32 multiplies in place of `Math.pow` (unrolled
   for 2, 3 and 4), `EaseBackInOut` keeps `s + 1`, and the kernels carry the `prefer-inline`
   pragmas of the VM, dart2js and dart2wasm. Figures: `doc/performance.md` of the package.
6. `pow`, `sin`, `cos`, `asin` and `sqrt` are `dart:math` as it is. The endpoints 0 and 1 of the
   31 exports equal upstream exactly.
7. `lib/d3_ease.dart` imports no Flutter library. `lib/flutter_d3_ease_port.dart` adds
   `final class D3EaseCurve extends Curve` with `ease` and `toCurve()` on an `EaseFunction` and on
   an `Ease`.
8. The package `LICENSE` is the upstream `LICENSE`: the BSD-3-Clause text with
   `Copyright 2010-2021 Mike Bostock` and `Copyright 2001 Robert Penner`. The `REUSE.toml` table
   lists the same two lines. The holder of the headers is `Mike Bostock` (D3 ADR 0001 item 8).

## Rejected

- One class with a mode enum for In, Out and InOut: a call tests the mode, and `exponent` cannot
  return the exact kind.
- A closure in a wrapper class, as upstream: each call is an indirect call, 4 to 6 times slower
  on AOT.
- `exp(x * ln2)` in place of `pow(2, x)`: `tpmt(1)` is then not exactly 0.

## Consequences

- The 32 upstream cases of `+t` coercion and of extra arguments do not compile. They keep their
  names and skip as `diverges: adapt-ease-typed-api`.
- `easeQuadIn` is a constant of a function type: a call through it is a call of a function value.
- A whole exponent can differ from `Math.pow` in the last bits.

## Tests

- `packages/flutter_d3_ease_port/test/*_test.dart`
- `packages/flutter_d3_ease_port/test/port/reference_test.dart`
- `packages/flutter_d3_ease_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_ease_port/test/port/ease_curve_test.dart`
- `packages/flutter_d3_ease_port/test/port/typed_api_test.dart`
- `apps/d3_demo/test/ease_page_test.dart`
