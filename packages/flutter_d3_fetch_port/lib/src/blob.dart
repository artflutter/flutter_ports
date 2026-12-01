// Ported from d3-fetch v3.0.1 src/blob.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-typed-api, returns typed D3Blob.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, zero-copy Uint8List extraction.

import 'package:flutter_d3_fetch_port/src/fetch_types.dart';

/// Fetches the binary file at [uri] as a typed [D3Blob] carrying its raw
/// [D3Blob.bytes] and `Content-Type` header.
///
/// Throws [FetchStatusException] on non-2xx HTTP status codes.
Future<D3Blob> blob(Uri uri, [FetchRequestInit? init]) =>
    fetchRawBlob(uri, init);
