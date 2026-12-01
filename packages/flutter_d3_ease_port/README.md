# flutter_d3_ease_port

A fully typed, native Dart port of **d3-ease 3.0.1**: the 31 easing functions of D3, with typed
parameters and Flutter curves. `package:flutter_d3_ease_port/d3_ease.dart` is pure Dart with no
Flutter import and no JavaScript runtime. It runs on native platforms, JavaScript and
WebAssembly.

```dart
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';

easeCubicInOut(0.25); // 0.0625
easePolyInOut.exponent(4)(0.25); // a new EasePolyInOut
easeBackOut.overshoot(2.5)(0.5); // a new EaseBackOut
easeElasticOut.amplitude(1.2).period(0.4)(0.5); // a new EaseElasticOut

final animation = CurvedAnimation(
  parent: controller,
  curve: easeElasticOut.amplitude(1.2).period(0.4).toCurve(),
);
```

Easing takes a normalized time `t`, typically in `[0, 1]`, and returns the eased time: an
easing changes the speed of an animation along its path.

## Types

| Name | Type | Parameters |
|---|---|---|
| `easeLinear` | `EaseFunction` | |
| `easeQuad`, `easeQuadIn`, `easeQuadOut`, `easeQuadInOut` | `EaseFunction` | |
| `easeCubic`, `easeCubicIn`, `easeCubicOut`, `easeCubicInOut` | `EaseFunction` | |
| `easePoly`, `easePolyIn`, `easePolyOut`, `easePolyInOut` | `EasePolyInOut`, `EasePolyIn`, `EasePolyOut`, `EasePolyInOut` | `exponent(num e)`, default 3 |
| `easeSin`, `easeSinIn`, `easeSinOut`, `easeSinInOut` | `EaseFunction` | |
| `easeExp`, `easeExpIn`, `easeExpOut`, `easeExpInOut` | `EaseFunction` | |
| `easeCircle`, `easeCircleIn`, `easeCircleOut`, `easeCircleInOut` | `EaseFunction` | |
| `easeBounce`, `easeBounceIn`, `easeBounceOut`, `easeBounceInOut` | `EaseFunction` | |
| `easeBack`, `easeBackIn`, `easeBackOut`, `easeBackInOut` | `EaseBackInOut`, `EaseBackIn`, `EaseBackOut`, `EaseBackInOut` | `overshoot(num s)`, default 1.70158 |
| `easeElastic`, `easeElasticIn`, `easeElasticOut`, `easeElasticInOut` | `EaseElasticOut`, `EaseElasticIn`, `EaseElasticOut`, `EaseElasticInOut` | `amplitude(num a)`, default 1; `period(num p)`, default 0.3 |

`EaseFunction` is `double Function(double t)`. `EasePoly`, `EaseBack` and `EaseElastic` are
sealed families of final callable classes that implement `Ease`. Each parameter method returns
the class of its receiver, so a derived easing keeps its static type:

```dart
final EasePolyIn quartic = easePolyIn.exponent(4);
final EaseElasticInOut wobble = easeElasticInOut.amplitude(1.5).period(0.5);
EaseFunction f = quartic.call; // any easing is an EaseFunction
```

An alias is identical to its target, as in D3: `identical(easeQuad, easeQuadInOut)` is true.
The defaults are const objects.

## Flutter curves

`lib/flutter_d3_ease_port.dart` adds `D3EaseCurve`, a `Curve` of an `EaseFunction`, and
`toCurve()` on an `EaseFunction` and on an `Ease`:

```dart
const curve = D3EaseCurve(easeCubicInOut);
final bounce = easeBounceOut.toCurve();
final tween = Tween<double>(begin: 0, end: 100).chain(CurveTween(curve: bounce));
```

A curve maps 0 to 0 and 1 to 1. The back and elastic easings leave `[0, 1]` between the ends, as
`Curves.easeInBack` and `Curves.elasticOut` do.

## Differences from d3-ease

- `t` is a `double`, and a parameter is a `num`. The JavaScript coercion of a string, of an
  object with `valueOf` and of extra arguments does not compile. Its 32 upstream test cases keep
  their names and skip; the other 45 cases pass on the VM, JavaScript and WebAssembly.
- A whole exponent from 0 to 32 multiplies in place of `Math.pow`. The result is within a few
  units in the last place of `pow`.
- `pow`, `sin`, `cos`, `asin` and `sqrt` are `dart:math`: on native platforms and WebAssembly, the
  last bit can differ from V8.

See the [native API decision](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0031-ease-native-forms.md) and the
[differences](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_ease_port/doc/differences.md).

Try the [interactive easing lab](https://artflutter.github.io/flutter_ports/d3/beta/?tab=ease):
pick one of the ten families and a form, tune the exponent, the overshoot, the amplitude and the
period, and compare the motion of the In, Out and InOut forms with linear time.

## Performance

The full results, the method and the raw data are in [doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_ease_port/doc/performance.md).

<!-- performance-summary -->

Nanoseconds for each evaluation, baseline → optimized. The baseline is the first literal port,
with a closure for each parameterized easing, as upstream. Node.js is the desktop reference.
Firefox and Safari clamp their timer, so their values are multiples of about 0.49 ns.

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

The demo page draws at 120 Hz with no frame over 8.33 ms in a profile build: on an M3 Max the
build p95 is 1.08 ms and the raster p95 1.83 ms; on a Pixel 8a, 3.50 ms and 4.96 ms. A frame of
the animation rebuilds no control and builds no path. [doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_ease_port/doc/performance.md)
lists the cases that are slower on some JS engines, with their causes.

## License

BSD-3-Clause, the license of d3-ease. [LICENSE](LICENSE) keeps the upstream notice:
`Copyright 2010-2021 Mike Bostock` and `Copyright 2001 Robert Penner`. This project is not
affiliated with the D3 project.
