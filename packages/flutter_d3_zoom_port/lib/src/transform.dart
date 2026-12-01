// Ported from d3-zoom v3.0.0 src/transform.js (ISC, Mike Bostock).

part of 'index.dart';

/// A 2D coordinate `(x, y)` in screen or data-viewport space.
typedef ZoomPoint = (double x, double y);

/// A 2D bounding box `((x0, y0), (x1, y1))` for viewport extents and
/// translation bounds.
typedef ZoomExtent = ((double x0, double y0), (double x1, double y1));

/// A `[minScale, maxScale]` clamp `(k0, k1)`.
typedef ZoomScaleExtent = (double k0, double k1);

/// Formats a double using JavaScript `Number.prototype.toString()` integer
/// conventions so `ZoomTransform.toString()` matches upstream across VM, Wasm,
/// and JS (`translate(0,0) scale(1)`).
String _formatJsNumber(double v) {
  if (v == 0) return '0';
  if (v.isFinite) {
    final truncated = v.truncateToDouble();
    if (truncated == v && v.abs() < 9007199254740992) {
      return v.toInt().toString();
    }
  }
  return v.toString();
}

/// transform.js:1 `Transform(k, x, y)` (exported as `ZoomTransform`): an
/// immutable 2D affine zoom transform mapping `(px, py)` to
/// `(px * k + x, py * k + y)`.
// DIVERGES(d3-zoom): adapt-zoom-typed-api, immutable const class with records.
// DIVERGES(d3-zoom): adapt-zoom-fast-forms, inlined affine & batch Float64List.
final class const ZoomTransform(
  /// The scale factor `k`.
  final double k,

  /// The horizontal translation `x`.
  final double x,

  /// The vertical translation `y`.
  final double y,
) {
  /// Creates an immutable [ZoomTransform] with scale [k] and translation
  /// ([x], [y]).
  this;

  /// transform.js:9 `transform.scale(k)`: returns a transform scaled by [k],
  /// or `this` if `k == 1`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  ZoomTransform scale(double k) =>
      k == 1 ? this : ZoomTransform(this.k * k, x, y);

  /// transform.js:12 `transform.translate(x, y)`: returns a transform
  /// translated by `(this.k * x, this.k * y)`, or `this` if `x == 0 && y == 0`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  ZoomTransform translate(double x, double y) => x == 0 && y == 0
      ? this
      : ZoomTransform(k, this.x + k * x, this.y + k * y);

  /// transform.js:15 `transform.apply(point)`: transforms `(x, y)` to
  /// `(x * k + this.x, y * k + this.y)`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  (double, double) apply((double, double) point) =>
      (point.$1 * k + x, point.$2 * k + y);

  /// transform.js:18 `transform.applyX(x)`: transforms [x] to `x * k + this.x`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double applyX(double x) => x * k + this.x;

  /// transform.js:21 `transform.applyY(y)`: transforms [y] to `y * k + this.y`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double applyY(double y) => y * k + this.y;

  /// transform.js:24 `transform.invert(location)`: inverts `(x, y)` to
  /// `((x - this.x) / k, (y - this.y) / k)`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  (double, double) invert((double, double) location) =>
      ((location.$1 - x) / k, (location.$2 - y) / k);

  /// transform.js:27 `transform.invertX(x)`: inverts [x] to `(x - this.x) / k`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double invertX(double x) => (x - this.x) / k;

  /// transform.js:30 `transform.invertY(y)`: inverts [y] to `(y - this.y) / k`.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  double invertY(double y) => (y - this.y) / k;

  /// Applies this transform to interleaved `(x0, y0, x1, y1, ...)` pairs in
  /// [src] and writes the transformed coordinates into [dst] with zero heap
  /// allocations.
  ///
  /// [src] and [dst] may alias the same buffer for in-place transformation.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, hoisted unboxed Float64List loop.
  void applyInto(Float64List src, Float64List dst, [int? pointCount]) {
    final n = pointCount ?? (src.length >> 1);
    final len = n << 1;
    if (len < 0 || len > src.length || len > dst.length) {
      throw RangeError('Buffer too small for $n points ($len doubles)');
    }
    final tk = k;
    final tx = x;
    final ty = y;
    for (var i = 0; i < len; i += 2) {
      dst[i] = src[i] * tk + tx;
      dst[i + 1] = src[i + 1] * tk + ty;
    }
  }

  /// Inverts interleaved `(x0, y0, x1, y1, ...)` pairs in [src] and writes the
  /// inverted coordinates into [dst] with zero heap allocations and a hoisted
  /// `1 / k` reciprocal when `k` is finite and non-zero.
  ///
  /// [src] and [dst] may alias the same buffer for in-place inversion.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, hoisted reciprocal Float64List.
  void invertInto(Float64List src, Float64List dst, [int? pointCount]) {
    final n = pointCount ?? (src.length >> 1);
    final len = n << 1;
    if (len < 0 || len > src.length || len > dst.length) {
      throw RangeError('Buffer too small for $n points ($len doubles)');
    }
    final tk = k;
    final tx = x;
    final ty = y;
    if (tk != 0 && tk.isFinite) {
      final invK = 1.0 / tk;
      for (var i = 0; i < len; i += 2) {
        dst[i] = (src[i] - tx) * invK;
        dst[i + 1] = (src[i + 1] - ty) * invK;
      }
    } else {
      for (var i = 0; i < len; i += 2) {
        dst[i] = (src[i] - tx) / tk;
        dst[i + 1] = (src[i + 1] - ty) / tk;
      }
    }
  }

  /// transform.js:33 `transform.rescaleX(x)`: returns a copy of the continuous
  /// or time scale [x] whose domain is updated to reflect this transform's X
  /// scale and translation.
  // DIVERGES(d3-zoom): adapt-zoom-typed-api, typed generic rescaleX.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, 2-point fast domain update.
  S rescaleX<S extends ContinuousScale<Object, num>>(S x) {
    final copy = x.copy() as S;
    final range = x.range;
    final n = range.length;
    final tx = this.x;
    final tk = k;
    if (copy is ContinuousScale<num, num> && x is ContinuousScale<num, num>) {
      if (n == 2) {
        copy.domain = <double>[
          x.invert((range[0].toDouble() - tx) / tk).toDouble(),
          x.invert((range[1].toDouble() - tx) / tk).toDouble(),
        ];
      } else {
        copy.domain = <double>[
          for (var i = 0; i < n; i++)
            x.invert((range[i].toDouble() - tx) / tk).toDouble(),
        ];
      }
    } else if (copy is ContinuousScale<DateTime, num> &&
        x is ContinuousScale<DateTime, num>) {
      if (n == 2) {
        copy.domain = <DateTime>[
          x.invert((range[0].toDouble() - tx) / tk),
          x.invert((range[1].toDouble() - tx) / tk),
        ];
      } else {
        copy.domain = <DateTime>[
          for (var i = 0; i < n; i++) x.invert((range[i].toDouble() - tx) / tk),
        ];
      }
    } else {
      throw UnsupportedError('Unsupported continuous scale type: $S');
    }
    return copy;
  }

  /// transform.js:36 `transform.rescaleY(y)`: returns a copy of the continuous
  /// or time scale [y] whose domain is updated to reflect this transform's Y
  /// scale and translation.
  // DIVERGES(d3-zoom): adapt-zoom-typed-api, typed generic rescaleY.
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, 2-point fast domain update.
  S rescaleY<S extends ContinuousScale<Object, num>>(S y) {
    final copy = y.copy() as S;
    final range = y.range;
    final n = range.length;
    final ty = this.y;
    final tk = k;
    if (copy is ContinuousScale<num, num> && y is ContinuousScale<num, num>) {
      if (n == 2) {
        copy.domain = <double>[
          y.invert((range[0].toDouble() - ty) / tk).toDouble(),
          y.invert((range[1].toDouble() - ty) / tk).toDouble(),
        ];
      } else {
        copy.domain = <double>[
          for (var i = 0; i < n; i++)
            y.invert((range[i].toDouble() - ty) / tk).toDouble(),
        ];
      }
    } else if (copy is ContinuousScale<DateTime, num> &&
        y is ContinuousScale<DateTime, num>) {
      if (n == 2) {
        copy.domain = <DateTime>[
          y.invert((range[0].toDouble() - ty) / tk),
          y.invert((range[1].toDouble() - ty) / tk),
        ];
      } else {
        copy.domain = <DateTime>[
          for (var i = 0; i < n; i++) y.invert((range[i].toDouble() - ty) / tk),
        ];
      }
    } else {
      throw UnsupportedError('Unsupported continuous scale type: $S');
    }
    return copy;
  }

  /// Updates [target]'s domain in place from [source]'s range inverted through
  /// this transform's X component without copying [source].
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, in-place rescaleXInto.
  void rescaleXInto<D>(
    ContinuousScale<D, num> source,
    ContinuousScale<D, num> target,
  ) {
    final range = source.range;
    final n = range.length;
    final tx = x;
    final tk = k;
    if (n == 2) {
      target.domain = <D>[
        source.invert((range[0].toDouble() - tx) / tk),
        source.invert((range[1].toDouble() - tx) / tk),
      ];
    } else {
      target.domain = <D>[
        for (var i = 0; i < n; i++)
          source.invert((range[i].toDouble() - tx) / tk),
      ];
    }
  }

  /// Updates [target]'s domain in place from [source]'s range inverted through
  /// this transform's Y component without copying [source].
  // DIVERGES(d3-zoom): adapt-zoom-fast-forms, in-place rescaleYInto.
  void rescaleYInto<D>(
    ContinuousScale<D, num> source,
    ContinuousScale<D, num> target,
  ) {
    final range = source.range;
    final n = range.length;
    final ty = y;
    final tk = k;
    if (n == 2) {
      target.domain = <D>[
        source.invert((range[0].toDouble() - ty) / tk),
        source.invert((range[1].toDouble() - ty) / tk),
      ];
    } else {
      target.domain = <D>[
        for (var i = 0; i < n; i++)
          source.invert((range[i].toDouble() - ty) / tk),
      ];
    }
  }

  /// transform.js:39 `transform.toString()`: returns the SVG transform string
  /// `"translate(x,y) scale(k)"`.
  @override
  String toString() =>
      'translate(${_formatJsNumber(x)},${_formatJsNumber(y)}) '
      'scale(${_formatJsNumber(k)})';

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZoomTransform && other.k == k && other.x == x && other.y == y;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(k, x, y);
}

