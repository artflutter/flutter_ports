// Ported from d3-dsv v3.0.1 src/dsv.js (ISC, Mike Bostock).
// DIVERGES(d3-dsv): adapt-dsv-typed-api, native maps and generic converters.

// DIVERGES(d3-dsv): adapt-dsv-fast-forms, UTF-16 scanning and buffered output.

part of 'index.dart';

/// A raw row of string cells, from dsv.js:7-11.
typedef DsvRow = Map<String, String>;

/// Parsed rows with their original column order, from dsv.js:64-71.
final class DsvParsedTable<T>(
  Iterable<T> rows,

  /// Header cells, including duplicate names, in input order.
  final List<String> columns,
) extends ListBase<T> {
  /// Builds a mutable table from typed rows and column names.
  this;

  final List<T> _rows = List<T>.of(rows);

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
  @override
  void insert(int index, T element) => _rows.insert(index, element);
  @override
  void insertAll(int index, Iterable<T> iterable) =>
      _rows.insertAll(index, iterable);
  @override
  void replaceRange(int start, int end, Iterable<T> newContents) =>
      _rows.replaceRange(start, end, newContents);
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

/// Creates the delimiter-specific parser/formatter, from dsv.js:60.
DsvFormat dsvFormat(String delimiter) => DsvFormat(delimiter);

/// Native parser and formatter corresponding to the object in dsv.js:155-163.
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
    _delimiterCode = delimiter.codeUnitAt(0);
  }

  late final int _delimiterCode;

  /// Parses string-valued records with column metadata, dsv.js:64.
  DsvParsedTable<DsvRow> parse(String text) =>
      parseAs(text, (row, _, _) => row);

  /// Converts records, skipping null results; indices count input data rows.
  DsvParsedTable<T> parseAs<T>(
    String text,
    T? Function(DsvRow row, int index, List<String> columns) convert,
  ) {
    var columns = <String>[];
    var names = <String>[];
    final rows = parseRowsAs<T>(text, (cells, index) {
      if (index == 0) {
        columns = cells;
        names = List<String>.of(cells);
        return null;
      }
      final row = <String, String>{};
      for (var i = 0; i < names.length; i++) {
        row[names[i]] = i < cells.length ? cells[i] : '';
      }
      return convert(row, index - 1, columns);
    });
    return DsvParsedTable(rows, columns);
  }

  /// Parses rows without interpreting a header, dsv.js:73.
  List<List<String>> parseRows(String text) =>
      parseRowsAs(text, (row, _) => row);

  /// Converts raw rows and skips null results, dsv.js:73-120.
  List<T> parseRowsAs<T>(
    String text,
    T? Function(List<String> row, int index) convert,
  ) {
    final result = <T>[];
    if (text.isEmpty) return result;
    var n = text.length;
    if (n > 0 && text.codeUnitAt(n - 1) == 10) n--;
    if (n > 0 && text.codeUnitAt(n - 1) == 13) n--;
    var i = 0;
    var index = 0;
    var eof = false;
    while (!eof) {
      final row = <String>[];
      var eol = false;
      while (!eof && !eol) {
        final start = i;
        String value;
        if (i < n && text.codeUnitAt(i) == 34) {
          var escaped = false;
          var closed = false;
          i++;
          while (i < n) {
            if (text.codeUnitAt(i++) == 34) {
              if (i < n && text.codeUnitAt(i) == 34) {
                escaped = true;
                i++;
              } else {
                closed = true;
                break;
              }
            }
          }
          value = text.substring(
            start + 1,
            closed ? i - 1 : (n + 1).clamp(0, text.length),
          );
          if (escaped) value = value.replaceAll('""', '"');
        } else {
          while (i < n) {
            final c = text.codeUnitAt(i);
            if (c == _delimiterCode || c == 10 || c == 13) break;
            i++;
          }
          value = text.substring(start, i);
        }
        row.add(value);
        if (i >= n) {
          eof = true;
        } else {
          final c = text.codeUnitAt(i++);
          if (c == 10 || c == 13) {
            eol = true;
            if (c == 13 && i < n && text.codeUnitAt(i) == 10) i++;
          }
        }
      }
      final value = convert(row, index++);
      if (value != null) result.add(value);
    }
    return result;
  }

  /// Formats records with a header and LF separators, dsv.js:130.
  String format(Iterable<Map<String, Object?>> rows, [List<String>? columns]) {
    final data = rows.toList();
    final names = columns ?? _inferColumns(data);
    final buffer = StringBuffer(formatRow(names));
    for (final row in data) {
      buffer.write('\n');
      _writeRow(buffer, names.map((name) => row[name]));
    }
    return buffer.toString();
  }

  /// Formats records without a header, dsv.js:135.
  String formatBody(
    Iterable<Map<String, Object?>> rows, [
    List<String>? columns,
  ]) {
    final data = rows.toList();
    final names = columns ?? _inferColumns(data);
    return formatRows(data.map((row) => names.map((name) => row[name])));
  }

  /// Formats arrays of cells, dsv.js:140.
  String formatRows(Iterable<Iterable<Object?>> rows) {
    final buffer = StringBuffer();
    var first = true;
    for (final row in rows) {
      if (!first) buffer.write('\n');
      first = false;
      _writeRow(buffer, row);
    }
    return buffer.toString();
  }

  void _writeRow(StringBuffer buffer, Iterable<Object?> row) {
    var first = true;
    for (final value in row) {
      if (!first) buffer.write(delimiter);
      first = false;
      buffer.write(formatValue(value));
    }
  }

  /// Formats one array of cells, dsv.js:144.
  String formatRow(Iterable<Object?> row) =>
      row.map(formatValue).join(delimiter);

  /// Formats and quotes a cell, dsv.js:148. Null is an empty field.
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
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (c == 34 || c == _delimiterCode || c == 10 || c == 13) {
        return '"${text.replaceAll('"', '""')}"';
      }
    }
    return text;
  }
}

String _numberText(double value) {
  if (value == 0) return '0';
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}
