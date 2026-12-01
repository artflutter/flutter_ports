# 0.1.0

- Port d3-ease 3.0.1: the 31 easings of D3 (linear, quad, cubic, poly, sin, exp, circle, bounce,
  back and elastic, with the In, Out and InOut forms and the aliases).
- Each public API is statically typed: `EaseFunction` (`double Function(double t)`) and the
  callable classes `EasePoly` (`exponent`), `EaseBack` (`overshoot`) and `EaseElastic`
  (`amplitude`, `period`), whose parameter methods return the class of their receiver.
- `D3EaseCurve` and `toCurve()` give each easing as a Flutter `Curve`.
- Faster forms: whole exponents multiply, `s + 1` and the elastic constants are precomputed, and
  the kernels inline on the VM, dart2js and dart2wasm.
- `lib/d3_ease.dart` imports no Flutter library and uses no JavaScript runtime.
