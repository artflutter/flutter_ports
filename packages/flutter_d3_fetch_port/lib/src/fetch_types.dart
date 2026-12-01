// Original code, not ported from d3-fetch: typed HTTP and decoding helpers.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:http/http.dart' as http;

/// Typed row converter matching `DsvFormat.parseAs` in `flutter_d3_dsv_port`.
typedef DsvRowConverter<T> = T? Function(
  DsvRow row,
  int index,
  List<String> columns,
);

/// Shared zero-length byte buffer reused for empty / `204` / `205` responses.
final Uint8List emptyFetchBytes = Uint8List(0);

const bool _isJs = identical(1, 1.0);
const Utf8Decoder _utf8Decoder = Utf8Decoder();
final Converter<List<int>, Object?> _utf8JsonDecoder = _utf8Decoder.fuse(
  const JsonDecoder(),
);

/// Sealed typed HTTP request body for [FetchRequestInit].
///
/// Replaces untyped JS `BodyInit` without `dynamic` or `Object?`.
sealed class const FetchBody() {
  /// Creates a [FetchBody].
  this;

  /// Encodes [text] as the request body (UTF-8 by default).
  const factory text(String text, {Encoding encoding}) = FetchTextBody;

  /// Sends raw [bytes] as the request body.
  const factory bytes(Uint8List bytes) = FetchBytesBody;

  /// Sends URL-encoded form [fields] (`application/x-www-form-urlencoded`).
  const factory fields(Map<String, String> fields) = FetchFieldsBody;
}

/// Text HTTP request body.
final class const FetchTextBody(
  /// Text payload to encode into the request body.
  final String text, {

  /// Character encoding for [text] (defaults to UTF-8).
  final Encoding encoding = utf8,
}) extends FetchBody {
  /// Creates a text request body.
  this;
}

/// Raw binary HTTP request body.
final class const FetchBytesBody(
  /// Raw bytes to send as the request body.
  final Uint8List bytes,
) extends FetchBody {
  /// Creates a binary request body.
  this;
}

/// Form-encoded key-value HTTP request body.
final class const FetchFieldsBody(
  /// Key-value form fields to encode as `application/x-www-form-urlencoded`.
  final Map<String, String> fields,
) extends FetchBody {
  /// Creates a form-fields request body.
  this;
}

/// Statically typed HTTP request options mirroring WHATWG `RequestInit`,
/// extended with an injectable [http.Client].
final class const FetchRequestInit({
  /// HTTP method (defaults to `'GET'`).
  final String method = 'GET',

  /// Optional HTTP request headers.
  final Map<String, String> headers = const {},

  /// Optional typed request body (text, raw bytes, or form fields).
  final FetchBody? body,

  /// Optional [http.Client] for connection pooling or offline mocking.
  ///
  /// When omitted, a transient [http.Client] is created for the request and
  /// closed automatically once the response completes.
  final http.Client? client,

  /// Optional explicit text encoding override.
  ///
  /// When omitted, text and JSON responses decode as UTF-8 (matching the WHATWG
  /// Fetch specification, including leading UTF-8 BOM stripping).
  final Encoding? encoding,
}) {
  /// Creates an immutable HTTP request configuration.
  this;
}

/// Exception thrown when an HTTP response is not OK (`statusCode < 200` or
/// `statusCode >= 300`).
///
/// Mirrors upstream `if (!response.ok) throw new Error(response.status + " " +
/// response.statusText)`.
final class const FetchStatusException(
  /// HTTP status code (for example `404` or `500`).
  final int statusCode,

  /// HTTP reason phrase (for example `'Not Found'`, or `''` if absent).
  final String reasonPhrase,

  /// The requested URI.
  final Uri uri,
) implements Exception {
  /// Creates a [FetchStatusException] for a non-2xx HTTP response.
  this;

  /// Upstream-compatible status message (`'$statusCode $reasonPhrase'`).
  String get message => '$statusCode $reasonPhrase';

  @override
  String toString() => 'FetchStatusException: $statusCode $reasonPhrase ($uri)';
}

/// Typed binary payload paired with its MIME content type, replacing browser
/// `Blob`.
final class D3Blob(
  /// Raw bytes of the response body.
  final Uint8List bytes,

  /// MIME type from the `Content-Type` header (or `''` when absent).
  final String contentType,
) {
  /// Creates a [D3Blob] wrapping [bytes] and [contentType].
  this;

  /// Byte length of [bytes] (mirrors browser `Blob.size`).
  int get size => bytes.length;

  /// MIME type alias for [contentType] (mirrors browser `Blob.type`).
  String get type => contentType;

  /// Decodes [bytes] as text (UTF-8 by default; mirrors `Blob.text()`).
  String text({Encoding encoding = utf8}) {
    if (bytes.isEmpty) return '';
    if (identical(encoding, utf8)) {
      return _utf8Decoder.convert(bytes, utf8BomOffset(bytes));
    }
    return encoding.decode(bytes);
  }

  /// Returns a sub-blob over `[start, end)` using a zero-copy view of [bytes]
  /// (mirrors `Blob.slice()`).
  D3Blob slice([int start = 0, int? end, String? contentType]) {
    final len = bytes.length;
    final s = start < 0 ? (len + start).clamp(0, len) : start.clamp(0, len);
    final e = end == null
        ? len
        : (end < 0 ? (len + end).clamp(0, len) : end.clamp(0, len));
    final clampedEnd = e < s ? s : e;
    return D3Blob(
      Uint8List.sublistView(bytes, s, clampedEnd),
      contentType ?? this.contentType,
    );
  }
}

