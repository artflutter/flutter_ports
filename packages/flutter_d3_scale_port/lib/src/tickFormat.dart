// Ported from d3-scale v4.0.2 src/tickFormat.js (ISC, Mike Bostock).

part of 'index.dart';

/// tickFormat.js:4 the default export (`tickFormat` of index.js): a number
/// format for the ticks of the extent [start]–[stop] and the tick [count],
/// with the d3-format [specifier] (`",f"` by default).
///
/// With no precision in [specifier], the format takes the precision of the
/// tick step: a prefix precision for the type `s` (with the SI prefix of the
/// larger of `|start|` and `|stop|`), a significant-digit precision for the
/// types `""`, `e`, `g`, `p` and `r`, and a fixed precision for `f` and
/// `%`.
///
/// ```dart
/// final f = tickFormat(0, 1, 20);
/// f(0.2); // "0.20"
/// tickFormat(0, 1e6, 10, r'$s')(0.51e6); // "$0.5M"
/// ```
String Function(num) tickFormat(
  num start,
  num stop,
  num count, [
  String? specifier,
]) => _tickFormat(start.toDouble(), stop.toDouble(), count, specifier);

String Function(num) _tickFormat(
  double start,
  double stop,
  num count,
  String? specifier,
) {
  final step = array.tickStep(start, stop, count);
  final spec = fmt.formatSpecifier(specifier ?? ',f');
  int? precision;
  switch (spec.type) {
    case 's':
      final value = math.max(start.abs(), stop.abs());
      if (spec.precision == null &&
          (precision = fmt.precisionPrefix(step, value)) != null) {
        spec.precision = precision;
      }
      return fmt.formatPrefixFromSpecifier(spec, value).call;
    case '' || 'e' || 'g' || 'p' || 'r':
      if (spec.precision == null &&
          (precision = fmt.precisionRound(
                step,
                math.max(start.abs(), stop.abs()),
              )) !=
              null) {
        spec.precision = precision! - (spec.type == 'e' ? 1 : 0);
      }
    case 'f' || '%':
      if (spec.precision == null &&
          (precision = fmt.precisionFixed(step)) != null) {
        spec.precision = precision! - (spec.type == '%' ? 2 : 0);
      }
  }
  return fmt.formatFromSpecifier(spec).call;
}
