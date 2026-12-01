// Ported from d3-axis v3.0.0 src/axis.js (ISC, Mike Bostock).

/// Port of `src/axis.js` of d3-axis 3.0.0: pure-Dart axis layout engine,
/// typed scale adapters, tick generation, band centering, SVG domain path
/// serialization, and direct [CanvasPath] drawing.
library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_d3_axis_port/src/identity.dart';
import 'package:flutter_d3_path_port/d3_path.dart';
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_time_port/d3_time.dart';

const bool _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');
const bool _isJs = bool.fromEnvironment('dart.library.js_interop') && !_isWasm;
const double _maxSafeInt = 9007199254740992; // 2^53

/// Formats [x] as a JavaScript/SVG number string across VM, Wasm, and JS.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
String _jsNumber(double x) {
  if (_isJs) {
    return x == 0 ? '0' : x.toString();
  }
  if (x == 0) return '0';
  if (x >= -_maxSafeInt && x <= _maxSafeInt) {
    final t = x.truncateToDouble();
    if (x == t) return x.toInt().toString();
  }
  return x.toString();
}

/// Formatter function that turns a domain value of type [D] into a tick label.
typedef AxisTickFormat<D> = String Function(D value);

/// `axis.js:3-6` orientation of an axis relative to its plotted frame.
///
/// Replaces upstream's numeric constants (`top = 1`, `right = 2`, `bottom = 3`,
/// `left = 4`) with a typed enum (D3 ADR 0032).
// DIVERGES(d3-axis): adapt-axis-typed-api, typed enum orientation.
enum AxisOrientation() {
  /// Horizontal axis with ticks drawn above the domain path
  /// (`direction == -1`).
  top,

  /// Vertical axis with ticks drawn to the right of the domain path
  /// (`direction == 1`).
  right,

  /// Horizontal axis with ticks drawn below the domain path
  /// (`direction == 1`).
  bottom,

  /// Vertical axis with ticks drawn to the left of the domain path
  /// (`direction == -1`).
  left;

  /// Direction multiplier `k` (`axis.js:39`): `-1` for [top] and [left],
  /// `+1` for [right] and [bottom].
  int get direction => (this == top || this == left) ? -1 : 1;

  /// Whether this orientation lays out ticks along the horizontal axis
  /// ([top] or [bottom]).
  bool get isHorizontal => this == top || this == bottom;

  /// Whether this orientation lays out ticks along the vertical axis
  /// ([left] or [right]).
  bool get isVertical => this == left || this == right;
}

/// Typed specification for automatic tick generation and formatting, replacing
/// upstream's untyped `tickArguments` array (D3 ADR 0032).
// DIVERGES(d3-axis): adapt-axis-typed-api, sealed AxisTickSpec.
sealed class const AxisTickSpec() {
  /// Optional format specifier forwarded to `scale.tickFormat`.
  String? get specifier;
}

/// Requests approximately [count] ticks, with an optional format [specifier].
final class const AxisTickCount(
  /// Target number of ticks passed to `scale.ticks(count)`.
  final num count, [

  /// Optional format specifier passed to `scale.tickFormat(count, specifier)`.
  @override final String? specifier,
]) extends AxisTickSpec {
  /// Creates a count-based tick specification.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AxisTickCount &&
          other.count == count &&
          other.specifier == specifier;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(count, specifier);

  @override
  String toString() => specifier == null
      ? 'AxisTickCount($count)'
      : 'AxisTickCount($count, $specifier)';
}

/// Requests ticks at calendar [interval] boundaries (for time scales), with an
/// optional time format [specifier].
final class const AxisTickInterval(
  /// Calendar interval passed to `ScaleTime.ticksByInterval`.
  final TimeInterval interval, [

  /// Optional time format specifier passed to `ScaleTime.tickFormat`.
  @override final String? specifier,
]) extends AxisTickSpec {
  /// Creates an interval-based tick specification.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AxisTickInterval &&
          other.interval == interval &&
          other.specifier == specifier;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(interval, specifier);

  @override
  String toString() => specifier == null
      ? 'AxisTickInterval($interval)'
      : 'AxisTickInterval($interval, $specifier)';
}

/// Typed scale contract required by [Axis], replacing upstream's duck-typed
/// checks on `scale.ticks`, `scale.tickFormat`, `scale.bandwidth`,
/// `scale.round`, `scale.range`, `scale.domain`, and `scale.copy`
/// (D3 ADR 0032).
///
/// Use the static factories ([AxisScale.linear], [AxisScale.log],
/// [AxisScale.pow], [AxisScale.symlog], [AxisScale.identity],
/// [AxisScale.radial], [AxisScale.time], [AxisScale.band], [AxisScale.point],
/// [AxisScale.ordinal]) or the `.toAxisScale()` extension methods on scales
/// from `flutter_d3_scale_port`.
// DIVERGES(d3-axis): adapt-axis-typed-api, typed AxisScale<D> interface.
abstract interface class AxisScale<D>() {
  /// Projects a domain value [value] to its range pixel coordinate, or `null`
  /// if [value] is outside a discrete scale's domain.
  double? call(D value);

