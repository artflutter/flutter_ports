// Original code, not ported from D3: zero-rebuild interactive d3-fetch
// data-loader playground backed by an offline in-memory MockClient.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xml/xml.dart';

/// Simulated offline endpoints offered by [FetchDemoPage].
enum FetchEndpointKind(
  /// Relative URI path served by the in-memory mock client.
  final String path,

  /// Human-readable label shown on selector chips.
  final String label,

  /// Simulated response `Content-Type` header.
  final String contentType,
) {
  /// Small 20-row CSV dataset.
  csvSmall('cities.csv', 'CSV (20 rows)', 'text/csv; charset=utf-8'),

  /// Large 2,500-row CSV dataset exercising lazy ListView.builder rendering.
  csvLarge('sensors-2500.csv', 'CSV (2.5k rows)', 'text/csv; charset=utf-8'),

  /// 500-row tab-separated metrics dataset.
  tsv('metrics.tsv', 'TSV (500 rows)', 'text/tab-separated-values'),

  /// Nested JSON document with 1,500 records.
  json(
    'telemetry.json',
    'JSON (1.5k items)',
    'application/json; charset=utf-8',
  ),

  /// SVG / XML vector chart markup.
  xmlSvg('chart.svg', 'XML / SVG', 'image/svg+xml; charset=utf-8'),

  /// 32 KB raw binary payload inspected via `D3Blob`.
  binary('snapshot.bin', 'Binary (32 KB)', 'application/octet-stream'),
}

/// Sealed state held in [ValueNotifier<FetchDemoState>] so only the output
/// pane rebuilds when requests start, resolve, or fail.
sealed class const FetchDemoState() {
  /// Creates a [FetchDemoState].
  this;
}

/// Request is currently in flight.
final class const FetchDemoLoading(
  /// Target endpoint being requested.
  final FetchEndpointKind endpoint,

  /// Configured HTTP status code.
  final int statusCode,
) extends FetchDemoState {
  /// Creates a loading state.
  this;
}

/// Request completed with an error (for example [FetchStatusException]).
final class const FetchDemoError(
  /// Target endpoint that failed.
  final FetchEndpointKind endpoint,

  /// HTTP status code (when available).
  final int? statusCode,

  /// Formatted error summary.
  final String message,

  /// Request duration in milliseconds.
  final double elapsedMs,
) extends FetchDemoState {
  /// Creates an error state.
  this;
}

/// Parsed payload union rendered lazily inside the output viewport.
sealed class const FetchParsedPreview() {
  /// Creates a [FetchParsedPreview].
  this;
}

/// Tabular DSV preview (CSV or TSV).
final class const FetchTablePreview(
  /// Parsed DSV table from `flutter_d3_dsv_port`.
  final DsvParsedTable<DsvRow> table,
) extends FetchParsedPreview {
  /// Creates a table preview.
  this;
}

/// Bounded JSON preview supporting `204 No Content` (`null`) and large arrays
/// without formatting megabytes of indented strings on the UI thread.
final class const FetchJsonPreview(
  /// Decoded JSON value (`null` on HTTP 204).
  final Object? value,

  /// Pre-extracted top-level summary metadata lines.
  final List<String> headerLines,

  /// Lazily formatted item list when the payload holds an `items` array.
  final List<Object?> items,
) extends FetchParsedPreview {
  /// Creates a JSON preview.
  this;
}

/// Parsed XML / SVG element tree flattened into `(depth, element)` entries.
final class const FetchXmlPreview(
  /// Parsed [XmlDocument].
  final XmlDocument document,

  /// Flattened elements with indentation depth for lazy `ListView.builder`.
  final List<(int depth, XmlElement element)> nodes,
) extends FetchParsedPreview {
  /// Creates an XML/SVG preview.
  this;
}

/// Raw binary `D3Blob` preview inspected lazily in 16-byte hex rows.
final class const FetchBlobPreview(
  /// Returned [D3Blob].
  final D3Blob blob,
) extends FetchParsedPreview {
  /// Creates a binary blob preview.
  this;
}

/// Request resolved cleanly.
final class const FetchDemoSuccess(
  /// Target endpoint that resolved.
  final FetchEndpointKind endpoint,

  /// HTTP status code (`200` or `204`).
  final int statusCode,

  /// Response `Content-Type` header.
  final String contentType,

  /// Raw payload byte size.
  final int byteLength,

  /// End-to-end fetch + parse time in milliseconds.
  final double elapsedMs,

  /// Typed parsed preview.
  final FetchParsedPreview preview,
) extends FetchDemoState {
  /// Creates a success state.
  this;
}