/// transform.js:44 `identity` (exported as `zoomIdentity`): the identity
/// transform `ZoomTransform(1, 0, 0)`.
const ZoomTransform zoomIdentity = ZoomTransform(1, 0, 0);

/// A DOM-free target that may hold a [ZoomTransform] and optionally link to a
/// parent target for ancestor lookup in [zoomTransform] (`src/transform.js:48`).
// DIVERGES(d3-zoom): adapt-zoom-dom-free, typed target interface.
abstract interface class ZoomTarget() {
  /// The transform stored on this target, or `null` if unset.
  ZoomTransform? get storedTransform;

  /// Optional parent target for ancestor lookup.
  ZoomTarget? get zoomParent;
}

/// Simple DOM-free node implementing [ZoomTarget] with an optional [zoomParent]
/// and mutable [storedTransform].
// DIVERGES(d3-zoom): adapt-zoom-dom-free, concrete target node for hierarchies.
final class ZoomNode({
  /// Optional parent node for ancestor lookup.
  @override final ZoomTarget? zoomParent,

  /// Initial zoom transform stored on this node, if any.
  @override var ZoomTransform? storedTransform,
}) implements ZoomTarget {
  /// Creates a [ZoomNode].
  this;
}

/// transform.js:48 `zoomTransform(node)`: returns the current [ZoomTransform]
/// for [target] or its nearest ancestor with a transform, or [zoomIdentity]
/// if none is found.
// DIVERGES(d3-zoom): adapt-zoom-dom-free, walks ZoomTarget instead of DOM.
ZoomTransform zoomTransform(ZoomTarget? target) {
  var current = target;
  while (current != null) {
    final t = current.storedTransform;
    if (t != null) return t;
    current = current.zoomParent;
  }
  return zoomIdentity;
}