  /// The scale's range endpoints.
  List<double> get range;

  /// The scale's domain values (used as ticks when [ticks] returns `null`).
  List<D> get domain;

  /// Generates automatic tick values for [spec], or returns `null` when the
  /// scale has no tick generator (discrete band/point/ordinal scales).
  List<D>? ticks([AxisTickSpec? spec]);

  /// Returns a tick formatter for [spec], or `null` when the scale has no
  /// built-in tick formatter (discrete scales fall back to [axisIdentity]).
  AxisTickFormat<D>? tickFormat([AxisTickSpec? spec]);

  /// Band width for band/point scales (`0.0` for [ScalePoint]), or `null` for
  /// non-band scales (`axis.js:50` `scale.bandwidth ? center : number`).
  double? get bandwidth;

  /// Whether a band/point scale rounds its step and offsets (`axis.js:23`).
  bool get round;

  /// Returns an independent copy of this adapted scale.
  AxisScale<D> copy();

  /// Adapts a [ScaleLinear] with numeric range to an [AxisScale].
  static AxisScale<num> linear(ScaleLinear<double> scale) =>
      _LinearAxisScale(scale);

  /// Adapts a [ScaleLog] with numeric range to an [AxisScale].
  static AxisScale<num> log(ScaleLog<double> scale) => _LogAxisScale(scale);

  /// Adapts a [ScalePow] (including `scaleSqrt`) to an [AxisScale].
  static AxisScale<num> pow(ScalePow<double> scale) => _PowAxisScale(scale);

  /// Adapts a [ScaleSymlog] with numeric range to an [AxisScale].
  static AxisScale<num> symlog(ScaleSymlog<double> scale) =>
      _SymlogAxisScale(scale);

  /// Adapts a [ScaleIdentity] to an [AxisScale].
  static AxisScale<num> identity(ScaleIdentity scale) =>
      _IdentityAxisScale(scale);

  /// Adapts a [ScaleRadial] to an [AxisScale].
  static AxisScale<num> radial(ScaleRadial scale) => _RadialAxisScale(scale);

  /// Adapts a [ScaleTime] (local or UTC) with numeric range to an [AxisScale].
  static AxisScale<DateTime> time(ScaleTime<double> scale) =>
      _TimeAxisScale(scale);

  /// Adapts a [ScaleBand] to an [AxisScale].
  static AxisScale<D> band<D>(ScaleBand<D> scale) => _BandAxisScale<D>(scale);

  /// Adapts a [ScalePoint] to an [AxisScale].
  static AxisScale<D> point<D>(ScalePoint<D> scale) =>
      _PointAxisScale<D>(scale);

  /// Adapts a [ScaleOrdinal] with numeric range values to an [AxisScale].
  static AxisScale<D> ordinal<D, R extends num>(ScaleOrdinal<D, R> scale) =>
      _OrdinalAxisScale<D, R>(scale);

  /// Creates a custom typed [AxisScale] from callbacks.
  static AxisScale<D> custom<D>({
    required double? Function(D value) project,
    required List<double> Function() range,
    required List<D> Function() domain,
    List<D>? Function(AxisTickSpec? spec)? ticks,
    AxisTickFormat<D>? Function(AxisTickSpec? spec)? tickFormat,
    double? Function()? bandwidth,
    bool Function()? round,
    AxisScale<D> Function()? copy,
  }) => _CustomAxisScale<D>(
    project: project,
    range: range,
    domain: domain,
    ticks: ticks,
    tickFormat: tickFormat,
    bandwidth: bandwidth,
    round: round,
    copy: copy,
  );
}

final class _LinearAxisScale(final ScaleLinear<double> _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _LinearAxisScale(_scale.copy());
}

final class _LogAxisScale(final ScaleLog<double> _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _LogAxisScale(_scale.copy());
}

final class _PowAxisScale(final ScalePow<double> _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _PowAxisScale(_scale.copy());
}

final class _SymlogAxisScale(final ScaleSymlog<double> _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _SymlogAxisScale(_scale.copy());
}

final class _IdentityAxisScale(final ScaleIdentity _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _IdentityAxisScale(_scale.copy());
}

final class _RadialAxisScale(final ScaleRadial _scale)
    implements AxisScale<num> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(num value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<num> get domain => _scale.domain;

  @override
  List<num> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval() || null => _scale.ticks(),
  };

  @override
  AxisTickFormat<num> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<num> copy() => _RadialAxisScale(_scale.copy());
}