/// Pre-generated deterministic byte payloads so mock responses cost ~0 ms to
/// produce and never allocate megabytes during UI interaction.
final class _DemoPayloads() {
  this {
    const cities =
        'city,country,region,population,tempC\n'
        'Zurich,Switzerland,EU,434008,14.2\n'
        'Tokyo,Japan,APAC,13960000,21.5\n'
        'New York,USA,NA,8336817,17.8\n'
        'London,UK,EU,8982000,13.6\n'
        'Sydney,Australia,APAC,5312000,22.4\n'
        'Toronto,Canada,NA,2930000,11.9\n'
        'Berlin,Germany,EU,3645000,13.1\n'
        'Seoul,South Korea,APAC,9776000,16.4\n'
        'São Paulo,Brazil,LATAM,12330000,23.1\n'
        'Singapore,Singapore,APAC,5686000,28.7\n'
        'Paris,France,EU,2161000,15.3\n'
        'San Francisco,USA,NA,873965,16.8\n'
        'Munich,Germany,EU,1488000,12.5\n'
        'Melbourne,Australia,APAC,5078000,19.2\n'
        'Amsterdam,Netherlands,EU,872680,12.9\n'
        'Austin,USA,NA,961855,25.4\n'
        'Stockholm,Sweden,EU,975551,9.8\n'
        'Kyoto,Japan,APAC,1465000,19.7\n'
        'Vancouver,Canada,NA,675218,13.4\n'
        'Lisbon,Portugal,EU,544851,20.6\n';
    csvSmall = Uint8List.fromList(utf8.encode(cities));

    final bigCsv = StringBuffer('id,sensor,zone,value,status\n');
    const zones = ['north', 'south', 'east', 'west'];
    const states = ['ok', 'ok', 'ok', 'warn'];
    for (var i = 0; i < 2500; i++) {
      final val = (18.0 + (i * 37 % 450) / 10.0).toStringAsFixed(1);
      bigCsv.write(
        'S-${i.toString().padLeft(4, '0')},'
        'probe_${i % 32},${zones[i & 3]},$val,${states[i & 3]}\n',
      );
    }
    csvLarge = Uint8List.fromList(utf8.encode(bigCsv.toString()));

    final tsvBuf = StringBuffer('metric\tservice\tp50_ms\tp99_ms\trps\n');
    const services = ['ingest', 'query', 'tiles', 'render', 'auth'];
    for (var i = 0; i < 500; i++) {
      final p50 = (1.2 + (i % 40) * 0.3).toStringAsFixed(1);
      final p99 = (8.5 + (i % 60) * 0.7).toStringAsFixed(1);
      tsvBuf.write(
        'm_$i\t${services[i % services.length]}\t$p50\t$p99\t${400 + i * 7}\n',
      );
    }
    tsv = Uint8List.fromList(utf8.encode(tsvBuf.toString()));

    final jsonDoc = <String, Object?>{
      'source': 'd3-fetch-demo',
      'version': d3FetchVersion,
      'generated': '2026-12-01T12:00:00Z',
      'count': 1500,
      'items': [
        for (var i = 0; i < 1500; i++)
          {
            'id': i,
            'node': 'node-$i',
            'region': zones[i & 3],
            'latencyMs': (1.5 + (i % 95) * 0.4),
            'healthy': i % 11 != 0,
          },
      ],
    };
    json = Uint8List.fromList(utf8.encode(jsonEncode(jsonDoc)));

    final svgBuf = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 320">\n'
      '  <title>D3 Fetch SVG Telemetry</title>\n'
      '  <g id="axes" stroke="#94a3b8">\n'
      '    <line x1="40" y1="280" x2="600" y2="280"/>\n'
      '    <line x1="40" y1="20" x2="40" y2="280"/>\n'
      '  </g>\n'
      '  <g id="series" fill="#6d28d9">\n',
    );
    for (var i = 0; i < 64; i++) {
      final cx = 56 + i * 8;
      final cy = 240 - ((i * 29) % 190);
      final r = 3 + (i % 5);
      svgBuf.write('    <circle id="pt-$i" cx="$cx" cy="$cy" r="$r"/>\n');
    }
    svgBuf.write('  </g>\n</svg>');
    xmlSvg = Uint8List.fromList(utf8.encode(svgBuf.toString()));

