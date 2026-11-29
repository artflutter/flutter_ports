// Ported from d3-dsv v3.0.1 src/csv.js (ISC, Mike Bostock).

part of 'index.dart';

final DsvFormat _csv = dsvFormat(',');

/// csvParse: the CSV form of [DsvFormat.parse].
DsvParsedTable<DsvRow> csvParse(String text) => _csv.parse(text);

/// csvParseAs: the CSV form of [DsvFormat.parseAs].
DsvParsedTable<T> csvParseAs<T>(
  String text,
  T? Function(DsvRow row, int index, List<String> columns) convert,
) => _csv.parseAs<T>(text, convert);

/// csvParseRows: the CSV form of [DsvFormat.parseRows].
List<List<String>> csvParseRows(String text) => _csv.parseRows(text);

/// csvParseRowsAs: the CSV form of [DsvFormat.parseRowsAs].
List<T> csvParseRowsAs<T>(
  String text,
  T? Function(List<String> row, int index) convert,
) => _csv.parseRowsAs<T>(text, convert);

/// csvFormat: the CSV form of [DsvFormat.format].
String csvFormat(
  Iterable<Map<String, Object?>> rows, [
  List<String>? columns,
]) => _csv.format(rows, columns);

/// csvFormatBody: the CSV form of [DsvFormat.formatBody].
String csvFormatBody(
  Iterable<Map<String, Object?>> rows, [
  List<String>? columns,
]) => _csv.formatBody(rows, columns);

/// csvFormatRows: the CSV form of [DsvFormat.formatRows].
String csvFormatRows(Iterable<Iterable<Object?>> rows) => _csv.formatRows(rows);

/// csvFormatRow: the CSV form of [DsvFormat.formatRow].
String csvFormatRow(Iterable<Object?> row) => _csv.formatRow(row);

/// csvFormatValue: the CSV form of [DsvFormat.formatValue].
String csvFormatValue(Object? value) => _csv.formatValue(value);