final class _TimeAxisScale(final ScaleTime<double> _scale)
    implements AxisScale<DateTime> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double call(DateTime value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<DateTime> get domain => _scale.domain;

  @override
  List<DateTime> ticks([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count) => _scale.ticks(count),
    AxisTickInterval(:final interval) => _scale.ticksByInterval(interval),
    null => _scale.ticks(),
  };

  @override
  AxisTickFormat<DateTime> tickFormat([AxisTickSpec? spec]) => switch (spec) {
    AxisTickCount(:final count, :final specifier) => _scale.tickFormat(
      count,
      specifier,
    ),
    AxisTickInterval(:final specifier) => _scale.tickFormat(10, specifier),
    null => _scale.tickFormat(),
  };

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<DateTime> copy() => _TimeAxisScale(_scale.copy());
}

final class _BandAxisScale<D>(final ScaleBand<D> _scale)
    implements AxisScale<D> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double? call(D value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<D> get domain => _scale.domain;

  @override
  List<D>? ticks([AxisTickSpec? spec]) => null;

  @override
  AxisTickFormat<D>? tickFormat([AxisTickSpec? spec]) => null;

  @override
  double get bandwidth => _scale.bandwidth;

  @override
  bool get round => _scale.round;

  @override
  AxisScale<D> copy() => _BandAxisScale<D>(_scale.copy());
}

final class _PointAxisScale<D>(final ScalePoint<D> _scale)
    implements AxisScale<D> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double? call(D value) => _scale(value);

  @override
  List<double> get range => _scale.range;

  @override
  List<D> get domain => _scale.domain;

  @override
  List<D>? ticks([AxisTickSpec? spec]) => null;

  @override
  AxisTickFormat<D>? tickFormat([AxisTickSpec? spec]) => null;

  @override
  double get bandwidth => _scale.bandwidth;

  @override
  bool get round => _scale.round;

  @override
  AxisScale<D> copy() => _PointAxisScale<D>(_scale.copy());
}

final class _OrdinalAxisScale<D, R extends num>(final ScaleOrdinal<D, R> _scale)
    implements AxisScale<D> {
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  @override
  double? call(D value) => _scale(value)?.toDouble();

  @override
  List<double> get range => <double>[
    for (final v in _scale.range) v.toDouble(),
  ];

  @override
  List<D> get domain => _scale.domain;

  @override
  List<D>? ticks([AxisTickSpec? spec]) => null;

  @override
  AxisTickFormat<D>? tickFormat([AxisTickSpec? spec]) => null;

  @override
  double? get bandwidth => null;

  @override
  bool get round => false;

  @override
  AxisScale<D> copy() => _OrdinalAxisScale<D, R>(_scale.copy());
}

final class _CustomAxisScale<D>({
  required double? Function(D value) project,
  required List<double> Function() range,
  required List<D> Function() domain,
  List<D>? Function(AxisTickSpec? spec)? ticks,
  AxisTickFormat<D>? Function(AxisTickSpec? spec)? tickFormat,
  double? Function()? bandwidth,
  bool Function()? round,
  AxisScale<D> Function()? copy,
}) implements AxisScale<D> {
  final double? Function(D value) _project = project;
  final List<double> Function() _range = range;
  final List<D> Function() _domain = domain;
  final List<D>? Function(AxisTickSpec? spec)? _ticks = ticks;
  final AxisTickFormat<D>? Function(AxisTickSpec? spec)? _tickFormat =
      tickFormat;
  final double? Function()? _bandwidth = bandwidth;
  final bool Function()? _round = round;
  final AxisScale<D> Function()? _copy = copy;

  @override
  double? call(D value) => _project(value);

  @override
  List<double> get range => _range();

  @override
  List<D> get domain => _domain();

  @override
  List<D>? ticks([AxisTickSpec? spec]) => _ticks?.call(spec);

  @override
  AxisTickFormat<D>? tickFormat([AxisTickSpec? spec]) =>
      _tickFormat?.call(spec);

  @override
  double? get bandwidth => _bandwidth?.call();

  @override
  bool get round => _round?.call() ?? false;

  @override
  AxisScale<D> copy() => _copy?.call() ?? this;
}

/// Extension adapting [ScaleLinear] directly to [AxisScale].
extension ScaleLinearAxisExtension on ScaleLinear<double> {
  /// Wraps this linear scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.linear(this);
}

/// Extension adapting [ScaleLog] directly to [AxisScale].
extension ScaleLogAxisExtension on ScaleLog<double> {
  /// Wraps this log scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.log(this);
}

/// Extension adapting [ScalePow] (and `scaleSqrt`) directly to [AxisScale].
extension ScalePowAxisExtension on ScalePow<double> {
  /// Wraps this power scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.pow(this);
}

/// Extension adapting [ScaleSymlog] directly to [AxisScale].
extension ScaleSymlogAxisExtension on ScaleSymlog<double> {
  /// Wraps this symlog scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.symlog(this);
}

/// Extension adapting [ScaleIdentity] directly to [AxisScale].
extension ScaleIdentityAxisExtension on ScaleIdentity {
  /// Wraps this identity scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.identity(this);
}

