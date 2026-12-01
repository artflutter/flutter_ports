// Ported from d3-fetch v3.0.1 src/xml.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): adapt-fetch-xml-parser, pure-Dart package:xml parser.
// DIVERGES(d3-fetch): adapt-fetch-fast-forms, single-pass UTF-8 decoding.

import 'package:flutter_d3_fetch_port/src/fetch_types.dart';
import 'package:xml/xml.dart';

Future<XmlDocument> _fetchXml(Uri uri, FetchRequestInit? init) {
  final encoding = init?.encoding;
  return fetchRawBytes(
    uri,
    init,
  ).then((bytes) => XmlDocument.parse(decodeFetchText(bytes!, encoding)));
}

/// Fetches the file at [uri] as UTF-8 text and parses it as XML into an
/// [XmlDocument].
Future<XmlDocument> xml(Uri uri, [FetchRequestInit? init]) =>
    _fetchXml(uri, init);

/// Fetches the file at [uri] as UTF-8 text and parses it as well-formed
/// XHTML/HTML into an [XmlDocument].
///
/// Uses `package:xml`'s strict XML parser; for permissive HTML5 tag-soup
/// recovery, fetch with `text()` and parse with an HTML5 parser.
Future<XmlDocument> html(Uri uri, [FetchRequestInit? init]) =>
    _fetchXml(uri, init);

/// Fetches the file at [uri] as UTF-8 text and parses it as SVG into an
/// [XmlDocument].
Future<XmlDocument> svg(Uri uri, [FetchRequestInit? init]) =>
    _fetchXml(uri, init);
