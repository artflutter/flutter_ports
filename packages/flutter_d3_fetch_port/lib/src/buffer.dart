// Ported from d3-fetch v3.0.1 src/buffer.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-typed-api, returns Uint8List + bytes alias.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, zero-copy Uint8List extraction.

import 'dart:typed_data';

import 'package:flutter_d3_fetch_port/src/fetch_types.dart';

/// Fetches the binary file at [uri] as a [Uint8List].
///
/// Throws [FetchStatusException] on non-2xx HTTP status codes. Returns an empty
/// [Uint8List] on HTTP `204 No Content` or `205 Reset Content`.
Future<Uint8List> buffer(Uri uri, [FetchRequestInit? init]) =>
    fetchRawBytes(uri, init).then((data) => data!);

/// Alias for [buffer], returning the fetched binary payload as a [Uint8List].
Future<Uint8List> bytes(Uri uri, [FetchRequestInit? init]) =>
    fetchRawBytes(uri, init).then((data) => data!);
