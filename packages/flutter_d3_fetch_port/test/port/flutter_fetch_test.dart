// Original code, not ported from d3-fetch: Flutter image and AssetBundle tests.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Valid 2×2 RGBA PNG (red, green, blue, yellow pixels).
final Uint8List _samplePng2x2 = Uint8List.fromList(const [
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  2,
  0,
  0,
  0,
  2,
  8,
  6,
  0,
  0,
  0,
  114,
  182,
  13,
  36,
  0,
  0,
  0,
  22,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  248,
  207,
  192,
  240,
  31,
  12,
  25,
  24,
  254,
  255,
  255,
  15,
  100,
  0,
  0,
  71,
  202,
  8,
  248,
  252,
  20,
  242,
  90,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
]);

final class _MemoryAssetBundle(final Map<String, Uint8List> _assets)
    extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = _assets[key];
    if (bytes == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return ByteData.sublistView(bytes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Flutter image() & imageFromUrl()', () {
    test(
      'decodes fetched PNG into ui.Image and respects status errors',
      () async {
        final client = MockClient((request) async {
          if (request.url.path == '/sprite.png') {
            return http.Response.bytes(
              _samplePng2x2,
              200,
              headers: const {'content-type': 'image/png'},
            );
          }
          return http.Response('Missing', 404, reasonPhrase: 'Not Found');
        });
        addTearDown(client.close);

        final img = await image(
          Uri.parse('https://example.test/sprite.png'),
          FetchImageInit.http(client: client),
        );
        expect(img.width, 2);
        expect(img.height, 2);
        img.dispose();

        final fromUrl = await imageFromUrl(
          'https://example.test/sprite.png',
          FetchImageInit(
            request: FetchRequestInit(client: client),
            targetWidth: 4,
            targetHeight: 4,
          ),
        );
        expect(fromUrl.width, 4);
        expect(fromUrl.height, 4);
        fromUrl.dispose();

        await expectLater(
          image(
            Uri.parse('https://example.test/missing.png'),
            FetchImageInit.http(client: client),
          ),
          throwsA(
            isA<FetchStatusException>().having(
              (e) => e.statusCode,
              'status',
              404,
            ),
          ),
        );
      },
    );
  });

  group('AssetBundle fetch helpers', () {
    late _MemoryAssetBundle bundle;

    setUp(() {
      bundle = _MemoryAssetBundle({
        'assets/hello.txt': Uint8List.fromList(utf8.encode('Hello Asset!')),
        'assets/data.json': Uint8List.fromList(utf8.encode('{"n":42}')),
        'assets/cities.csv': Uint8List.fromList(
          utf8.encode('city,pop\nZurich,434008\n'),
        ),
        'assets/metrics.tsv': Uint8List.fromList(
          utf8.encode('k\tv\nalpha\t9.5\n'),
        ),
        'assets/pipes.dsv': Uint8List.fromList(utf8.encode('a|b\n1|2\n')),
        'assets/chart.svg': Uint8List.fromList(
          utf8.encode('<svg><rect width="10" height="20"/></svg>'),
        ),
        'assets/pixel.png': _samplePng2x2,
      });
    });

    test(
      'loads text, bytes, blob, json, csv/tsv/dsv, xml/svg, image',
      () async {
        expect(
          await assetText('assets/hello.txt', bundle: bundle),
          'Hello Asset!',
        );
        expect(
          (await assetBuffer('assets/hello.txt', bundle: bundle)).length,
          12,
        );
        expect(
          (await assetBytes('assets/hello.txt', bundle: bundle)).length,
          12,
        );

        final b = await assetBlob(
          'assets/hello.txt',
          contentType: 'text/plain',
          bundle: bundle,
        );
        expect(b.size, 12);
        expect(b.contentType, 'text/plain');

        expect(await assetJson('assets/data.json', bundle: bundle), {'n': 42});
        expect(
          await assetJsonAs<int>(
            'assets/data.json',
            (v) => (v! as Map<String, Object?>)['n']! as int,
            bundle: bundle,
          ),
          42,
        );

        final csvRows = await assetCsv('assets/cities.csv', bundle: bundle);
        expect(csvRows.columns, ['city', 'pop']);
        expect(csvRows.single['city'], 'Zurich');

        final csvTyped = await assetCsvAs<int>(
          'assets/cities.csv',
          (r, _, _) => int.parse(r['pop']!),
          bundle: bundle,
        );
        expect(csvTyped, [434008]);

        final tsvRows = await assetTsv('assets/metrics.tsv', bundle: bundle);
        expect(tsvRows.single['v'], '9.5');
        expect(
          await assetTsvAs<double>(
            'assets/metrics.tsv',
            (r, _, _) => double.parse(r['v']!),
            bundle: bundle,
          ),
          [9.5],
        );

        final dsvRows = await assetDsv('|', 'assets/pipes.dsv', bundle: bundle);
        expect(dsvRows.single['b'], '2');
        expect(
          await assetDsvAs<String>(
            '|',
            'assets/pipes.dsv',
            (r, _, _) => '${r['a']}:${r['b']}',
            bundle: bundle,
          ),
          ['1:2'],
        );

        final svgDoc = await assetSvg('assets/chart.svg', bundle: bundle);
        expect(svgDoc.rootElement.name.local, 'svg');
        expect(
          (await assetXml(
            'assets/chart.svg',
            bundle: bundle,
          )).rootElement.name.local,
          'svg',
        );
        expect(
          (await assetHtml(
            'assets/chart.svg',
            bundle: bundle,
          )).rootElement.name.local,
          'svg',
        );

        final img = await assetImage('assets/pixel.png', bundle: bundle);
        expect(img.width, 2);
        expect(img.height, 2);
        img.dispose();
      },
    );
  });
}
