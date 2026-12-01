// Original code, not ported from d3-fetch: Node.js reference parity tests.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'reference_data.dart';

Uint8List _withBom(String s) =>
    Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(s)]);

MockClient _referenceClient() => MockClient((request) async {
  return switch (request.url.toString()) {
    'https://example.test/hello.txt' => http.Response.bytes(
      utf8.encode('Hello, 世界! 🌍\nLine 2'),
      200,
      headers: const {'content-type': 'text/plain; charset=utf-8'},
    ),
    'https://example.test/bom.txt' => http.Response.bytes(
      _withBom('BOM stripped text'),
      200,
    ),
    'https://example.test/data.json' => http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'name': 'd3-fetch',
          'version': 3,
          'items': [1, 2, 3],
          'ok': true,
        }),
      ),
      200,
      headers: const {'content-type': 'application/json'},
    ),
    'https://example.test/bom.json' => http.Response.bytes(
      _withBom('{"bom":true,"count":42}'),
      200,
    ),
    'https://example.test/empty-204' => http.Response('', 204),
    'https://example.test/reset-205' => http.Response('', 205),
    'https://example.test/missing' => http.Response(
      'gone',
      404,
      reasonPhrase: 'Not Found',
    ),
    'https://example.test/error' => http.Response(
      'boom',
      500,
      reasonPhrase: 'Internal Server Error',
    ),
    'https://example.test/bin.dat' => http.Response.bytes(
      Uint8List.fromList([0, 1, 2, 127, 128, 255]),
      200,
      headers: const {'content-type': 'application/octet-stream'},
    ),
    'https://example.test/cities.csv' => http.Response(
      'city,pop,region\n'
      'Zurich,434008,EU\n'
      'Tokyo,13960000,APAC\n'
      '"New York, NY",8336817,NA\n',
      200,
      headers: const {'content-type': 'text/csv'},
    ),
    'https://example.test/metrics.tsv' => http.Response(
      'id\tscore\nalpha\t98.5\nbeta\t84.0\ngamma\t91.25\n',
      200,
      headers: const {'content-type': 'text/tab-separated-values'},
    ),
    'https://example.test/pipes.dsv' => http.Response(
      'k|v\nx|10\ny|20\nz|30\n',
      200,
      headers: const {'content-type': 'text/plain'},
    ),
    _ => http.Response('unknown', 404, reasonPhrase: 'Not Found'),
  };
});

void main() {
  test('matches pinned Node.js d3-fetch 3.0.1 outputs', () async {
    final client = _referenceClient();
    final init = FetchRequestInit(client: client);
    addTearDown(client.close);

    expect(referenceNodeVersion, startsWith('v'));
    expect(
      await text(Uri.parse('https://example.test/hello.txt'), init),
      referenceTextHello,
    );
    expect(
      await text(Uri.parse('https://example.test/bom.txt'), init),
      referenceTextBom,
    );
    expect(
      await text(Uri.parse('https://example.test/empty-204'), init),
      referenceText204,
    );
    expect(
      await text(Uri.parse('https://example.test/reset-205'), init),
      referenceText205,
    );

    expect(
      await json(Uri.parse('https://example.test/data.json'), init),
      referenceJsonData,
    );
    expect(
      await json(Uri.parse('https://example.test/bom.json'), init),
      referenceJsonBom,
    );
    expect(
      await json(Uri.parse('https://example.test/empty-204'), init) == null,
      referenceJson204IsNull,
    );
    expect(
      await json(Uri.parse('https://example.test/reset-205'), init) == null,
      referenceJson205IsNull,
    );

    expect(
      await buffer(Uri.parse('https://example.test/bin.dat'), init),
      referenceBufferBytes,
    );
    expect(
      (await buffer(Uri.parse('https://example.test/empty-204'), init)).length,
      referenceBuffer204Length,
    );

    final b = await blob(Uri.parse('https://example.test/bin.dat'), init);
    expect(b.size, referenceBlobSize);
    expect(b.type, referenceBlobType);
    expect(b.bytes, referenceBlobBytes);

    final csvTable = await csv(
      Uri.parse('https://example.test/cities.csv'),
      init,
    );
    expect(csvTable.columns, referenceCsvColumns);
    expect(csvTable, referenceCsvRows);

    final csvFiltered = await csvAs<Map<String, Object?>>(
      Uri.parse('https://example.test/cities.csv'),
      (d, _, _) {
        final pop = int.parse(d['pop']!);
        return pop > 1000000 ? {'city': d['city'], 'pop': pop} : null;
      },
      init,
    );
    expect(csvFiltered.columns, referenceCsvFilteredColumns);
    expect(csvFiltered, referenceCsvFilteredRows);

    final tsvTable = await tsv(
      Uri.parse('https://example.test/metrics.tsv'),
      init,
    );
    expect(tsvTable.columns, referenceTsvColumns);
    expect(tsvTable, referenceTsvRows);

    final dsvTable = await dsv(
      '|',
      Uri.parse('https://example.test/pipes.dsv'),
      init,
    );
    expect(dsvTable.columns, referenceDsvColumns);
    expect(dsvTable, referenceDsvRows);

    Future<String> catchMessage(Future<Object?> future) async {
      try {
        await future;
        fail('Expected FetchStatusException');
      } on FetchStatusException catch (e) {
        return e.message;
      }
    }

    expect(
      await catchMessage(text(Uri.parse('https://example.test/missing'), init)),
      referenceErr404Text,
    );
    expect(
      await catchMessage(json(Uri.parse('https://example.test/error'), init)),
      referenceErr500Json,
    );
    expect(
      await catchMessage(
        buffer(Uri.parse('https://example.test/missing'), init),
      ),
      referenceErr404Buffer,
    );
    expect(
      await catchMessage(blob(Uri.parse('https://example.test/error'), init)),
      referenceErr500Blob,
    );
  });
}
