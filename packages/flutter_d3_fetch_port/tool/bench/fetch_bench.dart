// Original code, not ported from d3-fetch: optimized benchmark entry point.
// Prints JSONL benchmark lines to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_fetch_port/d3_fetch.dart';

import 'bench_runner.dart';

/// Runs all 11 fetch workloads against the optimized `d3_fetch.dart` library.
Future<List<String>> runBenchmarks() async {
  final payloads = BenchPayloads();
  final client = InMemoryBenchClient(payloads);
  final init = FetchRequestInit(client: client);

  final results = await runFetchCases({
    'text.small': () async =>
        (await text(uriTextSmall, init)).length.toDouble(),
    'text.64k': () async => (await text(uriText64k, init)).length.toDouble(),
    'buffer.64k': () async {
      final b = await buffer(uriBin64k, init);
      return (b.length + b[0] + b[b.length - 1]).toDouble();
    },
    'blob.64k': () async {
      final b = await blob(uriBin64k, init);
      return (b.size + b.contentType.length + b.bytes[0]).toDouble();
    },
    'json.small': () async {
      final m = (await json(uriJsonSmall, init))! as Map<String, Object?>;
      return (m['id']! as int).toDouble();
    },
    'json.1000': () async {
      final list = (await json(uriJson1000, init))! as List<Object?>;
      return list.length.toDouble();
    },
    'json.204': () async => (await json(uriJson204, init)) == null ? 1.0 : 0.0,
    'csv.500': () async => (await csv(uriCsv500, init)).length.toDouble(),
    'csvAs.500': () async {
      final rows = await csvAs<int>(
        uriCsv500,
        (r, _, _) => int.parse(r['pop']!),
        init,
      );
      return rows.length.toDouble();
    },
    'tsv.500': () async => (await tsv(uriTsv500, init)).length.toDouble(),
    'xml.200': () async {
      final doc = await xml(uriXml200, init);
      return doc.rootElement.children.length.toDouble();
    },
  });
  client.close();
  return results;
}

Future<void> main() async {
  (await runBenchmarks()).forEach(print);
  print('FETCH_BENCH_DONE');
}
