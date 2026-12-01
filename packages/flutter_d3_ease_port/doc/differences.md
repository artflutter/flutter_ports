# d3-ease port differences

This file lists the hunks of ported code that do not translate the upstream lines. Each hunk
carries the line comment `// DIVERGES(d3-ease): <ID>, <reason>`. `check:headers` pairs each marker
with a row of this file. A port-only file is not a row.

The ID starts with its category: `adapt`, `platform`, `js-semantics`, `harness` or
`not-followed`, as in the [D3 port](../../flutter_d3_port/doc/differences.md). The column "Upstream
file@version:lines" names the pin at which the porter last checked the row. Each bump checks every
row.

The port uses no JS runtime ([D3 ADR 0007](../../flutter_d3_port/doc/adr/0007-native-dart-forms.md)).
[D3 ADR 0031](../../flutter_d3_port/doc/adr/0031-ease-native-forms.md) gives the native forms of
the package.

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-ease-typed-api` | `lib/src/linear.dart` `linear`; `lib/src/ease.dart` `EaseFunction`; each easing of `lib/src/` | d3-ease `src/linear.js`@v3.0.1:1; the `+t`, `+s` and `+e` coercions of each file of `src/` | adapt | `t` is a `double` and the parameters are `num`: a string, an object with `valueOf` or an extra argument does not compile, so the port has no coercion. The 32 upstream cases of these forms (the 31 "coerces" cases and the two extra-argument cases of `easePolyOut`, one of them counted with the coercion cases) keep their names, with the JavaScript body in a comment and the skip `diverges: adapt-ease-typed-api`. | the 77 upstream cases (45 pass, 32 skip); `test/port/typed_api_test.dart` | Re-check the new tests of the release for coercion. |
| `adapt-ease-callable-classes` | `lib/src/poly.dart`, `lib/src/back.dart`, `lib/src/elastic.dart`, `lib/src/ease.dart` `Ease` | d3-ease `src/poly.js`@v3.0.1:3-43, `src/back.js`@v3.0.1:3-37, `src/elastic.js`@v3.0.1:7-46 | adapt | A function with a function property is a const object of a final callable class: `EasePolyIn`, `EasePolyOut` and `EasePolyInOut` (sealed `EasePoly`, `exponent(num)`), the three `EaseBack` classes (`overshoot(num)`) and the three `EaseElastic` classes (`amplitude(num)`, `period(num)`). Each parameter method returns the class of its receiver. The object keeps the values of the upstream closure as fields. `index.dart` holds each export as a constant, so an alias is identical to its target. | the alias cases and the parameter cases of the specs; `test/port/typed_api_test.dart`; `test/port/reference_test.dart` | Re-check new parameter methods and new exports. |
| `adapt-ease-fast-forms` | `lib/src/poly.dart` `_power`, `_powerLoop`; `lib/src/back.dart` `EaseBackInOut`; the const defaults of `lib/src/elastic.dart` | d3-ease `src/poly.js`@v3.0.1:7, 21, 35 (`Math.pow`); `src/back.js`@v3.0.1:31 (`s + 1`); `src/elastic.js`@v3.0.1:8 | adapt | A whole exponent from 0 to 32 multiplies (unrolled for 2, 3 and 4, square and multiply above), in place of `Math.pow`: the result is within a few units in the last place of `pow`, exact for 0 and 1. `EaseBackInOut` keeps `s + 1` of its creation, the same double that upstream computes at each call. The default elastic easings are const objects with the doubles `0.3 / tau` and `asin(1) * p` of upstream. The kernels carry the `prefer-inline` pragmas of the VM, dart2js and dart2wasm. | `test/port/faster_forms_test.dart` against the frozen first port `test/port/baseline_ease.dart` | Re-measure `doc/performance.md`; re-check the defaults. |
| `platform-ease-math-last-bit` | `lib/src/math.dart` `tpmt`; `lib/src/sin.dart`; `lib/src/circle.dart`; `lib/src/elastic.dart` `_phase` | d3-ease `src/math.js`@v3.0.1:2, `src/sin.js`@v3.0.1:5-13, `src/circle.js`@v3.0.1:2-10, `src/elastic.js`@v3.0.1:8-42 | platform | `pow`, `sin`, `cos`, `asin` and `sqrt` are `dart:math` as it is (D3 ADR 0007): on the VM and with dart2wasm, the last bit can differ from V8. DDC and dart2js call the JavaScript `Math`. The reference test compares with a relative tolerance of 1e-12, and exactly at 0, 0.5 and 1 for the 31 exports. | `test/port/reference_test.dart` | Re-run the generator and the reference test. |
