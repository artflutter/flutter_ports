// Ported from d3-fetch v3.0.1 src/dsv.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-typed-api, typed DsvParsedTable and *As<T>.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, cached DsvFormat and UTF-8.

import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:flutter_d3_fetch_port/src/fetch_types.dart';

final DsvFormat _csvFormat = dsvFormat(',');
final DsvFormat _tsvFormat = dsvFormat('\t');

@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
@pragma('dart2js:tryInline')
DsvFormat _formatFor(String delimiter) {
  if (delimiter == ',') return _csvFormat;
  if (delimiter == '\t') return _tsvFormat;
  return dsvFormat(delimiter);
}

/// Fetches and parses a delimiter-separated file at [uri] using [delimiter].
///
/// Validates [delimiter] eagerly (matching upstream `d3.dsv`), throws
/// [FetchStatusException] on non-2xx HTTP status codes, and returns a
/// [DsvParsedTable] of string-valued [DsvRow] maps.
Future<DsvParsedTable<DsvRow>> dsv(
  String delimiter,
  Uri uri, [
  FetchRequestInit? init,
]) {
  final format = _formatFor(delimiter);
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => format.parse(decodeFetchText(bytes!, encoding)));
}

/// Fetches and parses a delimiter-separated file at [uri] using [delimiter],
/// converting each row with [row] and skipping `null` results.
Future<DsvParsedTable<T>> dsvAs<T>(
  String delimiter,
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) {
  final format = _formatFor(delimiter);
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => format.parseAs<T>(decodeFetchText(bytes!, encoding), row));
}

/// Fetches and parses a comma-separated (CSV) file at [uri].
Future<DsvParsedTable<DsvRow>> csv(Uri uri, [FetchRequestInit? init]) {
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => _csvFormat.parse(decodeFetchText(bytes!, encoding)));
}

/// Fetches and parses a CSV file at [uri], converting each row with [row] and
/// skipping `null` results.
Future<DsvParsedTable<T>> csvAs<T>(
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) {
  final encoding = init?.encoding;
  return fetchRawBytes(uri, init).then(
    (bytes) => _csvFormat.parseAs<T>(decodeFetchText(bytes!, encoding), row),
  );
}

/// Fetches and parses a tab-separated (TSV) file at [uri].
Future<DsvParsedTable<DsvRow>> tsv(Uri uri, [FetchRequestInit? init]) {
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => _tsvFormat.parse(decodeFetchText(bytes!, encoding)));
}

/// Fetches and parses a TSV file at [uri], converting each row with [row] and
/// skipping `null` results.
Future<DsvParsedTable<T>> tsvAs<T>(
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) {
  final encoding = init?.encoding;
  return fetchRawBytes(uri, init).then(
    (bytes) => _tsvFormat.parseAs<T>(decodeFetchText(bytes!, encoding), row),
  );
}
