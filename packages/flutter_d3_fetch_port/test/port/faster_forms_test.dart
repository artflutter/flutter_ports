// Original code, not ported from d3-fetch: baseline vs optimized twin tests.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'baseline_fetch.dart';

void main() {
  test('optimized APIs match frozen baseline across all endpoints', () async {
    final binary = Uint8List.fromList(List<int>.generate(256, (i) => i));
    final client = MockClient((request) async {
      return switch (request.url.path) {
        '/text' => http.Response.bytes(
          utf8.encode('Hello · Γειά · こんにちは\nLine 2'),
          200,
        ),
        '/bom' => http.Response.bytes(
          Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('{"a":[1,2]}')]),
          200,
        ),
        '/bin' => http.Response.bytes(
          binary,
          200,
          headers: const {'Content-Type': 'application/octet-stream'},
        ),
        '/json' => http.Response.bytes(
          utf8.encode('{"users":[{"id":1,"ok":true},{"id":2,"ok":false}]}'),
          200,
          headers: const {'content-type': 'application/json'},
        ),
        '/csv' => http.Response('a,b,c\n1,2,"3,4"\n5,6,7\n', 200),
        '/tsv' => http.Response('x\ty\n10\t20\n30\t40\n', 200),
        '/dsv' => http.Response('p;q\nfoo;bar\nbaz;qux\n', 200),
        '/xml' => http.Response('<root><item k="v">42</item></root>', 200),
        '/204' => http.Response('', 204),
        '/205' => http.Response('', 205),
        '/404' => http.Response('nope', 404, reasonPhrase: 'Not Found'),
        _ => http.Response('err', 500, reasonPhrase: 'Internal Server Error'),
      };
    });
    final init = FetchRequestInit(client: client);
    addTearDown(client.close);

    expect(
      await text(Uri.parse('https://t.test/text'), init),
      await baselineText(Uri.parse('https://t.test/text'), init),
    );
    expect(
      await text(Uri.parse('https://t.test/204'), init),
      await baselineText(Uri.parse('https://t.test/204'), init),
    );
    expect(
      await buffer(Uri.parse('https://t.test/bin'), init),
      await baselineBuffer(Uri.parse('https://t.test/bin'), init),
    );
    expect(
      await buffer(Uri.parse('https://t.test/205'), init),
      await baselineBuffer(Uri.parse('https://t.test/205'), init),
    );

    final optBlob = await blob(Uri.parse('https://t.test/bin'), init);
    final baseBlob = await baselineBlob(Uri.parse('https://t.test/bin'), init);
    expect(optBlob.bytes, baseBlob.bytes);
    expect(optBlob.contentType, baseBlob.contentType);

    expect(
      await json(Uri.parse('https://t.test/json'), init),
      await baselineJson(Uri.parse('https://t.test/json'), init),
    );
    expect(
      await json(Uri.parse('https://t.test/bom'), init),
      await baselineJson(Uri.parse('https://t.test/bom'), init),
    );
    expect(
      await json(Uri.parse('https://t.test/204'), init),
      await baselineJson(Uri.parse('https://t.test/204'), init),
    );
    expect(
      await json(Uri.parse('https://t.test/205'), init),
      await baselineJson(Uri.parse('https://t.test/205'), init),
    );

    int decodeLen(Object? v) =>
        ((v! as Map<String, Object?>)['users']! as List<Object?>).length;
    expect(
      await jsonAs(Uri.parse('https://t.test/json'), decodeLen, init),
      await baselineJsonAs(Uri.parse('https://t.test/json'), decodeLen, init),
    );

    final optCsv = await csv(Uri.parse('https://t.test/csv'), init);
    final baseCsv = await baselineCsv(Uri.parse('https://t.test/csv'), init);
    expect(optCsv.columns, baseCsv.columns);
    expect(optCsv, baseCsv);

    final optCsvAs = await csvAs<String>(
      Uri.parse('https://t.test/csv'),
      (r, i, _) => '$i:${r['a']}-${r['c']}',
      init,
    );
    final baseCsvAs = await baselineCsvAs<String>(
      Uri.parse('https://t.test/csv'),
      (r, i, _) => '$i:${r['a']}-${r['c']}',
      init,
    );
    expect(optCsvAs, baseCsvAs);

    final optTsv = await tsv(Uri.parse('https://t.test/tsv'), init);
    final baseTsv = await baselineTsv(Uri.parse('https://t.test/tsv'), init);
    expect(optTsv.columns, baseTsv.columns);
    expect(optTsv, baseTsv);

    final optDsv = await dsv(';', Uri.parse('https://t.test/dsv'), init);
    final baseDsv = await baselineDsv(
      ';',
      Uri.parse('https://t.test/dsv'),
      init,
    );
    expect(optDsv.columns, baseDsv.columns);
    expect(optDsv, baseDsv);

    expect(
      (await xml(Uri.parse('https://t.test/xml'), init)).toXmlString(),
      (await baselineXml(Uri.parse('https://t.test/xml'), init)).toXmlString(),
    );
    expect(
      (await html(Uri.parse('https://t.test/xml'), init)).toXmlString(),
      (await baselineHtml(Uri.parse('https://t.test/xml'), init)).toXmlString(),
    );
    expect(
      (await svg(Uri.parse('https://t.test/xml'), init)).toXmlString(),
      (await baselineSvg(Uri.parse('https://t.test/xml'), init)).toXmlString(),
    );

    for (final path in const ['/404', '/500']) {
      FetchStatusException? optErr;
      FetchStatusException? baseErr;
      try {
        await json(Uri.parse('https://t.test$path'), init);
      } on FetchStatusException catch (e) {
        optErr = e;
      }
      try {
        await baselineJson(Uri.parse('https://t.test$path'), init);
      } on FetchStatusException catch (e) {
        baseErr = e;
      }
      expect(optErr, isNotNull);
      expect(baseErr, isNotNull);
      expect(optErr!.statusCode, baseErr!.statusCode);
      expect(optErr.reasonPhrase, baseErr.reasonPhrase);
      expect(optErr.message, baseErr.message);
    }
  });
}
