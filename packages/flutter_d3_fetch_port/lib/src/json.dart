// Ported from d3-fetch v3.0.1 src/json.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-typed-api, typed jsonAs<T> and 204/205 null.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, fused utf8.fuse(json) decode.

import 'package:flutter_d3_fetch_port/src/fetch_types.dart';

/// Fetches and decodes the JSON file at [uri].
///
/// Returns `null` if the server responds with `204 No Content` or
/// `205 Reset Content` (matching upstream `undefined`). Throws
/// [FetchStatusException] on non-2xx HTTP status codes.
Future<Object?> json(Uri uri, [FetchRequestInit? init]) {
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
    nullOnNoContent: true,
  ).then((bytes) => bytes == null ? null : decodeFetchJson(bytes, encoding));
}

/// Fetches the JSON file at [uri] and converts the decoded value with [decode].
///
/// Returns `null` without calling [decode] if the server responds with
/// `204 No Content` or `205 Reset Content`. Throws [FetchStatusException] on
/// non-2xx HTTP status codes.
Future<T?> jsonAs<T>(
  Uri uri,
  T Function(Object? value) decode, [
  FetchRequestInit? init,
]) {
  final encoding = init?.encoding;
  return fetchRawBytes(uri, init, nullOnNoContent: true).then(
    (bytes) => bytes == null ? null : decode(decodeFetchJson(bytes, encoding)),
  );
}
