// Original code, not ported from d3-fetch: baseline benchmark entry point.
// Prints JSONL benchmark lines to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_fetch_port/d3_fetch.dart';

import '../../test/port/baseline_fetch.dart';
import 'bench_runner.dart';

/// Runs all 11 fetch workloads against the frozen baseline implementation.
Future<List<String>> runBenchmarks() async {
  final payloads = BenchPayloads();
  final client = InMemoryBenchClient(payloads);
  final init = FetchRequestInit(client: client);

  final results = await runFetchCases({
    'text.small': () async =>
        (await baselineText(uriTextSmall, init)).length.toDouble(),
    'text.64k': () async =>
        (await baselineText(uriText64k, init)).length.toDouble(),
    'buffer.64k': () async {
      final b = await baselineBuffer(uriBin64k, init);
      return (b.length + b[0] + b[b.length - 1]).toDouble();
    },
    'blob.64k': () async {
      final b = await baselineBlob(uriBin64k, init);
      return (b.size + b.contentType.length + b.bytes[0]).toDouble();
    },
    'json.small': () async {
      final m =
          (await baselineJson(uriJsonSmall, init))! as Map<String, Object?>;
      return (m['id']! as int).toDouble();
    },
    'json.1000': () async {
      final list = (await baselineJson(uriJson1000, init))! as List<Object?>;
      return list.length.toDouble();
    },
    'json.204': () async =>
        (await baselineJson(uriJson204, init)) == null ? 1.0 : 0.0,
    'csv.500': () async =>
        (await baselineCsv(uriCsv500, init)).length.toDouble(),
    'csvAs.500': () async {
      final rows = await baselineCsvAs<int>(
        uriCsv500,
        (r, _, _) => int.parse(r['pop']!),
        init,
      );
      return rows.length.toDouble();
    },
    'tsv.500': () async =>
        (await baselineTsv(uriTsv500, init)).length.toDouble(),
    'xml.200': () async {
      final doc = await baselineXml(uriXml200, init);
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