/// Returns `3` when [bytes] begins with a UTF-8 BOM (`0xEF 0xBB 0xBF`), else
/// `0`, avoiding view-type polymorphism in AOT/Wasm UTF-8 decode loops.
@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
@pragma('dart2js:tryInline')
int utf8BomOffset(Uint8List bytes) =>
    (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF)
    ? 3
    : 0;

/// Decodes response bytes to a [String] in a single pass, bypassing
/// `package:http`'s `MediaType.parse` overhead and defaulting to UTF-8.
@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
@pragma('dart2js:tryInline')
String decodeFetchText(Uint8List bytes, Encoding? encoding) {
  if (bytes.isEmpty) return '';
  if (encoding != null) return encoding.decode(bytes);
  return _utf8Decoder.convert(bytes, utf8BomOffset(bytes));
}

/// Decodes JSON directly from UTF-8 bytes: fused `utf8.fuse(json)` on AOT/Wasm
/// (single pass, zero intermediate String) and native `TextDecoder` +
/// `JSON.parse` on dart2js.
@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
@pragma('dart2js:tryInline')
Object? decodeFetchJson(Uint8List bytes, Encoding? encoding) {
  if (encoding != null) return jsonDecode(encoding.decode(bytes));
  final start = utf8BomOffset(bytes);
  if (_isJs) {
    return jsonDecode(_utf8Decoder.convert(bytes, start));
  }
  return start == 0
      ? _utf8JsonDecoder.convert(bytes)
      : _utf8JsonDecoder.convert(bytes.sublist(3));
}

/// Extracts and trims the `Content-Type` header with an O(1) lowercase fast
/// path and case-insensitive fallback.
@pragma('vm:prefer-inline')
@pragma('wasm:prefer-inline')
@pragma('dart2js:tryInline')
String extractContentType(Map<String, String> headers) {
  final direct = headers['content-type'];
  if (direct != null) return direct.trim();
  if (headers.isEmpty) return '';
  for (final entry in headers.entries) {
    if (entry.key.length == 12 && entry.key.toLowerCase() == 'content-type') {
      return entry.value.trim();
    }
  }
  return '';
}

/// Collects a [http.ByteStream] into a [Uint8List] with zero copying on
/// single-chunk responses.
Future<Uint8List> readStreamZeroCopy(http.ByteStream stream) {
  final completer = Completer<Uint8List>();
  Uint8List? single;
  BytesBuilder? builder;
  stream.listen(
    (chunk) {
      if (chunk.isEmpty) return;
      if (builder != null) {
        builder!.add(chunk);
      } else if (single == null) {
        single = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
      } else {
        builder = BytesBuilder(copy: false)
          ..add(single!)
          ..add(chunk);
        single = null;
      }
    },
    onError: completer.completeError,
    onDone: () {
      if (builder != null) {
        completer.complete(builder!.takeBytes());
      } else {
        completer.complete(single ?? emptyFetchBytes);
      }
    },
    cancelOnError: true,
  );
  return completer.future;
}

http.Request _buildRequest(Uri uri, FetchRequestInit? init) {
  final request = http.Request(init?.method ?? 'GET', uri);
  final headers = init?.headers;
  if (headers != null && headers.isNotEmpty) {
    request.headers.addAll(headers);
  }
  final body = init?.body;
  switch (body) {
    case null:
      break;
    case FetchTextBody(:final text, :final encoding):
      request
        ..encoding = encoding
        ..body = text;
    case FetchBytesBody(:final bytes):
      request.bodyBytes = bytes;
    case FetchFieldsBody(:final fields):
      request.bodyFields = fields;
  }
  return request;
}

/// Sends an HTTP request and returns its raw [Uint8List] payload, throwing
/// [FetchStatusException] on non-2xx responses and returning `null` for
/// `204`/`205` when [nullOnNoContent] is true.
Future<Uint8List?> fetchRawBytes(
  Uri uri,
  FetchRequestInit? init, {
  bool nullOnNoContent = false,
}) {
  final owned = init?.client == null;
  final client = init?.client ?? http.Client();
  final request = _buildRequest(uri, init);

  final future = client.send(request).then((streamed) {
    final status = streamed.statusCode;
    if (status < 200 || status >= 300) {
      return streamed.stream.drain<void>().then<Uint8List?>(
        (_) => throw FetchStatusException(
          status,
          streamed.reasonPhrase ?? '',
          uri,
        ),
      );
    }
    if (status == 204 || status == 205) {
      return streamed.stream.drain<void>().then<Uint8List?>(
        (_) => nullOnNoContent ? null : emptyFetchBytes,
      );
    }
    return readStreamZeroCopy(streamed.stream);
  });

  return owned ? future.whenComplete(client.close) : future;
}

/// Sends an HTTP request and returns a [D3Blob] with zero-copy bytes and
/// extracted `Content-Type`.
Future<D3Blob> fetchRawBlob(Uri uri, FetchRequestInit? init) {
  final owned = init?.client == null;
  final client = init?.client ?? http.Client();
  final request = _buildRequest(uri, init);

  final future = client.send(request).then((streamed) {
    final status = streamed.statusCode;
    if (status < 200 || status >= 300) {
      return streamed.stream.drain<void>().then<D3Blob>(
        (_) => throw FetchStatusException(
          status,
          streamed.reasonPhrase ?? '',
          uri,
        ),
      );
    }
    final contentType = extractContentType(streamed.headers);
    if (status == 204 || status == 205) {
      return streamed.stream.drain<void>().then<D3Blob>(
        (_) => D3Blob(emptyFetchBytes, contentType),
      );
    }
    return readStreamZeroCopy(streamed.stream)
        .then((bytes) => D3Blob(bytes, contentType));
  });

  return owned ? future.whenComplete(client.close) : future;
}
