// Ported from d3-scale v4.0.2 src/utcTime.js (ISC, Mike Bostock).

part of 'index.dart';

/// utcTime.js:6 the default export (`scaleUtc` of index.js): a UTC time
/// scale from the [domain] dates (2000-01-01 to 2000-01-02 UTC by default)
/// to the [range] numbers (`[0, 1]` by default), with UTC ticks and formats.
///
/// ```dart
/// final x = scaleUtc(
///   domain: [DateTime.utc(2000), DateTime.utc(2000, 1, 2)],
///   range: [0, 960],
/// );
/// x.invert(480); // 2000-01-01 12:00:00.000Z
/// ```
ScaleTime<double> scaleUtc({
  Iterable<DateTime>? domain,
  Iterable<num>? range,
}) => _initRange(
  _ScaleTimeDouble(utc: true),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A UTC time scale from the [domain] dates to the [range] values of type
/// `R`, with the interpolator factory [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleTime<R> scaleUtcOf<R>({
  required Iterable<R> range,
  Iterable<DateTime>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScaleTime<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
    utc: true,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}
