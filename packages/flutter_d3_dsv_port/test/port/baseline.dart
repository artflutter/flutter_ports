// Original code, not ported from d3-dsv: benchmark twins.
import 'dart:collection';

/// A raw row of string cells, from dsv.js:7-11.
typedef DsvRow = Map<String, String>;

/// Parsed rows with their original column order, from dsv.js:60-70.
final class DsvParsedTable<T>(Iterable<T> rows, Iterable<String> columns)
    extends ListBase<T> {
  /// Builds a mutable table from typed rows and column names.
  this;

  final List<T> _rows = List<T>.of(rows);

  /// Header cells, including duplicate names, in input order.
  final List<String> columns = List<String>.of(columns);

  @override
  int get length => _rows.length;
  @override
  set length(int value) => _rows.length = value;
  @override
  T operator [](int index) => _rows[index];
  @override
  void operator []=(int index, T value) => _rows[index] = value;
  @override
  void add(T element) => _rows.add(element);
  @override
  void addAll(Iterable<T> iterable) => _rows.addAll(iterable);
}

List<String> _inferColumns(Iterable<Map<String, Object?>> rows) =>
    {for (final row in rows) ...row.keys}.toList();

String _pad(int value, int width) => value.toString().padLeft(width, '0');

String _formatDate(DateTime value) {
  final date = value.toUtc();
  final year = date.year;
  final y = year < 0
      ? '-${_pad(-year, 6)}'
      : year > 9999
      ? '+${_pad(year, 6)}'
      : _pad(year, 4);
  final day = '$y-${_pad(date.month, 2)}-${_pad(date.day, 2)}';
  if (date.hour == 0 &&
      date.minute == 0 &&
      date.second == 0 &&
      date.millisecond == 0) {
    return day;
  }
  final time = '${day}T${_pad(date.hour, 2)}:${_pad(date.minute, 2)}';
  if (date.millisecond != 0) {
    return '$time:${_pad(date.second, 2)}.${_pad(date.millisecond, 3)}Z';
  }
  if (date.second != 0) return '$time:${_pad(date.second, 2)}Z';
  return '${time}Z';
}

/// Creates the delimiter-specific parser/formatter, from dsv.js:55.
DsvFormat dsvFormat(String delimiter) => DsvFormat(delimiter);

/// Native parser and formatter corresponding to the object in dsv.js:190-198.
final class DsvFormat(
  /// The field separator.
  final String delimiter,
) {
  /// Creates a format for one non-quote, non-newline UTF-16 code unit.
  this {
    if (delimiter.length != 1 || '"\r\n'.contains(delimiter)) {
      throw ArgumentError.value(
        delimiter,
        'delimiter',
        'Expected one non-quote, non-newline UTF-16 code unit',
      );
    }
    _reFormat = RegExp('["${RegExp.escape(delimiter)}\r\n]');
  }

  late final RegExp _reFormat;

  /// Parses string-valued records with column metadata, dsv.js:60.
  DsvParsedTable<DsvRow> parse(String text) =>
      parseAs(text, (row, _, _) => row);

  /// Converts records, skipping null results; indices count input data rows.
  DsvParsedTable<T> parseAs<T>(
    String text,
    T? Function(DsvRow row, int index, List<String> columns) convert,
  ) {
    var columns = <String>[];
    final rows = parseRowsAs<T>(text, (cells, index) {
      if (index == 0) {
        columns = cells;
        return null;
      }
      final row = <String, String>{};
      for (var i = 0; i < columns.length; i++) {
        row[columns[i]] = i < cells.length ? cells[i] : '';
      }
      return convert(row, index - 1, columns);
    });
    return DsvParsedTable(rows, columns);
  }

  /// Parses rows without interpreting a header, dsv.js:73.
  List<List<String>> parseRows(String text) =>
      parseRowsAs(text, (row, _) => row);

  /// Converts raw rows and skips null results, dsv.js:73-123.
  List<T> parseRowsAs<T>(
    String text,
    T? Function(List<String> row, int index) convert,
  ) {
    final result = <T>[];
    if (text.isEmpty) return result;
    var n = text.length;
    if (n > 0 && text[n - 1] == '\n') n--;
    if (n > 0 && text[n - 1] == '\r') n--;
    var i = 0;
    var index = 0;
    var eof = false;
    while (!eof) {
      final row = <String>[];
      var eol = false;
      while (!eof && !eol) {
        final start = i;
        String value;
        if (i < n && text[i] == '"') {
          var closed = false;
          i++;
          while (i < n) {
            if (text[i++] == '"') {
              if (i < n && text[i] == '"') {
                i++;
              } else {
                closed = true;
                break;
              }
            }
          }
          value = text
              .substring(
                start + 1,
                closed ? i - 1 : (n + 1).clamp(0, text.length),
              )
              .replaceAll('""', '"');
        } else {
          while (i < n &&
              text[i] != delimiter &&
              text[i] != '\n' &&
              text[i] != '\r') {
            i++;
          }
          value = text.substring(start, i);
        }
        row.add(value);
        if (i >= n) {
          eof = true;
        } else {
          final c = text[i++];
          if (c == '\n' || c == '\r') {
            eol = true;
            if (c == '\r' && i < n && text[i] == '\n') i++;
          }
        }
      }
      final value = convert(row, index++);
      if (value != null) result.add(value);
    }
    return result;
  }

  /// Formats records with a header and LF separators, dsv.js:144.
  String format(Iterable<Map<String, Object?>> rows, [List<String>? columns]) {
    final data = rows.toList();
    final names = columns ?? _inferColumns(data);
    return [
      formatRow(names),
      for (final row in data) formatRow(names.map((name) => row[name])),
    ].join('\n');
  }

  /// Formats records without a header, dsv.js:149.
  String formatBody(
    Iterable<Map<String, Object?>> rows, [
    List<String>? columns,
  ]) {
    final data = rows.toList();
    final names = columns ?? _inferColumns(data);
    return formatRows(data.map((row) => names.map((name) => row[name])));
  }

  /// Formats arrays of cells, dsv.js:154.
  String formatRows(Iterable<Iterable<Object?>> rows) =>
      rows.map(formatRow).join('\n');

  /// Formats one array of cells, dsv.js:158.
  String formatRow(Iterable<Object?> row) =>
      row.map(formatValue).join(delimiter);

  /// Formats and quotes a cell, dsv.js:162. Null is an empty field.
  String formatValue(Object? value) {
    final text = switch (value) {
      null || DsvNull() => '',
      DateTime() => _formatDate(value),
      DsvDate(:final value) =>
        value == null ? 'Invalid Date' : _formatDate(value),
      DsvBool(:final value) => value.toString(),
      DsvNumber(:final value) => _numberText(value),
      DsvString(:final value) => value,
      double() => _numberText(value),
      _ => value.toString(),
    };
    return _reFormat.hasMatch(text) ? '"${text.replaceAll('"', '""')}"' : text;
  }
}

String _numberText(double value) {
  if (value == 0) return '0';
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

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

final _isoPattern = RegExp(
  r'^([-+]\d{2})?\d{4}(-\d{2}(-\d{2})?)?(T\d{2}:\d{2}(:\d{2}(\.\d{3})?)?(Z|[-+]\d{2}:\d{2})?)?$',
);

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
  if (_isoPattern.hasMatch(text)) return DsvDate(_parseDate(text));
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
      return int.tryParse(digits, radix: radix)?.toDouble();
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
  return double.tryParse(text);
}

DateTime? _parseDate(String text) {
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
  if (hour > 24 || minute > 59) return null;
  return DateTime.tryParse('$date$time');
}
