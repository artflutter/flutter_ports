// Ported from d3-dsv v3.0.1 src/autoType.js (ISC, Mike Bostock).
// DIVERGES(d3-dsv): adapt-dsv-typed-values, native forms.

part of 'index.dart';

/// A statically typed automatically inferred cell, from autoType.js:1-20.
sealed class const DsvValue() {
  /// The number, or null when this is another variant.
  double? get asDouble => switch (this) {
    DsvNumber(:final value) => value,
    _ => null,
  };

  /// The boolean, or null when this is another variant.
  bool? get asBool => switch (this) {
    DsvBool(:final value) => value,
    _ => null,
  };

  /// The date, or null for an invalid date or another variant.
  DateTime? get asDateTime => switch (this) {
    DsvDate(:final value) => value,
    _ => null,
  };

  /// The original string, or null when this is another variant.
  String? get asString => switch (this) {
    DsvString(:final value) => value,
    _ => null,
  };
}

/// An empty or whitespace-only cell.
final class const DsvNull() extends DsvValue {
  /// Creates an empty cell.
  this;
}

/// A lowercase true or false cell.
final class const DsvBool(
  /// The inferred payload.
  final bool value,
) extends DsvValue {
  /// Creates a boolean cell.
  this;
}

/// A numeric cell, including NaN and infinities.
final class const DsvNumber(
  /// The inferred payload.
  final double value,
) extends DsvValue {
  /// Creates a numeric cell.
  this;
}

/// An ISO date; null represents an upstream invalid Date.
final class const DsvDate(
  /// The inferred payload.
  final DateTime? value,
) extends DsvValue {
  /// Creates a date cell.
  this;
}

/// Text which did not match another type; whitespace is preserved.
final class const DsvString(
  /// The inferred payload.
  final String value,
) extends DsvValue {
  /// Creates a text cell.
  this;
}

// DIVERGES(d3-dsv): adapt-dsv-fast-forms, native forms.
bool _isIsoDate(String text) {
  var i = 0;
  bool digits(int count) {
    if (i + count > text.length) return false;
    final end = i + count;
    while (i < end) {
      final c = text.codeUnitAt(i++);
      if (c < 48 || c > 57) return false;
    }
    return true;
  }

  bool take(int code) {
    if (i < text.length && text.codeUnitAt(i) == code) {
      i++;
      return true;
    }
    return false;
  }

  final signed = take(43) || take(45);
  if (!digits(signed ? 6 : 4)) return false;
  if (take(45)) {
    if (!digits(2)) return false;
    if (take(45) && !digits(2)) return false;
  }
  if (take(84)) {
    if (!digits(2) || !take(58) || !digits(2)) return false;
    if (take(58)) {
      if (!digits(2)) return false;
      if (take(46) && !digits(3)) return false;
    }
    if (!take(90) && (take(43) || take(45))) {
      if (!digits(2) || !take(58) || !digits(2)) return false;
    }
  }
  return i == text.length;
}

/// Infers cell values without mutating the string row, autoType.js:1.
Map<String, DsvValue> autoType(DsvRow row) => {
  for (final entry in row.entries) entry.key: _autoValue(entry.value),
};

DsvValue _autoValue(String original) {
  final text = original.trim();
  if (text.isEmpty) return const DsvNull();
  if (text == 'true') return const DsvBool(true);
  if (text == 'false') return const DsvBool(false);
  if (text == 'NaN') return const DsvNumber(double.nan);
  final number = _parseNumber(text);
  if (number != null) return DsvNumber(number);
  if (_isIsoDate(text)) return DsvDate(_parseDate(text));
  return DsvString(original);
}

double? _parseNumber(String text) {
  if (text.length > 2 && text.codeUnitAt(0) == 48) {
    final radix = switch (text.codeUnitAt(1)) {
      120 || 88 => 16,
      111 || 79 => 8,
      98 || 66 => 2,
      _ => 0,
    };
    if (radix != 0) {
      final digits = text.substring(2);
      if (digits.startsWith('+') || digits.startsWith('-')) return null;
      return BigInt.tryParse(digits, radix: radix)?.toDouble();
    }
  }
  if (text == 'Infinity' || text == '+Infinity') return double.infinity;
  if (text == '-Infinity') return double.negativeInfinity;
  final first = text.codeUnitAt(0);
  if (!(first >= 48 && first <= 57 ||
      first == 43 ||
      first == 45 ||
      first == 46)) {
    return null;
  }
  final number = double.tryParse(text);
  return number != null && !number.isNaN ? number : null;
}

DateTime? _parseDate(String text) {
  if (text.startsWith('-000000')) return null;
  final t = text.indexOf('T');
  var date = t < 0 ? text : text.substring(0, t);
  final yearLength = date.startsWith('+') || date.startsWith('-') ? 7 : 4;
  if (date.length == yearLength) date += '-01';
  if (date.length == yearLength + 3) date += '-01';
  final month = int.parse(date.substring(yearLength + 1, yearLength + 3));
  final day = int.parse(date.substring(yearLength + 4));
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (t < 0) return DateTime.tryParse('${date}T00:00:00Z');
  final time = text.substring(t);
  final hour = int.parse(time.substring(1, 3));
  final minute = int.parse(time.substring(4, 6));
  final second = time.length > 6 && time.codeUnitAt(6) == 58
      ? int.parse(time.substring(7, 9))
      : 0;
  final millis = time.length > 9 && time.codeUnitAt(9) == 46
      ? int.parse(time.substring(10, 13))
      : 0;
  if (hour > 24 ||
      minute > 59 ||
      second > 59 ||
      hour == 24 && (minute != 0 || second != 0 || millis != 0)) {
    return null;
  }
  final plus = time.indexOf('+');
  final zone = plus >= 0 ? plus : time.indexOf('-');
  if (zone >= 0 &&
      (int.parse(time.substring(zone + 1, zone + 3)) > 23 ||
          int.parse(time.substring(zone + 4)) > 59)) {
    return null;
  }
  return DateTime.tryParse('$date$time');
}
