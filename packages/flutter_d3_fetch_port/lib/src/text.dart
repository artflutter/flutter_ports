// Ported from d3-fetch v3.0.1 src/text.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-typed-api, typed Uri and FetchRequestInit.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, single-pass UTF-8 decoding.

import 'package:flutter_d3_fetch_port/src/fetch_types.dart';

/// Fetches the text file at [uri] and decodes it as UTF-8 (or
/// [FetchRequestInit.encoding] if specified).
///
/// Throws [FetchStatusException] on non-2xx HTTP status codes. Returns `''` on
/// HTTP `204 No Content` or `205 Reset Content`.
Future<String> text(Uri uri, [FetchRequestInit? init]) {
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => decodeFetchText(bytes!, encoding));
}