    binary = Uint8List(32768);
    for (var i = 0; i < binary.length; i++) {
      binary[i] = (i * 31 + 7) & 0xFF;
    }
  }

  late final Uint8List csvSmall;
  late final Uint8List csvLarge;
  late final Uint8List tsv;
  late final Uint8List json;
  late final Uint8List xmlSvg;
  late final Uint8List binary;

  Uint8List forEndpoint(FetchEndpointKind kind) => switch (kind) {
    FetchEndpointKind.csvSmall => csvSmall,
    FetchEndpointKind.csvLarge => csvLarge,
    FetchEndpointKind.tsv => tsv,
    FetchEndpointKind.json => json,
    FetchEndpointKind.xmlSvg => xmlSvg,
    FetchEndpointKind.binary => binary,
  };
}

final _DemoPayloads _sharedPayloads = _DemoPayloads();

/// Interactive offline-safe `d3-fetch` playground.
///
/// Uses a dedicated [ValueNotifier<FetchDemoState>] so endpoint selectors,
/// status chips, latency sliders, and preset loaders rebuild **0 times** when
/// responses arrive, and renders multi-thousand-row CSV/JSON/XML/Binary
/// previews via fixed-extent lazy [ListView.builder].
class const FetchDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-fetch` demo page.
  this;

  @override
  State<FetchDemoPage> createState() => _FetchDemoPageState();
}

class _FetchDemoPageState() extends State<FetchDemoPage> {
  final ValueNotifier<FetchEndpointKind> _endpoint = ValueNotifier(
    FetchEndpointKind.csvSmall,
  );
  final ValueNotifier<int> _status = ValueNotifier(200);
  final ValueNotifier<int> _latencyMs = ValueNotifier(0);
  final ValueNotifier<FetchDemoState> _state = ValueNotifier(
    const FetchDemoLoading(FetchEndpointKind.csvSmall, 200),
  );

  late final MockClient _client = MockClient(_handleMockRequest);
  int _requestSeq = 0;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_triggerFetch());
  }

  @override
  void dispose() {
    _disposed = true;
    _requestSeq++;
    _client.close();
    _endpoint.dispose();
    _status.dispose();
    _latencyMs.dispose();
    _state.dispose();
    super.dispose();
  }

  Future<http.Response> _handleMockRequest(http.Request request) async {
    final latency = _latencyMs.value;
    if (latency > 0) {
      await Future<void>.delayed(Duration(milliseconds: latency));
    }
    final statusCode = _status.value;
    final kind = FetchEndpointKind.values.firstWhere(
      (e) => '/${e.path}' == request.url.path,
      orElse: () => FetchEndpointKind.csvSmall,
    );
    if (statusCode == 204) {
      return http.Response(
        '',
        204,
        reasonPhrase: 'No Content',
        headers: {'content-type': kind.contentType},
      );
    }
    if (statusCode == 404) {
      return http.Response(
        'Resource not found: ${request.url.path}',
        404,
        reasonPhrase: 'Not Found',
      );
    }
    if (statusCode == 500) {
      return http.Response(
        'Simulated upstream failure on ${request.url.path}',
        500,
        reasonPhrase: 'Internal Server Error',
      );
    }
    return http.Response.bytes(
      _sharedPayloads.forEndpoint(kind),
      200,
      reasonPhrase: 'OK',
      headers: {'content-type': kind.contentType},
    );
  }

  void _applyPreset(FetchEndpointKind endpoint, int statusCode) {
    _endpoint.value = endpoint;
    _status.value = statusCode;
    unawaited(_triggerFetch());
  }

  Future<void> _triggerFetch() async {
    final seq = ++_requestSeq;
    final endpoint = _endpoint.value;
    final statusCode = _status.value;
    _state.value = FetchDemoLoading(endpoint, statusCode);

    final uri = Uri.parse('https://demo.d3-fetch.local/${endpoint.path}');
    final init = FetchRequestInit(client: _client);
    final rawLen = statusCode == 200
        ? _sharedPayloads.forEndpoint(endpoint).length
        : 0;
    final sw = Stopwatch()..start();

    try {
      final FetchParsedPreview preview;
      switch (endpoint) {
        case FetchEndpointKind.csvSmall || FetchEndpointKind.csvLarge:
          final table = await csv(uri, init);
          preview = FetchTablePreview(table);
        case FetchEndpointKind.tsv:
          final table = await tsv(uri, init);
          preview = FetchTablePreview(table);
        case FetchEndpointKind.json:
          final decoded = await json(uri, init);
          preview = _buildJsonPreview(decoded);
        case FetchEndpointKind.xmlSvg:
          if (statusCode == 204) {
            final raw = await text(uri, init);
            preview = FetchJsonPreview(raw.isEmpty ? null : raw, const [
              '204 No Content: empty XML response body',
            ], const []);
          } else {
            final doc = await svg(uri, init);
            preview = FetchXmlPreview(doc, _flattenXml(doc));
          }
        case FetchEndpointKind.binary:
          final fetchedBlob = await blob(uri, init);
          preview = FetchBlobPreview(fetchedBlob);
      }
      sw.stop();
      if (_disposed || seq != _requestSeq) return;
      _state.value = FetchDemoSuccess(
        endpoint,
        statusCode,
        endpoint.contentType,
        rawLen,
        sw.elapsedMicroseconds / 1000.0,
        preview,
      );
    } on FetchStatusException catch (error) {
      sw.stop();
      if (_disposed || seq != _requestSeq) return;
      _state.value = FetchDemoError(
        endpoint,
        error.statusCode,
        error.toString(),
        sw.elapsedMicroseconds / 1000.0,
      );
    } on Object catch (error) {
      sw.stop();
      if (_disposed || seq != _requestSeq) return;
      _state.value = FetchDemoError(
        endpoint,
        null,
        error.toString(),
        sw.elapsedMicroseconds / 1000.0,
      );
    }
  }

  static FetchJsonPreview _buildJsonPreview(Object? decoded) {
    if (decoded == null) {
      return const FetchJsonPreview(null, [
        'null (HTTP 204 No Content — mirrors JS undefined)',
      ], []);
    }
    if (decoded is Map<String, Object?>) {
      final headers = <String>[];
      var items = const <Object?>[];
      for (final entry in decoded.entries) {
        if (entry.value is List<Object?>) {
          final list = entry.value! as List<Object?>;
          headers.add('"${entry.key}": Array(${list.length} items)');
          items = list;
        } else {
          headers.add('"${entry.key}": ${jsonEncode(entry.value)}');
        }
      }
      return FetchJsonPreview(decoded, headers, items);
    }
    if (decoded is List<Object?>) {
      return FetchJsonPreview(decoded, [
        'Array(${decoded.length} items)',
      ], decoded);
    }
    return FetchJsonPreview(decoded, [jsonEncode(decoded)], const []);
  }

  static List<(int, XmlElement)> _flattenXml(XmlDocument doc) {
    final out = <(int, XmlElement)>[];
    void visit(XmlElement el, int depth) {
      out.add((depth, el));
      for (final child in el.childElements) {
        visit(child, depth + 1);
      }
    }

    visit(doc.rootElement, 0);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Typed HTTP Data Loader & Mock Playground',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Offline-safe MockClient demonstrating d3-fetch 3.0.1 CSV, TSV, '
          'JSON, XML/SVG, and Binary D3Blob loaders with 204/404/500 '
          'semantics and lazy fixed-extent rendering.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _PresetsBar(onSelectPreset: _applyPreset, onRefetch: _triggerFetch),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EndpointSelector(
                  endpoint: _endpoint,
                  onChanged: (next) {
                    _endpoint.value = next;
                    unawaited(_triggerFetch());
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _StatusSelector(
                      status: _status,
                      onChanged: (code) {
                        _status.value = code;
                        unawaited(_triggerFetch());
                      },
                    ),
                    _LatencySlider(latencyMs: _latencyMs),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<FetchDemoState>(
          valueListenable: _state,
          builder: (context, state, _) => _FetchResultCard(state: state),
        ),
      ],
    );
  }
}

class const _PresetsBar({
  required final void Function(FetchEndpointKind, int) onSelectPreset,
  required final VoidCallback onRefetch,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton.tonalIcon(
        key: const ValueKey('fetch.preset.csvLarge'),
        onPressed: () => onSelectPreset(FetchEndpointKind.csvLarge, 200),
        icon: const Icon(Icons.table_rows_outlined, size: 18),
        label: const Text('200 · Large CSV (2.5k)'),
      ),
      FilledButton.tonalIcon(
        key: const ValueKey('fetch.preset.json'),
        onPressed: () => onSelectPreset(FetchEndpointKind.json, 200),
        icon: const Icon(Icons.data_object, size: 18),
        label: const Text('200 · JSON Tree'),
      ),
      FilledButton.tonalIcon(
        key: const ValueKey('fetch.preset.svg'),
        onPressed: () => onSelectPreset(FetchEndpointKind.xmlSvg, 200),
        icon: const Icon(Icons.code, size: 18),
        label: const Text('200 · SVG / XML'),
      ),
      FilledButton.tonalIcon(
        key: const ValueKey('fetch.preset.binary'),
        onPressed: () => onSelectPreset(FetchEndpointKind.binary, 200),
        icon: const Icon(Icons.memory, size: 18),
        label: const Text('200 · Binary Blob'),
      ),
      OutlinedButton(
        key: const ValueKey('fetch.preset.204'),
        onPressed: () => onSelectPreset(FetchEndpointKind.json, 204),
        child: const Text('204 No Content'),
      ),
      OutlinedButton(
        key: const ValueKey('fetch.preset.404'),
        onPressed: () => onSelectPreset(FetchEndpointKind.csvSmall, 404),
        child: const Text('404 Not Found'),
      ),
      OutlinedButton(
        key: const ValueKey('fetch.preset.500'),
        onPressed: () => onSelectPreset(FetchEndpointKind.json, 500),
        child: const Text('500 Server Error'),
      ),
      FilledButton.icon(
        key: const ValueKey('fetch.refetch'),
        onPressed: onRefetch,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Fetch'),
      ),
    ],
  );
}

class const _EndpointSelector({
  required final ValueNotifier<FetchEndpointKind> endpoint,
  required final ValueChanged<FetchEndpointKind> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<FetchEndpointKind>(
        valueListenable: endpoint,
        builder: (context, selected, _) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in FetchEndpointKind.values)
              ChoiceChip(
                key: ValueKey('fetch.endpoint.${kind.name}'),
                label: Text(kind.label),
                selected: selected == kind,
                onSelected: (_) => onChanged(kind),
              ),
          ],
        ),
      );
}

class const _StatusSelector({
  required final ValueNotifier<int> status,
  required final ValueChanged<int> onChanged,
}) extends StatelessWidget {
  static const List<int> _codes = [200, 204, 404, 500];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: status,
    builder: (context, current, _) => Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('HTTP Status:'),
        for (final code in _codes)
          ChoiceChip(
            key: ValueKey('fetch.status.$code'),
            label: Text('$code'),
            selected: current == code,
            onSelected: (_) => onChanged(code),
          ),
      ],
    ),
  );
}

class const _LatencySlider({required final ValueNotifier<int> latencyMs})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: latencyMs,
    builder: (context, ms, _) => SizedBox(
      width: 260,
      child: Row(
        children: [
          Text('Latency: ${ms}ms'),
          Expanded(
            child: Slider(
              key: const ValueKey('fetch.latency'),
              value: ms.toDouble(),
              max: 400,
              divisions: 8,
              label: '${ms}ms',
              onChanged: (v) => latencyMs.value = v.round(),
            ),
          ),
        ],
      ),
    ),
  );
}

class const _FetchResultCard({required final FetchDemoState state})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      key: const ValueKey('fetch.resultCard'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (state) {
          FetchDemoLoading(:final endpoint, :final statusCode) => SizedBox(
            height: 360,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text('Fetching /${endpoint.path} (simulated $statusCode)…'),
                ],
              ),
            ),
          ),
          FetchDemoError(
            :final endpoint,
            :final statusCode,
            :final message,
            :final elapsedMs,
          ) =>
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MetricsStrip(
                  endpoint: endpoint,
                  statusLabel: statusCode != null
                      ? 'HTTP $statusCode'
                      : 'Error',
                  isError: true,
                  byteLength: 0,
                  elapsedMs: elapsedMs,
                  detail: 'FetchStatusException',
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message,
                    key: const ValueKey('fetch.errorText'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          FetchDemoSuccess(
            :final endpoint,
            :final statusCode,
            :final contentType,
            :final byteLength,
            :final elapsedMs,
            :final preview,
          ) =>
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MetricsStrip(
                  endpoint: endpoint,
                  statusLabel: 'HTTP $statusCode',
                  isError: false,
                  byteLength: byteLength,
                  elapsedMs: elapsedMs,
                  detail: _summaryFor(preview, contentType),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 360,
                  child: _PreviewViewport(preview: preview),
                ),
              ],
            ),
        },
      ),
    );
  }

  static String _summaryFor(FetchParsedPreview preview, String contentType) =>
      switch (preview) {
        FetchTablePreview(:final table) =>
          '${table.length} rows × ${table.columns.length} cols',
        FetchJsonPreview(:final value, :final items) =>
          value == null
              ? 'null (204 No Content)'
              : items.isNotEmpty
              ? '${items.length} JSON items'
              : 'JSON object',
        FetchXmlPreview(:final nodes) => '${nodes.length} XML elements',
        FetchBlobPreview(:final blob) =>
          'D3Blob(${blob.size} B, '
              '${blob.contentType.isEmpty ? contentType : blob.contentType})',
      };
}

class const _MetricsStrip({
  required final FetchEndpointKind endpoint,
  required final String statusLabel,
  required final bool isError,
  required final int byteLength,
  required final double elapsedMs,
  required final String detail,
}) extends StatelessWidget {
  static String _formatBytes(int bytes) {
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes B';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isError ? scheme.errorContainer : scheme.primaryContainer;
    final fg = isError ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    return Wrap(
      key: const ValueKey('fetch.readout'),
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            statusLabel,
            style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          ),
        ),
        Chip(label: Text('/${endpoint.path}')),
        Chip(label: Text(_formatBytes(byteLength))),
        Chip(label: Text('${elapsedMs.toStringAsFixed(2)} ms')),
        Chip(label: Text(detail)),
      ],
    );
  }
}

class const _PreviewViewport({required final FetchParsedPreview preview})
    extends StatelessWidget {
  static const double _rowExtent = 34;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const mono = TextStyle(fontFamily: 'monospace', fontSize: 12.5);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: switch (preview) {
        FetchTablePreview(:final table) =>
          table.isEmpty
              ? const Center(child: Text('Empty table (0 rows)'))
              : Column(
                  children: [
                    Container(
                      height: _rowExtent,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(11),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 48,
                            child: Text(
                              '#',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          for (final col in table.columns)
                            Expanded(
                              child: Text(
                                col,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        key: const ValueKey('fetch.list.table'),
                        itemCount: table.length,
                        itemExtent: _rowExtent,
                        itemBuilder: (context, index) {
                          final row = table[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            color: index.isEven
                                ? null
                                : scheme.surfaceContainer.withValues(
                                    alpha: 0.4,
                                  ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    '${index + 1}',
                                    style: mono.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                for (final col in table.columns)
                                  Expanded(
                                    child: Text(
                                      row[col] ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      style: mono,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        FetchJsonPreview(:final headerLines, :final items) => ListView.builder(
          key: const ValueKey('fetch.list.json'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          itemCount: headerLines.length + items.length,
          itemExtent: _rowExtent,
          itemBuilder: (context, index) {
            if (index < headerLines.length) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  headerLines[index],
                  overflow: TextOverflow.ellipsis,
                  style: mono.copyWith(fontWeight: FontWeight.w600),
                ),
              );
            }
            final itemIdx = index - headerLines.length;
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '  [$itemIdx] ${jsonEncode(items[itemIdx])}',
                overflow: TextOverflow.ellipsis,
                style: mono,
              ),
            );
          },
        ),
        FetchXmlPreview(:final nodes) => ListView.builder(
          key: const ValueKey('fetch.list.xml'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          itemCount: nodes.length,
          itemExtent: _rowExtent,
          itemBuilder: (context, index) {
            final (depth, el) = nodes[index];
            final attrs = el.attributes
                .take(4)
                .map((a) => '${a.name.local}="${a.value}"')
                .join(' ');
            final textPreview =
                el.children.length == 1 && el.children.first is XmlText
                ? ' → "${el.innerText.trim()}"'
                : '';
            final line =
                '${'  ' * depth}<${el.name.local}'
                '${attrs.isEmpty ? '' : ' $attrs'}>'
                '$textPreview';
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(line, overflow: TextOverflow.ellipsis, style: mono),
            );
          },
        ),
        FetchBlobPreview(:final blob) =>
          blob.size == 0
              ? const Center(child: Text('Empty D3Blob (0 bytes)'))
              : ListView.builder(
                  key: const ValueKey('fetch.list.blob'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  itemCount: (blob.size + 15) ~/ 16,
                  itemExtent: _rowExtent,
                  itemBuilder: (context, rowIdx) {
                    final start = rowIdx * 16;
                    final slice = blob.slice(start, start + 16);
                    final offset = start
                        .toRadixString(16)
                        .padLeft(6, '0')
                        .toUpperCase();
                    final hex = slice.bytes
                        .map((b) => b.toRadixString(16).padLeft(2, '0'))
                        .join(' ');
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '0x$offset  $hex',
                        overflow: TextOverflow.ellipsis,
                        style: mono,
                      ),
                    );
                  },
                ),
      },
    );
  }
}
