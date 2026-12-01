// Original code, not ported from d3-fetch: shared async benchmark runner.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// One async benchmark workload returning a checksum to defeat DCE.
typedef FetchBenchCase = Future<double> Function();

/// Deterministic benchmark endpoints.
final Uri uriTextSmall = Uri.parse('https://bench.test/text-small');

/// 64 KB UTF-8 text endpoint.
final Uri uriText64k = Uri.parse('https://bench.test/text-64k');

/// 64 KB binary endpoint.
final Uri uriBin64k = Uri.parse('https://bench.test/bin-64k');

/// Small JSON endpoint.
final Uri uriJsonSmall = Uri.parse('https://bench.test/json-small');

/// 1,000-record JSON array endpoint (~80 KB).
final Uri uriJson1000 = Uri.parse('https://bench.test/json-1000');

/// HTTP 204 No Content endpoint.
final Uri uriJson204 = Uri.parse('https://bench.test/json-204');

/// 500-row CSV endpoint (~25 KB).
final Uri uriCsv500 = Uri.parse('https://bench.test/csv-500');

/// 500-row TSV endpoint (~25 KB).
final Uri uriTsv500 = Uri.parse('https://bench.test/tsv-500');

/// 200-node SVG/XML endpoint (~14 KB).
final Uri uriXml200 = Uri.parse('https://bench.test/xml-200');

/// Pre-encoded deterministic payloads shared across baseline & optimized runs.
final class BenchPayloads() {
  /// Builds deterministic UTF-8 and binary benchmark fixtures.
  this {
    textSmall = Uint8List.fromList(
      utf8.encode(
        'D3 Fetch benchmark payload · Zurich, Tokyo, São Paulo · '
        '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ\n'
        'Second line with UTF-8 accents: café, naïve, résumé, 東京.\n',
      ),
    );
    final sb64k = StringBuffer();
    for (var i = 0; i < 1024; i++) {
      sb64k.write(
        'row-$i: The quick brown fox jumps over the lazy dog 0123456\n',
      );
    }
    text64k = Uint8List.fromList(utf8.encode(sb64k.toString()));

    bin64k = Uint8List(65536);
    for (var i = 0; i < bin64k.length; i++) {
      bin64k[i] = (i * 31 + 17) & 0xFF;
    }

    jsonSmall = Uint8List.fromList(
      utf8.encode(
        '{"id":42,"name":"d3-fetch","active":true,"score":98.75,'
        '"tags":["http","csv","json","xml"],"meta":{"v":3,"ok":true}}',
      ),
    );

    final jsonRows = <Map<String, Object?>>[
      for (var i = 0; i < 1000; i++)
        {
          'id': i,
          'city': 'City_$i',
          'lat': (i % 180) - 90.0 + 0.125,
          'lon': (i % 360) - 180.0 + 0.25,
          'pop': 10000 + i * 73,
          'ok': i.isEven,
        },
    ];
    json1000 = Uint8List.fromList(utf8.encode(jsonEncode(jsonRows)));

    final csvBuf = StringBuffer('id,city,region,pop,temp\n');
    final tsvBuf = StringBuffer('id\tcity\tregion\tpop\ttemp\n');
    const regions = ['EU', 'NA', 'APAC', 'LATAM'];
    for (var i = 0; i < 500; i++) {
      final reg = regions[i & 3];
      final pop = 50000 + i * 913;
      final temp = (10 + (i % 25) + 0.5).toStringAsFixed(1);
      csvBuf.write('$i,City_$i,$reg,$pop,$temp\n');
      tsvBuf.write('$i\tCity_$i\t$reg\t$pop\t$temp\n');
    }
    csv500 = Uint8List.fromList(utf8.encode(csvBuf.toString()));
    tsv500 = Uint8List.fromList(utf8.encode(tsvBuf.toString()));

    final xmlBuf = StringBuffer('<svg xmlns="http://www.w3.org/2000/svg">');
    for (var i = 0; i < 200; i++) {
      xmlBuf.write(
        '<circle id="c$i" cx="${i * 4}" cy="${(i * 7) % 400}" r="${(i % 9) + 2}"/>',
      );
    }
    xmlBuf.write('</svg>');
    xml200 = Uint8List.fromList(utf8.encode(xmlBuf.toString()));
  }

