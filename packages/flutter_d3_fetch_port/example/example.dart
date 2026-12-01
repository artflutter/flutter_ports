// Original code, not ported from d3-fetch: runnable package example.
// Prints fetched data to stdout.
// ignore_for_file: avoid_print

import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<void> main() async {
  final client = MockClient((request) async {
    if (request.url.path == '/metrics.csv') {
      return http.Response('city,tempC\nZurich,14.5\nTokyo,22.0\n', 200);
    }
    return http.Response('Not Found', 404, reasonPhrase: 'Not Found');
  });

  final rows = await csvAs(
    Uri.parse('https://example.test/metrics.csv'),
    (row, _, _) => (city: row['city']!, tempC: double.parse(row['tempC']!)),
    FetchRequestInit(client: client),
  );
  print('Columns: ${rows.columns}, rows: $rows');
  client.close();
}