/// Extension adapting [ScaleRadial] directly to [AxisScale].
extension ScaleRadialAxisExtension on ScaleRadial {
  /// Wraps this radial scale as an [AxisScale].
  AxisScale<num> toAxisScale() => AxisScale.radial(this);
}

/// Extension adapting [ScaleTime] (local or UTC) directly to [AxisScale].
extension ScaleTimeAxisExtension on ScaleTime<double> {
  /// Wraps this time scale as an [AxisScale].
  AxisScale<DateTime> toAxisScale() => AxisScale.time(this);
}

/// Extension adapting [ScaleBand] directly to [AxisScale].
extension ScaleBandAxisExtension<D> on ScaleBand<D> {
  /// Wraps this band scale as an [AxisScale].
  AxisScale<D> toAxisScale() => AxisScale.band<D>(this);
}

/// Extension adapting [ScalePoint] directly to [AxisScale].
extension ScalePointAxisExtension<D> on ScalePoint<D> {
  /// Wraps this point scale as an [AxisScale].
  AxisScale<D> toAxisScale() => AxisScale.point<D>(this);
}

/// Extension adapting [ScaleOrdinal] with numeric range to [AxisScale].
extension ScaleOrdinalAxisExtension<D, R extends num> on ScaleOrdinal<D, R> {
  /// Wraps this ordinal scale as an [AxisScale].
  AxisScale<D> toAxisScale() => AxisScale.ordinal<D, R>(this);
}

@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
bool _sameDouble(double a, double b) => a == b || (a.isNaN && b.isNaN);

@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
int _hashDouble(double v) => v.isNaN ? 0x7ff80000 : v.hashCode;

/// Immutable tick entry computed by [Axis.layout].
// DIVERGES(d3-axis): adapt-axis-dom-free-layout, immutable AxisTick value.
final class const AxisTick<D>({
  /// The domain value for this tick.
  required final D value,

  /// The projected pixel coordinate along the axis, including [Axis.offset]
  /// and band centering when applicable.
  required final double position,

  /// The formatted label string for this tick.
  required final String label,
}) {
  /// Creates an immutable axis tick.
  this;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AxisTick<D> &&
          other.value == value &&
          _sameDouble(other.position, position) &&
          other.label == label;

  @override
  // All fields are final and the class is const-immutable (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(value, _hashDouble(position), label);

  @override
  String toString() =>
      'AxisTick(value: $value, position: $position, label: $label)';
}

