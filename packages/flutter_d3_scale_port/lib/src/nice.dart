// Ported from d3-scale v4.0.2 src/nice.js (ISC, Mike Bostock).

part of 'index.dart';

/// nice.js:1 the default export: a copy of [domain] whose extent (its first
/// and last values) is extended by [floor] and [ceil].
///
/// Upstream takes an object with the methods `floor` and `ceil` (a time
/// interval, or the bounds of a log scale). The port takes the two functions
/// and the order [lessThan] of the values, so it nices numbers and dates.
// DIVERGES(d3-scale): adapt-scale-typed-api, typed floor/ceil functions.
List<T> _nice<T>(
  List<T> domain,
  T Function(T x) floor,
  T Function(T x) ceil,
  bool Function(T a, T b) lessThan,
) {
  final d = List<T>.of(domain);
  if (d.isEmpty) return d;
  var i0 = 0;
  var i1 = d.length - 1;
  var x0 = d[i0];
  var x1 = d[i1];
  if (lessThan(x1, x0)) {
    final ti = i0;
    i0 = i1;
    i1 = ti;
    final tx = x0;
    x0 = x1;
    x1 = tx;
  }
  d[i0] = floor(x0);
  d[i1] = ceil(x1);
  return d;
}
