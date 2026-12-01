// Original code, not ported from d3-fetch: Flutter AssetBundle typed loaders.

import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:flutter_d3_fetch_port/src/fetch_types.dart';
import 'package:flutter_d3_fetch_port/src/image.dart';
import 'package:xml/xml.dart';

final DsvFormat _assetCsvFormat = dsvFormat(',');
final DsvFormat _assetTsvFormat = dsvFormat('\t');

Uint8List _byteDataToUint8List(ByteData data) =>
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

/// Typed D3 data loaders operating directly on a Flutter [AssetBundle].
extension D3AssetBundleFetch on AssetBundle {
  /// Loads the asset at [key] as raw bytes without copying the underlying
  /// [ByteData] buffer.
  Future<Uint8List> fetchBuffer(String key) =>
      load(key).then(_byteDataToUint8List);

  /// Alias for [fetchBuffer].
  Future<Uint8List> fetchBytes(String key) => fetchBuffer(key);

  /// Loads the asset at [key] as a [D3Blob] with optional [contentType].
  Future<D3Blob> fetchBlob(String key, {String contentType = ''}) =>
      fetchBuffer(key).then((bytes) => D3Blob(bytes, contentType));

  /// Loads the asset at [key] as decoded text (UTF-8 by default).
  Future<String> fetchText(String key, {Encoding? encoding}) =>
      fetchBuffer(key).then((bytes) => decodeFetchText(bytes, encoding));

  /// Loads and decodes the JSON asset at [key].
  Future<Object?> fetchJson(String key, {Encoding? encoding}) =>
      fetchBuffer(key).then((bytes) => decodeFetchJson(bytes, encoding));

  /// Loads, decodes, and converts the JSON asset at [key] with [decode].
  Future<T> fetchJsonAs<T>(
    String key,
    T Function(Object? value) decode, {
    Encoding? encoding,
  }) => fetchJson(key, encoding: encoding).then(decode);

  /// Loads and parses a delimiter-separated asset at [key].
  Future<DsvParsedTable<DsvRow>> fetchDsv(
    String delimiter,
    String key, {
    Encoding? encoding,
  }) {
    final format = delimiter == ','
        ? _assetCsvFormat
        : (delimiter == '\t' ? _assetTsvFormat : dsvFormat(delimiter));
    return fetchText(key, encoding: encoding).then(format.parse);
  }

  /// Loads, parses, and converts a delimiter-separated asset at [key].
  Future<DsvParsedTable<T>> fetchDsvAs<T>(
    String delimiter,
    String key,
    DsvRowConverter<T> row, {
    Encoding? encoding,
  }) {
    final format = delimiter == ','
        ? _assetCsvFormat
        : (delimiter == '\t' ? _assetTsvFormat : dsvFormat(delimiter));
    return fetchText(
      key,
      encoding: encoding,
    ).then((source) => format.parseAs<T>(source, row));
  }

  /// Loads and parses a CSV asset at [key].
  Future<DsvParsedTable<DsvRow>> fetchCsv(String key, {Encoding? encoding}) =>
      fetchText(key, encoding: encoding).then(_assetCsvFormat.parse);

  /// Loads, parses, and converts a CSV asset at [key].
  Future<DsvParsedTable<T>> fetchCsvAs<T>(
    String key,
    DsvRowConverter<T> row, {
    Encoding? encoding,
  }) => fetchText(
    key,
    encoding: encoding,
  ).then((source) => _assetCsvFormat.parseAs<T>(source, row));

  /// Loads and parses a TSV asset at [key].
  Future<DsvParsedTable<DsvRow>> fetchTsv(String key, {Encoding? encoding}) =>
      fetchText(key, encoding: encoding).then(_assetTsvFormat.parse);

  /// Loads, parses, and converts a TSV asset at [key].
  Future<DsvParsedTable<T>> fetchTsvAs<T>(
    String key,
    DsvRowConverter<T> row, {
    Encoding? encoding,
  }) => fetchText(
    key,
    encoding: encoding,
  ).then((source) => _assetTsvFormat.parseAs<T>(source, row));

  /// Loads and parses an XML asset at [key] into an [XmlDocument].
  Future<XmlDocument> fetchXml(String key, {Encoding? encoding}) =>
      fetchText(key, encoding: encoding).then(XmlDocument.parse);

