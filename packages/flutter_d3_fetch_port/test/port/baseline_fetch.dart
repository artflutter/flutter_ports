// Original code, not ported from d3-fetch: frozen literal baseline port.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;

Future<http.Response> _baselineSend(Uri uri, FetchRequestInit? init) async {
  final owned = init?.client == null;
  final client = init?.client ?? http.Client();
  try {
    final request = http.Request(init?.method ?? 'GET', uri);
    if (init != null && init.headers.isNotEmpty) {
      request.headers.addAll(init.headers);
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
    final streamed = await client.send(request);
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FetchStatusException(
        response.statusCode,
        response.reasonPhrase ?? '',
        uri,
      );
    }
    return response;
  } finally {
    if (owned) client.close();
  }
}

Uint8List _stripBomCopy(Uint8List data) {
  if (data.length >= 3 &&
      data[0] == 0xEF &&
      data[1] == 0xBB &&
      data[2] == 0xBF) {
    return Uint8List.fromList(data.sublist(3));
  }
  return Uint8List.fromList(data);
}

/// Baseline text fetcher using `http.Response.fromStream` + defensive copy.
Future<String> baselineText(Uri uri, [FetchRequestInit? init]) async {
  final response = await _baselineSend(uri, init);
  if (response.statusCode == 204 || response.statusCode == 205) return '';
  final encoding = init?.encoding;
  if (encoding != null) return encoding.decode(response.bodyBytes);
  return utf8.decode(_stripBomCopy(response.bodyBytes));
}

/// Baseline buffer fetcher copying `response.bodyBytes`.
Future<Uint8List> baselineBuffer(Uri uri, [FetchRequestInit? init]) async {
  final response = await _baselineSend(uri, init);
  if (response.statusCode == 204 || response.statusCode == 205) {
    return Uint8List(0);
  }
  return Uint8List.fromList(response.bodyBytes);
}

/// Baseline blob fetcher scanning headers and copying `response.bodyBytes`.
Future<D3Blob> baselineBlob(Uri uri, [FetchRequestInit? init]) async {
  final response = await _baselineSend(uri, init);
  var contentType = '';
  for (final entry in response.headers.entries) {
    if (entry.key.toLowerCase() == 'content-type') {
      contentType = entry.value.trim();
      break;
    }
  }
  if (response.statusCode == 204 || response.statusCode == 205) {
    return D3Blob(Uint8List(0), contentType);
  }
  return D3Blob(Uint8List.fromList(response.bodyBytes), contentType);
}

/// Baseline JSON fetcher using two-pass `utf8.decode` -> `jsonDecode`.
Future<Object?> baselineJson(Uri uri, [FetchRequestInit? init]) async {
  final response = await _baselineSend(uri, init);
  if (response.statusCode == 204 || response.statusCode == 205) return null;
  final encoding = init?.encoding;
  final source = encoding != null
      ? encoding.decode(response.bodyBytes)
      : utf8.decode(_stripBomCopy(response.bodyBytes));
  return jsonDecode(source);
}

/// Baseline typed JSON fetcher.
Future<T?> baselineJsonAs<T>(
  Uri uri,
  T Function(Object? value) decode, [
  FetchRequestInit? init,
]) async {
  final value = await baselineJson(uri, init);
  if (value == null) return null;
  return decode(value);
}

/// Baseline DSV fetcher allocating a fresh `dsvFormat(delimiter)` every call.
Future<DsvParsedTable<DsvRow>> baselineDsv(
  String delimiter,
  Uri uri, [
  FetchRequestInit? init,
]) async {
  final format = dsvFormat(delimiter);
  final source = await baselineText(uri, init);
  return format.parse(source);
}

/// Baseline typed DSV fetcher.
Future<DsvParsedTable<T>> baselineDsvAs<T>(
  String delimiter,
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) async {
  final format = dsvFormat(delimiter);
  final source = await baselineText(uri, init);
  return format.parseAs<T>(source, row);
}

/// Baseline CSV fetcher.
Future<DsvParsedTable<DsvRow>> baselineCsv(Uri uri, [FetchRequestInit? init]) =>
    baselineDsv(',', uri, init);

/// Baseline typed CSV fetcher.
Future<DsvParsedTable<T>> baselineCsvAs<T>(
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) => baselineDsvAs<T>(',', uri, row, init);

/// Baseline TSV fetcher.
Future<DsvParsedTable<DsvRow>> baselineTsv(Uri uri, [FetchRequestInit? init]) =>
    baselineDsv('\t', uri, init);

/// Baseline typed TSV fetcher.
Future<DsvParsedTable<T>> baselineTsvAs<T>(
  Uri uri,
  DsvRowConverter<T> row, [
  FetchRequestInit? init,
]) => baselineDsvAs<T>('\t', uri, row, init);

/// Baseline XML fetcher.
Future<XmlDocument> baselineXml(Uri uri, [FetchRequestInit? init]) async {
  final source = await baselineText(uri, init);
  return XmlDocument.parse(source);
}

/// Baseline HTML fetcher.
Future<XmlDocument> baselineHtml(Uri uri, [FetchRequestInit? init]) =>
    baselineXml(uri, init);

/// Baseline SVG fetcher.
Future<XmlDocument> baselineSvg(Uri uri, [FetchRequestInit? init]) =>
    baselineXml(uri, init);
