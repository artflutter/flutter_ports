// Ported from d3-fetch v3.0.1 src/image.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-image-flutter, Flutter ui.Image decoding.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_d3_fetch_port/src/buffer.dart';
import 'package:flutter_d3_fetch_port/src/fetch_types.dart';
import 'package:http/http.dart' as http;

/// Typed image fetch and decoding options for [image] and [imageFromUrl].
final class const FetchImageInit({
  /// Optional HTTP request configuration (headers, method, client).
  final FetchRequestInit? request,

  /// Optional target width in physical pixels for decoding resize.
  final int? targetWidth,

  /// Optional target height in physical pixels for decoding resize.
  final int? targetHeight,

  /// Whether decoding may upscale smaller images to
  /// [targetWidth]/[targetHeight].
  final bool allowUpscaling = true,
}) {
  /// Creates image fetch and decode options.
  this;

  /// Convenience constructor forwarding HTTP parameters directly.
  new http({
    String method = 'GET',
    Map<String, String> headers = const {},
    FetchBody? body,
    http.Client? client,
    int? targetWidth,
    int? targetHeight,
    bool allowUpscaling = true,
  }) : this(
         request: FetchRequestInit(
           method: method,
           headers: headers,
           body: body,
           client: client,
         ),
         targetWidth: targetWidth,
         targetHeight: targetHeight,
         allowUpscaling: allowUpscaling,
       );
}

/// Decodes raw encoded image [bytes] (PNG, JPEG, WebP, GIF, BMP) into a native
/// Flutter [ui.Image], releasing the underlying codec automatically.
Future<ui.Image> decodeImageBytes(
  Uint8List bytes, {
  int? targetWidth,
  int? targetHeight,
  bool allowUpscaling = true,
}) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: targetWidth,
    targetHeight: targetHeight,
    allowUpscaling: allowUpscaling,
  );
  try {
    final frame = await codec.getNextFrame();
    return frame.image;
  } finally {
    codec.dispose();
  }
}

/// Fetches the image at [uri] over HTTP and decodes it into a native Flutter
/// [ui.Image].
///
/// Throws [FetchStatusException] on non-2xx HTTP status codes. The caller owns
/// the returned [ui.Image] and should call `dispose()` when finished with it.
Future<ui.Image> image(Uri uri, [FetchImageInit? init]) async {
  final data = await buffer(uri, init?.request);
  return await decodeImageBytes(
    data,
    targetWidth: init?.targetWidth,
    targetHeight: init?.targetHeight,
    allowUpscaling: init?.allowUpscaling ?? true,
  );
}

/// Convenience overload of [image] accepting a URL [String].
Future<ui.Image> imageFromUrl(String url, [FetchImageInit? init]) =>
    image(Uri.parse(url), init);
