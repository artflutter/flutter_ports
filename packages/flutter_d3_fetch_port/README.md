# flutter_d3_fetch_port

A fully statically typed, native Dart and Flutter port of
[d3-fetch](https://github.com/d3/d3-fetch) `3.0.1` (ISC).

- **100% pure Dart core (`package:flutter_d3_fetch_port/d3_fetch.dart`)**: zero
  Flutter imports — `text`, `buffer` / `bytes` (`Uint8List`), `blob` (`D3Blob`),
  `json` / `jsonAs<T>` (returning `null` on HTTP `204` / `205`),
  `dsv` / `csv` / `tsv` + `dsvAs<T>` / `csvAs<T>` / `tsvAs<T>` powered by
  `flutter_d3_dsv_port`, `xml` / `html` / `svg` (`XmlDocument`),
  `FetchRequestInit` (injectable `http.Client`, sealed `FetchBody`), and
  `FetchStatusException`.
- **Native Flutter integration (`package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart`)**:
  `image` / `imageFromUrl` decoding fetched bytes into native `ui.Image` via
  `ui.instantiateImageCodec`, plus typed `AssetBundle` loaders
  (`D3AssetBundleFetch` and `assetText`, `assetJson`, `assetCsv`, `assetTsv`,
  `assetDsv`, `assetXml`, `assetSvg`, `assetBuffer`, `assetBlob`, `assetImage`).
- **Zero `dynamic`, zero JS runtime**: compiles natively across Dart VM, AOT,
  Flutter macOS/iOS/Android, Chrome/Firefox/Safari JS, and WebAssembly.

## Quick start

### Pure Dart (`d3_fetch.dart`)

```dart
import 'package:flutter_d3_fetch_port/d3_fetch.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  final client = http.Client();
  final init = FetchRequestInit(
    headers: const {'Accept': 'text/csv'},
    client: client,
  );

  final rows = await csvAs<({String city, double tempC})>(
    Uri.parse('https://example.com/weather.csv'),
    (row, _, _) => (
      city: row['city']!,
      tempC: double.parse(row['tempC']!),
    ),
    init,
  );

  final summary = await jsonAs<Map<String, Object?>>(
    Uri.parse('https://example.com/summary.json'),
    (raw) => raw! as Map<String, Object?>,
    init,
  );

  print('Loaded ${rows.length} rows (${rows.columns}), summary=$summary');
  client.close();
}
```

### Flutter (`flutter_d3_fetch_port.dart`)

```dart
import 'package:flutter/services.dart';
import 'package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart';

Future<void> loadAssets() async {
  final img = await image(Uri.parse('https://example.com/sprite.png'));
  final table = await rootBundle.fetchCsv('assets/cities.csv');
  final svgDoc = await assetSvg('assets/map.svg');
  print('${img.width}x${img.height}, ${table.length} rows, ${svgDoc.rootElement.name}');
  img.dispose();
}
```

## Performance summary

Measured on 2026-12-01 (median **microseconds per operation (µs/op)**, lower is
better; **baseline → optimized** across 9 batches after 150 ms warmup against an
in-memory mock HTTP client / mock `fetch` with identical pre-encoded payloads).
Full methodology, per-case tables, and raw JSON archives live in
[doc/performance.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_fetch_port/doc/performance.md).

| Target | `buffer.64k` | `blob.64k` | `text.64k` | `json.1000` | `json.204` | `csv.500` |
|---|---:|---:|---:|---:|---:|---:|
| Node.js upstream (`d3-fetch` 3.0.1) | 32.73 | 44.08 | 16.15 | 441.88 | 0.48 | 132.01 |
| macOS CLI AOT | 133.94 → 1.33 | 124.46 → 1.40 | 76.49 → 37.40 | 1365.14 → 548.93 | 2.11 → 0.99 | 308.15 → 258.69 |
| macOS CLI dart2js (Node) | 48.77 → 0.87 | 41.15 → 1.15 | 33.08 → 8.23 | 389.03 → 349.98 | 1.82 → 0.79 | 229.82 → 253.37 |
| macOS CLI dart2wasm (Node) | 73.47 → 0.80 | 74.56 → 0.89 | 223.30 → 92.80 | 935.35 → 476.88 | 1.57 → 0.69 | 322.00 → 221.19 |
| macOS Flutter `--release` | 118.45 → 1.02 | 79.47 → 0.97 | 50.36 → 30.93 | 788.24 → 451.82 | 1.47 → 0.86 | 176.32 → 166.01 |
| iOS Flutter `--release` (iPhone) | 66.71 → 0.57 | 64.45 → 0.58 | 29.18 → 19.03 | 416.18 → 267.49 | 0.91 → 0.53 | 107.68 → 106.52 |
| Android Flutter `--release` (Pixel 8a) | 273.29 → 1.32 | 297.60 → 1.34 | 60.14 → 40.52 | 745.36 → 547.66 | 1.65 → 1.11 | 215.95 → 209.03 |
| Chrome desktop upstream | 116.91 | 123.49 | 89.09 | 234.69 | 0.62 | 117.19 |
| Chrome desktop JS | 54.81 → 0.71 | 55.19 → 0.78 | 66.10 → 9.30 | 275.00 → 236.11 | 1.73 → 0.66 | 205.57 → 173.82 |
| Chrome desktop Wasm | 164.21 → 0.56 | 38.09 → 0.56 | 142.06 → 76.85 | 585.71 → 314.29 | 0.81 → 0.40 | 181.93 → 173.26 |
| Firefox desktop upstream | 269.84 | 108.11 | 144.58 | 409.09 | 1.77 | 717.95 |
| Firefox desktop JS | 54.24 → 1.70 | 59.03 → 1.78 | 47.62 → 25.21 | 301.89 → 333.33 | 3.08 → 2.40 | 288.46 → 333.33 |
| Firefox desktop Wasm | 20.06 → 1.17 | 16.15 → 1.22 | 250.00 → 285.71 | 866.67 → 636.36 | 1.86 → 0.66 | 541.67 → 421.05 |
| Safari desktop upstream | 8.13 | 36.67 | 13.64 | 222.22 | 0.77 | 76.92 |
| Safari desktop JS | 17.46 → 0.60 | 18.92 → 0.65 | 21.28 → 8.23 | 229.51 → 220.59 | 1.37 → 0.53 | 121.50 → 115.70 |
| Safari desktop Wasm | 220.59 → 0.52 | 328.36 → 0.54 | 318.18 → 141.73 | 937.50 → 444.44 | 1.39 → 0.40 | 388.89 → 333.33 |
| Chrome Android upstream (Pixel 8a) | 105.56 | 355.81 | 100.00 | 4609.09 | 38.89 | 10800.00 |
| Chrome Android JS (Pixel 8a) | 251.76 → 1.66 | 280.00 → 1.71 | 168.35 → 8.64 | 583.96 → 239.33 | 3.72 → 1.40 | 709.09 → 583.33 |
| Chrome Android Wasm (Pixel 8a) | 44.37 → 0.90 | 48.82 → 0.98 | 119.83 → 88.14 | 675.00 → 425.03 | 1.35 → 0.68 | 283.00 → 251.90 |
| Firefox Android upstream (Pixel 8a) | 560.00 | 695.65 | 500.00 | 516.13 | 3.97 | 370.37 |
| Firefox Android JS (Pixel 8a) | 85.71 → 3.51 | 108.28 → 3.69 | 65.22 → 59.88 | 289.47 → 267.86 | 5.38 → 2.66 | 560.00 → 433.33 |
| Firefox Android Wasm (Pixel 8a) | 33.61 → 1.43 | 32.61 → 1.58 | 384.62 → 319.15 | 1250.00 → 866.67 | 2.23 → 1.08 | 535.71 → 520.00 |

## Design & parity

- Architecture decision: [D3 ADR 0036](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_port/doc/adr/0036-fetch-native-forms.md)
- Documented port differences: [doc/differences.md](https://github.com/artflutter/flutter_ports/blob/main/packages/flutter_d3_fetch_port/doc/differences.md)
- License: ISC (`Copyright 2016-2021 Mike Bostock`).
