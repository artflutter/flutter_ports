// Original code, not ported from d3-fetch: the pure-Dart public library.

/// A fully statically typed, 100% pure-Dart port of `d3-fetch` 3.0.1
/// (D3 ADR 0036).
///
/// Imports zero Flutter or `dart:ui` libraries and compiles cleanly on Dart VM,
/// AOT, dart2js, and dart2wasm. For Flutter `ui.Image` decoding and
/// `AssetBundle` loaders, import
/// `package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart`.
library;

export 'package:flutter_d3_dsv_port/d3_dsv.dart'
    show DsvFormat, DsvParsedTable, DsvRow;
export 'package:flutter_d3_fetch_port/src/fetch_types.dart'
    show
        D3Blob,
        DsvRowConverter,
        FetchBody,
        FetchBytesBody,
        FetchFieldsBody,
        FetchRequestInit,
        FetchStatusException,
        FetchTextBody;
export 'package:flutter_d3_fetch_port/src/index.dart';
export 'package:flutter_d3_fetch_port/src/upstream.dart';
export 'package:xml/xml.dart' show XmlDocument;