/// Immutable axis geometry, ticks, and path emitters computed by [Axis.layout]
/// without any DOM or Flutter dependency (D3 ADR 0032).
// DIVERGES(d3-axis): adapt-axis-dom-free-layout, pure-Dart AxisLayout.
final class AxisLayout<D>({
  /// Axis orientation ([AxisOrientation.top], [AxisOrientation.right],
  /// [AxisOrientation.bottom], or [AxisOrientation.left]).
  required final AxisOrientation orientation,

  /// Start coordinate of the domain spine (`range.first + offset`).
  required final double range0,

  /// End coordinate of the domain spine (`range.last + offset`).
  required final double range1,

  /// Pixel offset applied to the domain path and tick positions (`0.5` by
  /// default).
  required final double offset,

  /// Length of each inner tick line.
  required final double tickSizeInner,

  /// Length of the outer end caps on the domain path.
  required final double tickSizeOuter,

  /// Gap between the inner tick end (when positive) and the tick label.
  required final double tickPadding,

  /// Distance from the axis baseline to tick labels:
  /// `max(tickSizeInner, 0) + tickPadding`.
  required final double spacing,

  /// Computed ticks in scale order.
  required List<AxisTick<D>> ticks,

  /// Optional precomputed tick positions buffer matching [ticks].
  Float64List? tickPositions,
}) {
  /// Creates an immutable [AxisLayout].
  this;

  /// Unmodifiable list of computed ticks in scale order.
  final List<AxisTick<D>> ticks = UnmodifiableListView<AxisTick<D>>(ticks);

  final Float64List _tickPositions =
      tickPositions ?? _extractPositions<D>(ticks);

  static Float64List _extractPositions<D>(List<AxisTick<D>> ticks) {
    final n = ticks.length;
    final out = Float64List(n);
    for (var i = 0; i < n; ++i) {
      out[i] = ticks[i].position;
    }
    return out;
  }

  /// Direction multiplier `k`: `-1` for [AxisOrientation.top] and
  /// [AxisOrientation.left], `+1` for [AxisOrientation.right] and
  /// [AxisOrientation.bottom].
  int get direction => orientation.direction;

  /// Read-only [Float64List] view of every tick's [AxisTick.position].
  Float64List get tickPositions => _tickPositions.asUnmodifiableView();

  /// `axis.js:91-94` returns the SVG `d` attribute string for the axis domain
  /// path, matching upstream `d3-axis` character-for-character.
  String domainPath() {
    final k = direction;
    final r0 = _jsNumber(range0);
    final r1 = _jsNumber(range1);
    final off = _jsNumber(offset);
    if (orientation.isVertical) {
      if (tickSizeOuter != 0) {
        final outer = _jsNumber(k * tickSizeOuter);
        return 'M$outer,${r0}H${off}V${r1}H$outer';
      }
      return 'M$off,${r0}V$r1';
    }
    if (tickSizeOuter != 0) {
      final outer = _jsNumber(k * tickSizeOuter);
      return 'M$r0,${outer}V${off}H${r1}V$outer';
    }
    return 'M$r0,${off}H$r1';
  }

  /// Draws the domain spine (and outer end caps when [tickSizeOuter] is
  /// non-zero) directly into [context] without intermediate SVG string
  /// building.
  // DIVERGES(d3-axis): adapt-axis-fast-forms, direct CanvasPath domain emit.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void drawDomain(CanvasPath context) {
    final k = direction;
    if (orientation.isVertical) {
      if (tickSizeOuter != 0) {
        final outer = k * tickSizeOuter;
        context
          ..moveTo(outer, range0)
          ..lineTo(offset, range0)
          ..lineTo(offset, range1)
          ..lineTo(outer, range1);
      } else {
        context
          ..moveTo(offset, range0)
          ..lineTo(offset, range1);
      }
    } else {
      if (tickSizeOuter != 0) {
        final outer = k * tickSizeOuter;
        context
          ..moveTo(range0, outer)
          ..lineTo(range0, offset)
          ..lineTo(range1, offset)
          ..lineTo(range1, outer);
      } else {
        context
          ..moveTo(range0, offset)
          ..lineTo(range1, offset);
      }
    }
  }

  /// Draws every inner tick line segment directly into [context].
  // DIVERGES(d3-axis): adapt-axis-fast-forms, direct Float64List tick emit.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void drawTicks(CanvasPath context) {
    final tickEnd = direction * tickSizeInner;
    final positions = _tickPositions;
    final n = positions.length;
    if (orientation.isVertical) {
      for (var i = 0; i < n; ++i) {
        final pos = positions[i];
        if (!pos.isFinite) continue;
        context
          ..moveTo(0, pos)
          ..lineTo(tickEnd, pos);
      }
    } else {
      for (var i = 0; i < n; ++i) {
        final pos = positions[i];
        if (!pos.isFinite) continue;
        context
          ..moveTo(pos, 0)
          ..lineTo(pos, tickEnd);
      }
    }
  }

  /// Draws both the domain path and all inner tick lines into [context] in one
  /// pass.
  // DIVERGES(d3-axis): adapt-axis-fast-forms, single-pass domain + ticks emit.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  @pragma('wasm:prefer-inline')
  void draw(CanvasPath context) {
    drawDomain(context);
    drawTicks(context);
  }

  @override
  // All fields are final and lists are unmodifiable views (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AxisLayout<D>) return false;
    if (orientation != other.orientation ||
        !_sameDouble(range0, other.range0) ||
        !_sameDouble(range1, other.range1) ||
        !_sameDouble(offset, other.offset) ||
        !_sameDouble(tickSizeInner, other.tickSizeInner) ||
        !_sameDouble(tickSizeOuter, other.tickSizeOuter) ||
        !_sameDouble(tickPadding, other.tickPadding) ||
        !_sameDouble(spacing, other.spacing) ||
        ticks.length != other.ticks.length) {
      return false;
    }
    for (var i = 0; i < ticks.length; ++i) {
      if (ticks[i] != other.ticks[i]) return false;
    }
    return true;
  }

  @override
  // All fields are final and lists are unmodifiable views (no meta dep).
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(
    orientation,
    _hashDouble(range0),
    _hashDouble(range1),
    _hashDouble(offset),
    _hashDouble(tickSizeInner),
    _hashDouble(tickSizeOuter),
    _hashDouble(tickPadding),
    _hashDouble(spacing),
    Object.hashAll(ticks),
  );

  @override
  String toString() =>
      'AxisLayout($orientation, range: [$range0, $range1], '
      'ticks: ${ticks.length})';
}

@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
double _bandShift<D>(AxisScale<D> scale, double offset) {
  final bw = scale.bandwidth;
  if (bw == null) return 0;
  var shift = math.max<double>(0, bw - offset * 2) * 0.5;
  if (scale.round) shift = (shift + 0.5).floorToDouble();
  return shift;
}

@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('wasm:prefer-inline')
String _defaultLabel<D>(D value) {
  final v = axisIdentity<D>(value);
  return v is String ? v : '$v';
}