  /// ~180-byte UTF-8 text.
  late final Uint8List textSmall;

  /// ~64 KB UTF-8 text.
  late final Uint8List text64k;

  /// 64 KB binary payload.
  late final Uint8List bin64k;

  /// Small JSON object bytes.
  late final Uint8List jsonSmall;

  /// 1,000-record JSON array bytes.
  late final Uint8List json1000;

  /// 500-row CSV bytes.
  late final Uint8List csv500;

  /// 500-row TSV bytes.
  late final Uint8List tsv500;

  /// 200-node SVG/XML bytes.
  late final Uint8List xml200;
}

/// Fast deterministic in-memory [http.Client] serving [BenchPayloads] with zero
/// network I/O and identical `StreamedResponse` semantics to `MockClient`.
final class InMemoryBenchClient(
  /// Pre-encoded response payloads.
  final BenchPayloads payloads,
) extends http.BaseClient {
  /// Creates an in-memory benchmark client backed by [payloads].
  this;

  static const Map<String, String> _textHeaders = {
    'content-type': 'text/plain; charset=utf-8',
  };
  static const Map<String, String> _binHeaders = {
    'content-type': 'application/octet-stream',
  };
  static const Map<String, String> _jsonHeaders = {
    'content-type': 'application/json; charset=utf-8',
  };
  static const Map<String, String> _csvHeaders = {
    'content-type': 'text/csv; charset=utf-8',
  };
  static const Map<String, String> _tsvHeaders = {
    'content-type': 'text/tab-separated-values; charset=utf-8',
  };
  static const Map<String, String> _xmlHeaders = {
    'content-type': 'image/svg+xml; charset=utf-8',
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final path = request.url.path;
    if (path == '/json-204') {
      return Future<http.StreamedResponse>.value(
        http.StreamedResponse(const http.ByteStream(Stream.empty()), 204),
      );
    }
    final (Uint8List data, Map<String, String> headers) = switch (path) {
      '/text-small' => (payloads.textSmall, _textHeaders),
      '/text-64k' => (payloads.text64k, _textHeaders),
      '/bin-64k' => (payloads.bin64k, _binHeaders),
      '/json-small' => (payloads.jsonSmall, _jsonHeaders),
      '/json-1000' => (payloads.json1000, _jsonHeaders),
      '/csv-500' => (payloads.csv500, _csvHeaders),
      '/tsv-500' => (payloads.tsv500, _tsvHeaders),
      '/xml-200' => (payloads.xml200, _xmlHeaders),
      _ => (Uint8List(0), const <String, String>{}),
    };
    return Future<http.StreamedResponse>.value(
      http.StreamedResponse(
        http.ByteStream.fromBytes(data),
        200,
        headers: headers,
        reasonPhrase: 'OK',
      ),
    );
  }
}

double _sink = 0;

/// Runs each async workload with 150 ms warmup and 9 calibrated batches (>=16ms
/// each), returning JSONL lines with median, min, and max nanoseconds per op.
Future<List<String>> runFetchCases(Map<String, FetchBenchCase> cases) async {
  final results = <String>[];
  for (final entry in cases.entries) {
    final run = entry.value;
    final warm = Stopwatch()..start();
    var warmCalls = 0;
    while (warm.elapsedMilliseconds < 150) {
      _sink += await run();
      warmCalls++;
    }
    final warmMs = warm.elapsedMilliseconds;
    final callsPerMs = warmCalls / (warmMs > 0 ? warmMs : 1);
    final batchCalls = math.max(1, (callsPerMs * 16).round());

    final samples = <double>[];
    for (var batch = 0; batch < 9; batch++) {
      final timer = Stopwatch()..start();
      for (var i = 0; i < batchCalls; i++) {
        _sink += await run();
      }
      timer.stop();
      final ns = timer.elapsedMicroseconds * 1000.0 / batchCalls;
      samples.add(ns);
    }
    samples.sort();
    results.add(
      jsonEncode({
        'case': entry.key,
        'ns': samples[4],
        'min': samples.first,
        'max': samples.last,
        'sink': _sink.isFinite ? 1 : 0,
      }),
    );
  }
  return results;
}
