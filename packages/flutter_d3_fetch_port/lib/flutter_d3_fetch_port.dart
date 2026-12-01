// Original code, not ported from d3-fetch: the Flutter public library.

/// A native Dart and Flutter port of `d3-fetch` 3.0.1 (D3 ADR 0036).
///
/// Re-exports the 100% pure-Dart library (`d3_fetch.dart`) together with
/// Flutter integration: native `ui.Image` decoding (`image`, `imageFromUrl`,
/// `FetchImageInit`) and typed `AssetBundle` loader helpers
/// (`D3AssetBundleFetch`, `assetCsv`, `assetJson`, `assetImage`, etc.).
library;

export 'package:flutter_d3_fetch_port/d3_fetch.dart';
export 'package:flutter_d3_fetch_port/src/image.dart'
    show FetchImageInit, decodeImageBytes, image, imageFromUrl;
export 'package:flutter_d3_fetch_port/src/ui/asset_bundle_fetch.dart';
