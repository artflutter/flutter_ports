// Ported from d3-scale v4.0.2 src/init.js (ISC, Mike Bostock).

part of 'index.dart';

/// init.js:1 `initRange(domain, range)`: sets the range, then the domain, of
/// a new scale.
///
/// Upstream switches on `arguments.length`: one argument is the range, two
/// are the domain and the range. The typed factories take the named
/// parameters `domain` and `range` instead; each one that is given is set,
/// the range first, as upstream.
// DIVERGES(d3-scale): adapt-scale-typed-api, named domain and range.
S _initRange<S, D, R>(
  S scale,
  Iterable<D>? domain,
  Iterable<R>? range,
  void Function(S scale, Iterable<D> domain) setDomain,
  void Function(S scale, Iterable<R> range) setRange,
) {
  if (range != null) setRange(scale, range);
  if (domain != null) setDomain(scale, domain);
  return scale;
}

/// init.js:12 `initInterpolator(domain, interpolator)`: sets the domain of a
/// new sequential or diverging scale.
///
/// Upstream takes a function or a range as its last argument. The typed
/// factories take the interpolator as a required argument (a range sets
/// through the `range` setter), so only the domain remains.
// DIVERGES(d3-scale): adapt-scale-typed-api, required typed interpolator.
S _initInterpolator<S>(
  S scale,
  Iterable<num>? domain,
  void Function(S scale, Iterable<num> domain) setDomain,
) {
  if (domain != null) setDomain(scale, domain);
  return scale;
}
