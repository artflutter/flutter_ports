// Ported from d3-dsv v3.0.1 src/tsv.js (ISC, Mike Bostock).

part of 'index.dart';

final DsvFormat _tsv = dsvFormat('\t');

/// tsvParse: the TSV form of [DsvFormat.parse].
DsvParsedTable<DsvRow> tsvParse(String text) => _tsv.parse(text);

/// tsvParseAs: the TSV form of [DsvFormat.parseAs].
DsvParsedTable<T> tsvParseAs<T>(
  String text,
  T? Function(DsvRow row, int index, List<String> columns) convert,
) => _tsv.parseAs<T>(text, convert);

/// tsvParseRows: the TSV form of [DsvFormat.parseRows].
List<List<String>> tsvParseRows(String text) => _tsv.parseRows(text);

/// tsvParseRowsAs: the TSV form of [DsvFormat.parseRowsAs].
List<T> tsvParseRowsAs<T>(
  String text,
  T? Function(List<String> row, int index) convert,
) => _tsv.parseRowsAs<T>(text, convert);

/// tsvFormat: the TSV form of [DsvFormat.format].
String tsvFormat(
  Iterable<Map<String, Object?>> rows, [
  List<String>? columns,
]) => _tsv.format(rows, columns);

/// tsvFormatBody: the TSV form of [DsvFormat.formatBody].
String tsvFormatBody(
  Iterable<Map<String, Object?>> rows, [
  List<String>? columns,
]) => _tsv.formatBody(rows, columns);

/// tsvFormatRows: the TSV form of [DsvFormat.formatRows].
String tsvFormatRows(Iterable<Iterable<Object?>> rows) => _tsv.formatRows(rows);

/// tsvFormatRow: the TSV form of [DsvFormat.formatRow].
String tsvFormatRow(Iterable<Object?> row) => _tsv.formatRow(row);

/// tsvFormatValue: the TSV form of [DsvFormat.formatValue].
String tsvFormatValue(Object? value) => _tsv.formatValue(value);
