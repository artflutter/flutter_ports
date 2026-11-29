// Ported from d3-scale v4.0.2 src/time.js (ISC, Mike Bostock).

part of 'index.dart';

/// The largest time of a JS `Date` (and of a Dart [DateTime]), in
/// milliseconds from the epoch.
const double _maxTime = 8640000000000000;

/// time.js:14 `calendar(...)`: the intervals and the formats of the
/// multi-scale tick format of a local or UTC time scale.
final class _Calendar(final bool _utc) {
  late final tfmt.TimeFormat _formatMillisecond = _format('.%L');
  late final tfmt.TimeFormat _formatSecond = _format(':%S');
  late final tfmt.TimeFormat _formatMinute = _format('%I:%M');
  late final tfmt.TimeFormat _formatHour = _format('%I %p');
  late final tfmt.TimeFormat _formatDay = _format('%a %d');
  late final tfmt.TimeFormat _formatWeek = _format('%b %d');
  late final tfmt.TimeFormat _formatMonth = _format('%B');
  late final tfmt.TimeFormat _formatYear = _format('%Y');

  tfmt.TimeFormat _format(String specifier) =>
      _utc ? tfmt.utcFormat(specifier) : tfmt.timeFormat(specifier);

  /// time.js:28 `tickFormat(date)`: the format of the coarsest interval
  /// whose floor of [date] is [date].
  String format(DateTime date) {
    final d = _utc ? date.toUtc() : date.toLocal();
    final t = d.millisecondsSinceEpoch;
    bool below(d3time.TimeInterval interval) =>
        interval.floor(d).millisecondsSinceEpoch < t;
    final tfmt.TimeFormat f;
    if (_utc) {
      f = below(d3time.utcSecond)
          ? _formatMillisecond
          : below(d3time.utcMinute)
          ? _formatSecond
          : below(d3time.utcHour)
          ? _formatMinute
          : below(d3time.utcDay)
          ? _formatHour
          : below(d3time.utcMonth)
          ? (below(d3time.utcWeek) ? _formatDay : _formatWeek)
          : below(d3time.utcYear)
          ? _formatMonth
          : _formatYear;
    } else {
      f = below(d3time.timeSecond)
          ? _formatMillisecond
          : below(d3time.timeMinute)
          ? _formatSecond
          : below(d3time.timeHour)
          ? _formatMinute
          : below(d3time.timeDay)
          ? _formatHour
          : below(d3time.timeMonth)
          ? (below(d3time.timeWeek) ? _formatDay : _formatWeek)
          : below(d3time.timeYear)
          ? _formatMonth
          : _formatYear;
    }
    return f(d);
  }
}