  /// Loads and parses a well-formed XHTML/HTML asset at [key].
  Future<XmlDocument> fetchHtml(String key, {Encoding? encoding}) =>
      fetchXml(key, encoding: encoding);

  /// Loads and parses an SVG asset at [key] into an [XmlDocument].
  Future<XmlDocument> fetchSvg(String key, {Encoding? encoding}) =>
      fetchXml(key, encoding: encoding);

  /// Loads and decodes an image asset at [key] into a native [ui.Image].
  Future<ui.Image> fetchImage(
    String key, {
    int? targetWidth,
    int? targetHeight,
    bool allowUpscaling = true,
  }) => fetchBuffer(key).then(
    (bytes) => decodeImageBytes(
      bytes,
      targetWidth: targetWidth,
      targetHeight: targetHeight,
      allowUpscaling: allowUpscaling,
    ),
  );
}

/// Loads the bundled asset [key] as raw [Uint8List] bytes.
Future<Uint8List> assetBuffer(String key, {AssetBundle? bundle}) =>
    (bundle ?? rootBundle).fetchBuffer(key);

/// Alias for [assetBuffer].
Future<Uint8List> assetBytes(String key, {AssetBundle? bundle}) =>
    (bundle ?? rootBundle).fetchBytes(key);

/// Loads the bundled asset [key] as a typed [D3Blob].
Future<D3Blob> assetBlob(
  String key, {
  String contentType = '',
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchBlob(key, contentType: contentType);

/// Loads the bundled asset [key] as UTF-8 (or [encoding]) text.
Future<String> assetText(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchText(key, encoding: encoding);

/// Loads and decodes the bundled JSON asset [key].
Future<Object?> assetJson(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchJson(key, encoding: encoding);

/// Loads, decodes, and converts the bundled JSON asset [key] with [decode].
Future<T> assetJsonAs<T>(
  String key,
  T Function(Object? value) decode, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchJsonAs<T>(key, decode, encoding: encoding);

/// Loads and parses the bundled delimiter-separated asset [key].
Future<DsvParsedTable<DsvRow>> assetDsv(
  String delimiter,
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchDsv(delimiter, key, encoding: encoding);

/// Loads, parses, and converts the bundled delimiter-separated asset [key].
Future<DsvParsedTable<T>> assetDsvAs<T>(
  String delimiter,
  String key,
  DsvRowConverter<T> row, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchDsvAs<T>(
  delimiter,
  key,
  row,
  encoding: encoding,
);

/// Loads and parses the bundled CSV asset [key].
Future<DsvParsedTable<DsvRow>> assetCsv(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchCsv(key, encoding: encoding);

/// Loads, parses, and converts the bundled CSV asset [key].
Future<DsvParsedTable<T>> assetCsvAs<T>(
  String key,
  DsvRowConverter<T> row, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchCsvAs<T>(key, row, encoding: encoding);

/// Loads and parses the bundled TSV asset [key].
Future<DsvParsedTable<DsvRow>> assetTsv(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchTsv(key, encoding: encoding);

/// Loads, parses, and converts the bundled TSV asset [key].
Future<DsvParsedTable<T>> assetTsvAs<T>(
  String key,
  DsvRowConverter<T> row, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchTsvAs<T>(key, row, encoding: encoding);

/// Loads and parses the bundled XML asset [key].
Future<XmlDocument> assetXml(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchXml(key, encoding: encoding);

/// Loads and parses the bundled XHTML/HTML asset [key].
Future<XmlDocument> assetHtml(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchHtml(key, encoding: encoding);

/// Loads and parses the bundled SVG asset [key].
Future<XmlDocument> assetSvg(
  String key, {
  Encoding? encoding,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchSvg(key, encoding: encoding);

/// Loads and decodes the bundled image asset [key] into a Flutter [ui.Image].
Future<ui.Image> assetImage(
  String key, {
  int? targetWidth,
  int? targetHeight,
  bool allowUpscaling = true,
  AssetBundle? bundle,
}) => (bundle ?? rootBundle).fetchImage(
  key,
  targetWidth: targetWidth,
  targetHeight: targetHeight,
  allowUpscaling: allowUpscaling,
);
