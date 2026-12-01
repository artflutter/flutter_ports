// Original code, not ported from d3-fetch: offline MockClient unit tests.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

/// Custom streaming client that emits a body across multiple small chunks to
/// exercise multi-chunk accumulation in addition to single-chunk zero-copy.
final class _ChunkedMockClient(
  final List<List<int>> chunks, {
  final Map<String, String> headers = const {},
}) extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(
        http.ByteStream(Stream<List<int>>.fromIterable(chunks)),
        200,
        reasonPhrase: 'OK',
        headers: headers,
      );
}

void main() {
  group('text()', () {
    test('decodes UTF-8 without charset header and strips UTF-8 BOM', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/utf8') {
          return http.Response.bytes(utf8.encode('Café · 東京 · 🚀'), 200);
        }
        if (request.url.path == '/bom') {
          return http.Response.bytes(
            Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('hello BOM')]),
            200,
          );
        }
        return http.Response('missing', 404, reasonPhrase: 'Not Found');
      });

      final init = FetchRequestInit(client: client);
      expect(
        await text(Uri.parse('https://example.test/utf8'), init),
        'Café · 東京 · 🚀',
      );
      expect(
        await text(Uri.parse('https://example.test/bom'), init),
        'hello BOM',
      );
      client.close();
    });

    test('honors custom encoding override (Latin-1)', () async {
      final client = MockClient(
        (_) async => http.Response.bytes([0x43, 0x61, 0x66, 0xE9], 200),
      );
      final value = await text(
        Uri.parse('https://example.test/latin1'),
        FetchRequestInit(client: client, encoding: latin1),
      );
      expect(value, 'Café');
      client.close();
    });

    test('returns empty string for 204 and 205', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/204') return http.Response('', 204);
        return http.Response('', 205);
      });
      final init = FetchRequestInit(client: client);
      expect(await text(Uri.parse('https://example.test/204'), init), '');
      expect(await text(Uri.parse('https://example.test/205'), init), '');
      client.close();
    });
  });

  group('FetchRequestInit & FetchBody', () {
    test('forwards method, headers, text, bytes, and form fields', () async {
      String? seenMethod;
      Map<String, String>? seenHeaders;
      Uint8List? seenBytes;

      final client = MockClient((request) async {
        seenMethod = request.method;
        seenHeaders = Map<String, String>.from(request.headers);
        seenBytes = request.bodyBytes;
        return http.Response('ok', 201);
      });

      final uri = Uri.parse('https://example.test/submit');

      expect(
        await text(
          uri,
          FetchRequestInit(
            method: 'POST',
            headers: const {'X-Trace': 'abc-123'},
            body: const FetchBody.text('hello'),
            client: client,
          ),
        ),
        'ok',
      );
      expect(seenMethod, 'POST');
      expect(seenHeaders?['X-Trace'], 'abc-123');
      expect(utf8.decode(seenBytes!), 'hello');

      await text(
        uri,
        FetchRequestInit(
          method: 'PUT',
          body: FetchBody.bytes(Uint8List.fromList([1, 2, 3, 4])),
          client: client,
        ),
      );
      expect(seenMethod, 'PUT');
      expect(seenBytes, [1, 2, 3, 4]);

      await text(
        uri,
        FetchRequestInit(
          method: 'POST',
          body: const FetchBody.fields({'a': '1', 'b': 'two words'}),
          client: client,
        ),
      );
      expect(utf8.decode(seenBytes!), 'a=1&b=two+words');
      client.close();
    });
  });

  group('FetchStatusException', () {
    test(
      'rejects non-2xx statuses with statusCode, reasonPhrase, uri',
      () async {
        final client = MockClient((request) async {
          return switch (request.url.path) {
            '/301' => http.Response('', 301, reasonPhrase: 'Moved Permanently'),
            '/404' => http.Response('nope', 404, reasonPhrase: 'Not Found'),
            '/500' => http.Response(
              'boom',
              500,
              reasonPhrase: 'Internal Server Error',
            ),
            _ => http.Response('bad', 400),
          };
        });
        final init = FetchRequestInit(client: client);

        for (final (path, code, reason) in const [
          ('/301', 301, 'Moved Permanently'),
          ('/404', 404, 'Not Found'),
          ('/500', 500, 'Internal Server Error'),
          ('/400', 400, ''),
        ]) {
          final uri = Uri.parse('https://example.test$path');
          await expectLater(
            text(uri, init),
            throwsA(
              isA<FetchStatusException>()
                  .having((e) => e.statusCode, 'statusCode', code)
                  .having((e) => e.reasonPhrase, 'reasonPhrase', reason)
                  .having((e) => e.uri, 'uri', uri)
                  .having((e) => e.message, 'message', '$code $reason')
                  .having(
                    (e) => e.toString(),
                    'toString',
                    contains('$code $reason'),
                  ),
            ),
          );
        }
        client.close();
      },
    );
  });

  group('buffer() / bytes() & blob()', () {
    test(
      'returns Uint8List bytes across single-chunk and multi-chunk',
      () async {
        final raw = Uint8List.fromList([0, 42, 128, 255]);
        final mock = MockClient(
          (_) async => http.Response.bytes(
            raw,
            200,
            headers: const {'Content-Type': 'application/octet-stream'},
          ),
        );

        final uri = Uri.parse('https://example.test/bin');
        final init = FetchRequestInit(client: mock);
        expect(await buffer(uri, init), raw);
        expect(await bytes(uri, init), raw);

        final chunked = _ChunkedMockClient(
          [
            const <int>[],
            [0, 42],
            [128, 255],
          ],
          headers: const {'Content-Type': 'application/octet-stream'},
        );
        expect(await buffer(uri, FetchRequestInit(client: chunked)), raw);
        mock.close();
        chunked.close();
      },
    );

    test(
      'D3Blob exposes bytes, contentType, size, type, text, slice',
      () async {
        final mock = MockClient(
          (_) async => http.Response.bytes(
            utf8.encode('abcdef'),
            200,
            headers: const {'Content-Type': '  text/plain; charset=utf-8  '},
          ),
        );
        final b = await blob(
          Uri.parse('https://example.test/blob'),
          FetchRequestInit(client: mock),
        );
        expect(b.size, 6);
        expect(b.contentType, 'text/plain; charset=utf-8');
        expect(b.type, 'text/plain; charset=utf-8');
        expect(b.text(), 'abcdef');
        expect(b.slice(1, 4).text(), 'bcd');
        expect(b.slice(-2).text(), 'ef');
        expect(b.slice(4, 2).size, 0);
        expect(b.slice(0, 2, 'text/custom').contentType, 'text/custom');

        final noHeader = MockClient((_) async => http.Response('', 204));
        final emptyBlob = await blob(
          Uri.parse('https://example.test/204'),
          FetchRequestInit(client: noHeader),
        );
        expect(emptyBlob.size, 0);
        expect(emptyBlob.contentType, '');
        expect(emptyBlob.text(), '');
        mock.close();
        noHeader.close();
      },
    );
  });

  group('json() & jsonAs<T>()', () {
    test('decodes JSON values and converts typed models with jsonAs', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/item') {
          return http.Response('{"id":7,"label":"alpha"}', 200);
        }
        if (request.url.path == '/bom') {
          return http.Response.bytes(
            Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('[1,2,3]')]),
            200,
          );
        }
        if (request.url.path == '/204') return http.Response('', 204);
        return http.Response('', 205);
      });
      final init = FetchRequestInit(client: client);

      expect(await json(Uri.parse('https://example.test/item'), init), {
        'id': 7,
        'label': 'alpha',
      });
      expect(await json(Uri.parse('https://example.test/bom'), init), [
        1,
        2,
        3,
      ]);

      var decodeCalls = 0;
      final parsed = await jsonAs<({int id, String label})>(
        Uri.parse('https://example.test/item'),
        (raw) {
          decodeCalls++;
          final map = raw! as Map<String, Object?>;
          return (id: map['id']! as int, label: map['label']! as String);
        },
        init,
      );
      expect(parsed, (id: 7, label: 'alpha'));
      expect(decodeCalls, 1);

      expect(await json(Uri.parse('https://example.test/204'), init), isNull);
      expect(await json(Uri.parse('https://example.test/205'), init), isNull);
      expect(
        await jsonAs<String>(Uri.parse('https://example.test/204'), (_) {
          decodeCalls++;
          return 'never';
        }, init),
        isNull,
      );
      expect(decodeCalls, 1);
      client.close();
    });
  });

  group('dsv() / csv() / tsv() & *As<T>()', () {
    test('parses CSV, TSV, and custom DSV with typed converters', () async {
      final client = MockClient((request) async {
        return switch (request.url.path) {
          '/data.csv' => http.Response('name,score\nAda,99\nBob,50\n', 200),
          '/data.tsv' => http.Response('k\tv\nx\t10\ny\t20\n', 200),
          '/data.psv' => http.Response('a|b\n1|two\n3|four\n', 200),
          _ => http.Response('', 204),
        };
      });
      final init = FetchRequestInit(client: client);

      final csvTable = await csv(
        Uri.parse('https://example.test/data.csv'),
        init,
      );
      expect(csvTable.columns, ['name', 'score']);
      expect(csvTable, [
        {'name': 'Ada', 'score': '99'},
        {'name': 'Bob', 'score': '50'},
      ]);

      final highScores = await csvAs<({String name, int score})>(
        Uri.parse('https://example.test/data.csv'),
        (row, _, _) {
          final score = int.parse(row['score']!);
          return score >= 80 ? (name: row['name']!, score: score) : null;
        },
        init,
      );
      expect(highScores.columns, ['name', 'score']);
      expect(highScores, [(name: 'Ada', score: 99)]);

      final tsvTable = await tsv(
        Uri.parse('https://example.test/data.tsv'),
        init,
      );
      expect(tsvTable.columns, ['k', 'v']);
      expect(tsvTable.length, 2);

      final tsvTyped = await tsvAs<int>(
        Uri.parse('https://example.test/data.tsv'),
        (row, _, _) => int.parse(row['v']!),
        init,
      );
      expect(tsvTyped, [10, 20]);

      final psvTable = await dsv(
        '|',
        Uri.parse('https://example.test/data.psv'),
        init,
      );
      expect(psvTable.columns, ['a', 'b']);
      expect(psvTable[1]['b'], 'four');

      final psvTyped = await dsvAs<String>(
        '|',
        Uri.parse('https://example.test/data.psv'),
        (row, idx, cols) => '$idx:${cols.length}:${row['a']}=${row['b']}',
        init,
      );
      expect(psvTyped, ['0:2:1=two', '1:2:3=four']);

      final emptyTable = await csv(Uri.parse('https://example.test/204'), init);
      expect(emptyTable, isEmpty);
      expect(emptyTable.columns, isEmpty);

      // Delimiter validation runs synchronously before any HTTP call.
      expect(
        () => dsv('::', Uri.parse('https://example.test/data.psv'), init),
        throwsArgumentError,
      );
      client.close();
    });
  });

  group('xml() / html() / svg()', () {
    test('parses XML, XHTML, and SVG into XmlDocument', () async {
      final client = MockClient((request) async {
        return switch (request.url.path) {
          '/doc.xml' => http.Response(
            '<?xml version="1.0"?><catalog><book id="1">D3</book></catalog>',
            200,
          ),
          '/page.html' => http.Response(
            '<html><body><h1>Hello</h1><p>World</p></body></html>',
            200,
          ),
          '/chart.svg' => http.Response(
            '<svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="40"/></svg>',
            200,
          ),
          _ => http.Response('not found', 404, reasonPhrase: 'Not Found'),
        };
      });
      final init = FetchRequestInit(client: client);

      final xmlDoc = await xml(Uri.parse('https://example.test/doc.xml'), init);
      expect(xmlDoc.rootElement.name.local, 'catalog');
      expect(xmlDoc.findAllElements('book').single.innerText, 'D3');
      expect(xmlDoc.findAllElements('book').single.getAttribute('id'), '1');

      final htmlDoc = await html(
        Uri.parse('https://example.test/page.html'),
        init,
      );
      expect(htmlDoc.findAllElements('h1').single.innerText, 'Hello');

      final svgDoc = await svg(
        Uri.parse('https://example.test/chart.svg'),
        init,
      );
      expect(svgDoc.rootElement.name.local, 'svg');
      expect(svgDoc.findAllElements('circle').single.getAttribute('r'), '40');
      client.close();
    });
  });
}
