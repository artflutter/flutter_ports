// Ported from d3-transition v3.0.1 src/transition/interpolate.js (ISC, Mike Bostock).

part of 'index.dart';

// DIVERGES(d3-transition): adapt-transition-typed-tweens, one per type.
/// interpolate.js:6 the number branch, `interpolateNumber(a, b)(t)` of
/// d3-interpolate: `a * (1 - t) + b * t`.
double _number(double a, double b, double t) => a * (1 - t) + b * t;

/// interpolate.js:7-8 the color branch, `interpolateRgb(a, b)` of
/// d3-interpolate. The string branch has no typed form.
Rgb Function(double t) _color(Color a, Color b) => interpolateRgb(a, b);

/// One byte channel of [_argb]: `x + t * (y - x)` as the channels of
/// `interpolateRgb` with the gamma 1, rounded as `Math.round` and clamped
/// as the `clampi` of d3-color.
int _channel(int x, int y, double t) {
  final v = x + t * (y - x);
  return v <= 0 ? 0 : (v >= 255 ? 255 : (v + 0.5).floor());
}

/// The packed ARGB color between [a] and [b] at [t].
int _argb(int a, int b, double t) =>
    _channel(a >>> 24, b >>> 24, t) << 24 |
    _channel(a >> 16 & 255, b >> 16 & 255, t) << 16 |
    _channel(a >> 8 & 255, b >> 8 & 255, t) << 8 |
    _channel(a & 255, b & 255, t);

/// A channel value rounded as `Math.round` and clamped as `clampi`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
int _byte(double v) => v <= 0 ? 0 : (v >= 255 ? 255 : (v + 0.5).floor());
