// Ported from d3-fetch v3.0.1 src/index.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-image-flutter, image() lives in the Flutter
// barrel (flutter_d3_fetch_port.dart) so d3_fetch.dart stays 100% pure Dart.

export 'package:flutter_d3_fetch_port/src/blob.dart' show blob;
export 'package:flutter_d3_fetch_port/src/buffer.dart' show buffer, bytes;
export 'package:flutter_d3_fetch_port/src/dsv.dart'
    show csv, csvAs, dsv, dsvAs, tsv, tsvAs;
export 'package:flutter_d3_fetch_port/src/json.dart' show json, jsonAs;
export 'package:flutter_d3_fetch_port/src/text.dart' show text;
export 'package:flutter_d3_fetch_port/src/xml.dart' show html, svg, xml;