/// time.js:14 the scale of `scaleTime` and `scaleUtc`: a continuous scale
/// from a domain of dates to a range of `R` values, with calendar ticks.
///
/// The domain takes native [DateTime] values; the local scale ([scaleTime])
/// returns local dates and the UTC scale ([scaleUtc]) UTC dates, from
/// [invert], [domain] and [ticks]. A [DateTime] cannot be invalid, so an
/// input that gives no date (a NaN [invert]) throws an [ArgumentError]
/// (D3 ADR 0027 §6).
// DIVERGES(d3-scale): adapt-scale-time-datetime, native DateTime domain.
final class ScaleTime<R>._(
  super.range0,
  super.interpolate0, {
  required bool utc,
}) extends ContinuousScale<DateTime, R> {
  /// Creates a time scale of the domain 2000-01-01 to 2000-01-02 (local, or
  /// UTC for [utc]) with the range `range0` and the interpolator factory
  /// `interpolate0`.
  this {
    _domain = utc
        ? <double>[
            DateTime.utc(2000).millisecondsSinceEpoch.toDouble(),
            DateTime.utc(2000, 1, 2).millisecondsSinceEpoch.toDouble(),
          ]
        : <double>[
            DateTime(2000).millisecondsSinceEpoch.toDouble(),
            DateTime(2000, 1, 2).millisecondsSinceEpoch.toDouble(),
          ];
    _rescale();
  }

  final bool _utc = utc;
  late final _Calendar _calendar = _Calendar(_utc);

  /// Whether the scale is the UTC scale of [scaleUtc].
  bool get isUtc => _utc;

  /// time.js:6 `date(t)`: the date of the time [t] (local, or UTC for the
  /// UTC scale), truncated to milliseconds as a JS `Date` is.
  DateTime _date(double t) {
    if (!(t.abs() <= _maxTime)) {
      throw ArgumentError.value(t, 'time', 'not the time of a valid date');
    }
    return DateTime.fromMillisecondsSinceEpoch(t.toInt(), isUtc: _utc);
  }

  @override
  List<DateTime> get domain => <DateTime>[for (final t in _domain) _date(t)];

  @override
  set domain(Iterable<DateTime> value) {
    _domain = <double>[
      for (final d in value) d.millisecondsSinceEpoch.toDouble(),
    ];
    _rescale();
  }

  @override
  R call(DateTime x) => _apply(x.millisecondsSinceEpoch.toDouble());

  @override
  DateTime invert(num y) => _date(_invertNumber(y.toDouble()));

  /// time.js:47 `scale.ticks(count)`: approximately [count] dates of the
  /// domain extent, at the boundaries of a calendar interval (10 by
  /// default).
  List<DateTime> ticks([num count = 10]) {
    if (_domain.isEmpty) return <DateTime>[];
    final d0 = _date(_domain.first);
    final d1 = _date(_domain.last);
    return _utc
        ? d3time.utcTicks(d0, d1, count)
        : d3time.timeTicks(d0, d1, count);
  }

  /// time.js:47 `scale.ticks(interval)`: the boundaries of [interval] in the
  /// domain extent (upstream passes the interval where it passes a count).
  // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
  List<DateTime> ticksByInterval(d3time.TimeInterval interval) {
    if (_domain.isEmpty) return <DateTime>[];
    final d0 = _date(_domain.first);
    final d1 = _date(_domain.last);
    return _utc
        ? d3time.utcTicksWith(d0, d1, interval)
        : d3time.timeTicksWith(d0, d1, interval);
  }

  /// time.js:52 `scale.tickFormat(count, specifier)`: the d3-time-format
  /// format of [specifier], or with no [specifier] the multi-scale format
  /// that labels each tick with its coarsest calendar unit ([count] is
  /// ignored, as upstream ignores it).
  String Function(DateTime) tickFormat([num count = 10, String? specifier]) {
    if (specifier == null) return _calendar.format;
    return (_utc ? tfmt.utcFormat(specifier) : tfmt.timeFormat(specifier)).call;
  }

  /// time.js:56 `scale.nice(count)`: extends the domain extent to the
  /// boundaries of the tick interval of [count] (10 by default), and returns
  /// this scale.
  ScaleTime<R> nice([num count = 10]) {
    if (_domain.isEmpty) return this;
    final d0 = _date(_domain.first);
    final d1 = _date(_domain.last);
    final interval = _utc
        ? d3time.utcTickInterval(d0, d1, count)
        : d3time.timeTickInterval(d0, d1, count);
    return interval == null ? this : _niceWith(interval);
  }

  /// time.js:56 `scale.nice(interval)`: extends the domain extent to the
  /// boundaries of [interval], and returns this scale. A `null` interval
  /// (as `interval.every(0)` gives) nices with the count 10, as upstream.
  // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
  ScaleTime<R> niceByInterval(d3time.TimeInterval? interval) =>
      interval == null ? nice() : _niceWith(interval);

  ScaleTime<R> _niceWith(d3time.TimeInterval interval) {
    domain = _nice<DateTime>(
      domain,
      interval.floor,
      interval.ceil,
      (a, b) => a.isBefore(b),
    );
    // Upstream returns the scale for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  @override
  ScaleTime<R> copy() =>
      _copyContinuous(this, ScaleTime<R>._(_range, _interpolate, utc: _utc));
}

/// The time scale of a `double` range, with the inline fast forms.
final class _ScaleTimeDouble({required super.utc}) extends ScaleTime<double> {
  this : super._(const <double>[0, 1], interp.interpolateNumber);

  @override
  bool get _isDoubleRange => true;

  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(DateTime x) {
    final v = x.millisecondsSinceEpoch.toDouble();
    var mode = _fastMode;
    if (mode == 2) return _fr0 + (v - _fd0) * _fSlope;
    if (mode == 1) return v * _fSlope + _fIntercept;
    if (mode < 0) {
      _ensureFast();
      mode = _fastMode;
      if (mode == 2) return _fr0 + (v - _fd0) * _fSlope;
      if (mode == 1) return v * _fSlope + _fIntercept;
    }
    if (mode != 0) return mode == 4 ? _fastPoly(v) : _fastApply2(v);
    return _apply(v);
  }

  @pragma('vm:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  DateTime invert(num y) {
    final v = y.toDouble();
    var mode = _fastInvMode;
    if (mode == 2) return _date(_fe0 + (v - _fi0) * _fInvSlope);
    if (mode == 1) return _date(v * _fInvSlope + _fInvIntercept);
    if (mode < 0) {
      _ensureFast();
      mode = _fastInvMode;
      if (mode == 2) return _date(_fe0 + (v - _fi0) * _fInvSlope);
      if (mode == 1) return _date(v * _fInvSlope + _fInvIntercept);
    }
    return _date(mode != 0 ? _fastInvert2(v) : _invertNumber(v));
  }

  @override
  _ScaleTimeDouble copy() => _copyContinuous(this, _ScaleTimeDouble(utc: _utc));
}

/// time.js:69 the default export (`scaleTime` of index.js): a local time
/// scale from the [domain] dates (2000-01-01 to 2000-01-02 by default) to
/// the [range] numbers (`[0, 1]` by default).
///
/// ```dart
/// final x = scaleTime(
///   domain: [DateTime(2000), DateTime(2000, 1, 2)],
///   range: [0, 960],
/// );
/// x(DateTime(2000, 1, 1, 12)); // 480.0
/// x.ticks(4); // 00:00, 06:00, 12:00, 18:00, 00:00 local dates
/// ```
ScaleTime<double> scaleTime({
  Iterable<DateTime>? domain,
  Iterable<num>? range,
}) => _initRange(
  _ScaleTimeDouble(utc: false),
  domain,
  range,
  (s, d) => s.domain = d,
  (s, r) => s.range = _numbers(r),
);

/// A local time scale from the [domain] dates to the [range] values of type
/// `R`, with the interpolator factory [interpolate].
// DIVERGES(d3-scale): adapt-scale-typed-api, typed range of any type.
ScaleTime<R> scaleTimeOf<R>({
  required Iterable<R> range,
  Iterable<DateTime>? domain,
  InterpolatorFactory<R>? interpolate,
}) {
  final scale = ScaleTime<R>._(
    List<R>.of(range),
    interpolate ?? interp.interpolate<R>,
    utc: false,
  );
  if (domain != null) scale.domain = domain;
  return scale;
}