/// `axis.js:31` typed axis generator for a scale of domain type [D].
///
/// Configure with properties or fluent helpers (`ticksCount`, `ticksInterval`,
/// `ticksSpec`, `tickValues`, `tickFormat`, `tickSize`, `tickSizeInner`,
/// `tickSizeOuter`, `tickPadding`, `offset`) and call [layout] to compute an
/// immutable [AxisLayout].
// DIVERGES(d3-axis): adapt-axis-typed-api, generic Axis<D> generator class.
final class Axis<D>(
  /// Orientation of this axis.
  final AxisOrientation orientation,

  /// Scale projected by this axis.
  AxisScale<D> scale,
) {
  /// Creates an axis generator with the given [orientation] and [scale].
  this;

  /// Creates a top-oriented axis for [scale].
  new top(AxisScale<D> scale) : this(AxisOrientation.top, scale);

  /// Creates a right-oriented axis for [scale].
  new right(AxisScale<D> scale) : this(AxisOrientation.right, scale);

  /// Creates a bottom-oriented axis for [scale].
  new bottom(AxisScale<D> scale) : this(AxisOrientation.bottom, scale);

  /// Creates a left-oriented axis for [scale].
  new left(AxisScale<D> scale) : this(AxisOrientation.left, scale);

  /// Creates a typed axis for a [ScaleLinear].
  static Axis<num> linear(
    AxisOrientation orientation,
    ScaleLinear<double> scale,
  ) => Axis<num>(orientation, AxisScale.linear(scale));

  /// Creates a typed axis for a [ScaleLog].
  static Axis<num> log(AxisOrientation orientation, ScaleLog<double> scale) =>
      Axis<num>(orientation, AxisScale.log(scale));

  /// Creates a typed axis for a [ScalePow] (including `scaleSqrt`).
  static Axis<num> pow(AxisOrientation orientation, ScalePow<double> scale) =>
      Axis<num>(orientation, AxisScale.pow(scale));

  /// Creates a typed axis for a [ScaleSymlog].
  static Axis<num> symlog(
    AxisOrientation orientation,
    ScaleSymlog<double> scale,
  ) => Axis<num>(orientation, AxisScale.symlog(scale));

  /// Creates a typed axis for a [ScaleIdentity].
  static Axis<num> identity(AxisOrientation orientation, ScaleIdentity scale) =>
      Axis<num>(orientation, AxisScale.identity(scale));

  /// Creates a typed axis for a [ScaleRadial].
  static Axis<num> radial(AxisOrientation orientation, ScaleRadial scale) =>
      Axis<num>(orientation, AxisScale.radial(scale));

  /// Creates a typed axis for a [ScaleTime] (local or UTC).
  static Axis<DateTime> time(
    AxisOrientation orientation,
    ScaleTime<double> scale,
  ) => Axis<DateTime>(orientation, AxisScale.time(scale));

  /// Creates a typed axis for a [ScaleBand].
  static Axis<D> band<D>(AxisOrientation orientation, ScaleBand<D> scale) =>
      Axis<D>(orientation, AxisScale.band<D>(scale));

  /// Creates a typed axis for a [ScalePoint].
  static Axis<D> point<D>(AxisOrientation orientation, ScalePoint<D> scale) =>
      Axis<D>(orientation, AxisScale.point<D>(scale));

  /// Creates a typed axis for a [ScaleOrdinal] with numeric range.
  static Axis<D> ordinal<D, R extends num>(
    AxisOrientation orientation,
    ScaleOrdinal<D, R> scale,
  ) => Axis<D>(orientation, AxisScale.ordinal<D, R>(scale));

  /// The scale currently attached to this axis (`axis.js:117`).
  AxisScale<D> scale = scale;

  /// Current typed tick specification (`null` means upstream empty
  /// `tickArguments`, using scale defaults).
  AxisTickSpec? ticksSpec;

  List<D>? _tickValues;

  /// Custom tick label formatter, or `null` to use [scale]'s default
  /// formatter (`axis.js:133`).
  AxisTickFormat<D>? tickFormat;

  double _tickSizeInner = 6;
  double _tickSizeOuter = 6;
  double _tickPadding = 3;
  double _offset = 0.5;

  /// Sets a count-based [AxisTickCount] specification and returns `this`
  /// (`axis.js:121` `axis.ticks(count, specifier)`).
  Axis<D> ticksCount(num count, [String? specifier]) {
    ticksSpec = AxisTickCount(count, specifier);
    // Upstream returns the axis for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// Sets a calendar [AxisTickInterval] specification and returns `this`
  /// (`axis.js:121` `axis.ticks(interval, specifier)`).
  Axis<D> ticksInterval(TimeInterval interval, [String? specifier]) {
    ticksSpec = AxisTickInterval(interval, specifier);
    // Upstream returns the axis for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// Convenience alias mirroring upstream `axis.ticks([count, specifier])`:
  /// passing `null` clears [ticksSpec]; passing [count] sets [AxisTickCount].
  Axis<D> ticks([num? count, String? specifier]) {
    ticksSpec = count == null ? null : AxisTickCount(count, specifier);
    // Upstream returns the axis for chaining.
    // ignore: avoid_returning_this
    return this;
  }

  /// Explicit tick values, or `null` to generate ticks from [scale]
  /// (`axis.js:129`).
  ///
  /// Both the getter and setter make defensive copies, matching upstream.
  List<D>? get tickValues =>
      _tickValues == null ? null : List<D>.of(_tickValues!);
  set tickValues(Iterable<D>? values) =>
      _tickValues = values == null ? null : List<D>.of(values);

  /// Inner tick size (`axis.js:137`); setting this sets both [tickSizeInner]
  /// and [tickSizeOuter] to the same value.
  double get tickSize => _tickSizeInner;
  set tickSize(num value) {
    final v = value.toDouble();
    _tickSizeInner = v;
    _tickSizeOuter = v;
  }

  /// Length of each inner tick mark (`axis.js:141`; default `6`).
  double get tickSizeInner => _tickSizeInner;
  set tickSizeInner(num value) => _tickSizeInner = value.toDouble();

  /// Length of the outer end caps on the domain path (`axis.js:145`; default
  /// `6`).
  double get tickSizeOuter => _tickSizeOuter;
  set tickSizeOuter(num value) => _tickSizeOuter = value.toDouble();

  /// Padding between ticks and tick labels (`axis.js:149`; default `3`).
  double get tickPadding => _tickPadding;
  set tickPadding(num value) => _tickPadding = value.toDouble();

  /// Pixel offset applied to the domain path and tick positions (`axis.js:153`;
  /// default `0.5`).
  double get offset => _offset;
  set offset(num value) => _offset = value.toDouble();

  /// Computes the immutable [AxisLayout] for the current scale and settings
  /// (`axis.js:43-115`).
  ///
  /// Uses zero-closure tick evaluation, pre-sized fixed-length tick lists, and
  /// direct [Float64List] coordinate emission without copying [scale].
  // DIVERGES(d3-axis): adapt-axis-dom-free-layout, returns immutable layout.
  // DIVERGES(d3-axis): adapt-axis-fast-forms, zero-closure pre-sized layout.
  AxisLayout<D> layout() {
    final s = scale;
    final off = _offset;
    final values = _tickValues ?? (s.ticks(ticksSpec) ?? s.domain);
    final format = tickFormat ?? s.tickFormat(ticksSpec);
    final spacing = math.max<double>(_tickSizeInner, 0) + _tickPadding;
    final r = s.range;
    final range0 = (r.isEmpty ? double.nan : r.first) + off;
    final range1 = (r.isEmpty ? double.nan : r.last) + off;
    final shift = _bandShift<D>(s, off);
    final n = values.length;
    final positions = Float64List(n);
    final List<AxisTick<D>> ticks;

    if (n == 0) {
      ticks = List<AxisTick<D>>.empty();
    } else if (shift == 0) {
      if (format != null) {
        final d0 = values[0];
        final p0 = (s(d0) ?? double.nan) + off;
        positions[0] = p0;
        ticks = List<AxisTick<D>>.filled(
          n,
          AxisTick<D>(value: d0, position: p0, label: format(d0)),
        );
        for (var i = 1; i < n; ++i) {
          final d = values[i];
          final p = (s(d) ?? double.nan) + off;
          positions[i] = p;
          ticks[i] = AxisTick<D>(value: d, position: p, label: format(d));
        }
      } else {
        final d0 = values[0];
        final p0 = (s(d0) ?? double.nan) + off;
        positions[0] = p0;
        ticks = List<AxisTick<D>>.filled(
          n,
          AxisTick<D>(value: d0, position: p0, label: _defaultLabel<D>(d0)),
        );
        for (var i = 1; i < n; ++i) {
          final d = values[i];
          final p = (s(d) ?? double.nan) + off;
          positions[i] = p;
          ticks[i] = AxisTick<D>(
            value: d,
            position: p,
            label: _defaultLabel<D>(d),
          );
        }
      }
    } else {
      if (format != null) {
        final d0 = values[0];
        final p0 = ((s(d0) ?? double.nan) + shift) + off;
        positions[0] = p0;
        ticks = List<AxisTick<D>>.filled(
          n,
          AxisTick<D>(value: d0, position: p0, label: format(d0)),
        );
        for (var i = 1; i < n; ++i) {
          final d = values[i];
          final p = ((s(d) ?? double.nan) + shift) + off;
          positions[i] = p;
          ticks[i] = AxisTick<D>(value: d, position: p, label: format(d));
        }
      } else {
        final d0 = values[0];
        final p0 = ((s(d0) ?? double.nan) + shift) + off;
        positions[0] = p0;
        ticks = List<AxisTick<D>>.filled(
          n,
          AxisTick<D>(value: d0, position: p0, label: _defaultLabel<D>(d0)),
        );
        for (var i = 1; i < n; ++i) {
          final d = values[i];
          final p = ((s(d) ?? double.nan) + shift) + off;
          positions[i] = p;
          ticks[i] = AxisTick<D>(
            value: d,
            position: p,
            label: _defaultLabel<D>(d),
          );
        }
      }
    }

    return AxisLayout<D>(
      orientation: orientation,
      range0: range0,
      range1: range1,
      offset: off,
      tickSizeInner: _tickSizeInner,
      tickSizeOuter: _tickSizeOuter,
      tickPadding: _tickPadding,
      spacing: spacing,
      ticks: ticks,
      tickPositions: positions,
    );
  }

  /// Callable alias for [layout].
  AxisLayout<D> call() => layout();

  /// Computes only the projected tick coordinates into a [Float64List] without
  /// formatting tick labels or allocating [AxisTick] instances.
  // DIVERGES(d3-axis): adapt-axis-fast-forms, direct Float64List emission.
  Float64List computeTickPositions() {
    final s = scale;
    final off = _offset;
    final values = _tickValues ?? (s.ticks(ticksSpec) ?? s.domain);
    final shift = _bandShift<D>(s, off);
    final n = values.length;
    final out = Float64List(n);
    if (shift == 0) {
      for (var i = 0; i < n; ++i) {
        out[i] = (s(values[i]) ?? double.nan) + off;
      }
    } else {
      for (var i = 0; i < n; ++i) {
        out[i] = ((s(values[i]) ?? double.nan) + shift) + off;
      }
    }
    return out;
  }

  /// Emits the domain path and all inner tick lines directly into [context] in
  /// a single pass with no intermediate [AxisLayout], [AxisTick], or SVG
  /// string allocation.
  // DIVERGES(d3-axis): adapt-axis-fast-forms, single-pass direct path batch.
  void drawTo(CanvasPath context) {
    final s = scale;
    final off = _offset;
    final r = s.range;
    final range0 = (r.isEmpty ? double.nan : r.first) + off;
    final range1 = (r.isEmpty ? double.nan : r.last) + off;
    final k = orientation.direction;
    final isVertical = orientation.isVertical;

    if (isVertical) {
      if (_tickSizeOuter != 0) {
        final outer = k * _tickSizeOuter;
        context
          ..moveTo(outer, range0)
          ..lineTo(off, range0)
          ..lineTo(off, range1)
          ..lineTo(outer, range1);
      } else {
        context
          ..moveTo(off, range0)
          ..lineTo(off, range1);
      }
    } else {
      if (_tickSizeOuter != 0) {
        final outer = k * _tickSizeOuter;
        context
          ..moveTo(range0, outer)
          ..lineTo(range0, off)
          ..lineTo(range1, off)
          ..lineTo(range1, outer);
      } else {
        context
          ..moveTo(range0, off)
          ..lineTo(range1, off);
      }
    }

    final values = _tickValues ?? (s.ticks(ticksSpec) ?? s.domain);
    final shift = _bandShift<D>(s, off);
    final tickEnd = k * _tickSizeInner;
    final n = values.length;

    if (isVertical) {
      if (shift == 0) {
        for (var i = 0; i < n; ++i) {
          final pos = (s(values[i]) ?? double.nan) + off;
          if (!pos.isFinite) continue;
          context
            ..moveTo(0, pos)
            ..lineTo(tickEnd, pos);
        }
      } else {
        for (var i = 0; i < n; ++i) {
          final pos = ((s(values[i]) ?? double.nan) + shift) + off;
          if (!pos.isFinite) continue;
          context
            ..moveTo(0, pos)
            ..lineTo(tickEnd, pos);
        }
      }
    } else {
      if (shift == 0) {
        for (var i = 0; i < n; ++i) {
          final pos = (s(values[i]) ?? double.nan) + off;
          if (!pos.isFinite) continue;
          context
            ..moveTo(pos, 0)
            ..lineTo(pos, tickEnd);
        }
      } else {
        for (var i = 0; i < n; ++i) {
          final pos = ((s(values[i]) ?? double.nan) + shift) + off;
          if (!pos.isFinite) continue;
          context
            ..moveTo(pos, 0)
            ..lineTo(pos, tickEnd);
        }
      }
    }
  }
}

/// `axis.js:160` constructs a new top-oriented axis generator for [scale].
Axis<D> axisTop<D>(AxisScale<D> scale) => Axis<D>(AxisOrientation.top, scale);

/// `axis.js:164` constructs a new right-oriented axis generator for [scale].
Axis<D> axisRight<D>(AxisScale<D> scale) =>
    Axis<D>(AxisOrientation.right, scale);

/// `axis.js:168` constructs a new bottom-oriented axis generator for [scale].
Axis<D> axisBottom<D>(AxisScale<D> scale) =>
    Axis<D>(AxisOrientation.bottom, scale);

/// `axis.js:172` constructs a new left-oriented axis generator for [scale].
Axis<D> axisLeft<D>(AxisScale<D> scale) => Axis<D>(AxisOrientation.left, scale);
