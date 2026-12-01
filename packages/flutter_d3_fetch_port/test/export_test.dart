// Ported from d3-fetch v3.0.1 test/export-test.js (ISC, Mike Bostock).
// DIVERGES(d3-fetch): harness-fetch-mock-client, static Dart export checks.

import 'package:flutter_d3_fetch_port/d3_fetch.dart' as d3;
import 'package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart' as d3_flutter;
import 'package:test/test.dart';

void main() {
  test('fetch methods', () {
    expect(d3.blob, isA<Function>());
    expect(d3.buffer, isA<Function>());
    expect(d3.bytes, isA<Function>());
    expect(d3.csv, isA<Function>());
    expect(d3.csvAs, isA<Function>());
    expect(d3.dsv, isA<Function>());
    expect(d3.dsvAs, isA<Function>());
    expect(d3.html, isA<Function>());
    expect(d3_flutter.image, isA<Function>());
    expect(d3_flutter.imageFromUrl, isA<Function>());
    expect(d3.json, isA<Function>());
    expect(d3.jsonAs, isA<Function>());
    expect(d3.svg, isA<Function>());
    expect(d3.text, isA<Function>());
    expect(d3.tsv, isA<Function>());
    expect(d3.tsvAs, isA<Function>());
    expect(d3.xml, isA<Function>());
  });
}
