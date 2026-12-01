# d3-fetch performance

Measured on 2026-12-01. All values are **microseconds per operation (µs/op)** (lower is better). Each workload warms for 150 ms, calibrates its batch size to at least 16 ms per batch (limiting timer-quantization noise on Firefox and Safari), runs 9 measured batches against an in-memory mock HTTP client / mock `fetch` with identical pre-encoded payloads, and reports the median. A checksum sink consumes every result.

Three code bases execute the same 11 workloads:

- **Upstream**: pinned `third_party/d3-fetch` 3.0.1 (with `third_party/d3-dsv` 3.0.1) in Node.js or in the same browser (`xml.200` is `n/a` in Node.js, which lacks `DOMParser`, and measured via native `DOMParser` in all browsers).
- **Baseline**: the first literal native Dart port, frozen in `test/port/baseline_fetch.dart` (`http.Response.fromStream`, defensive `Uint8List.fromList` copies, two-pass `utf8.decode` + `jsonDecode`, fresh `dsvFormat(delimiter)` per call, multi-layer `async`/`await`).
- **Optimized**: the shipped `flutter_d3_fetch_port` package.

Raw samples (including min, max, and runtime/user-agent strings in ns/op) are archived in [benchmark_results.json](benchmark_results.json).

## Environment

- Desktop: Apple M3 Max, macOS 27.0.1 (`arm64`), Flutter `3.50.0-0.4.pre`, Dart `3.14.0-315.3.beta`, Node.js `v24.22.1`.
- Mobile native (`flutter build --release`): connected iPhone (iOS 27.3 `arm64`) and Pixel 8a (Android 17 `arm64`).
- Desktop browsers: Chrome 158, Firefox 161, Safari 27.0.1 (`dart2js -O4` and `dart2wasm -O2`).
- Mobile browsers (Pixel 8a over `adb reverse`): Chrome Android and Firefox Android.

## Faster forms

1. **Zero-copy single-chunk stream extraction (`readStreamZeroCopy`)**: bypasses `http.Response.fromStream` + `ByteStream.toBytes()` (`Uint8List.fromList`), returning the underlying `Uint8List` with zero copies for single-chunk responses in `buffer`, `bytes`, `blob`, `text`, `json`, `csv`, `tsv`, `dsv`, and `xml`.
2. **Single-pass fused `utf8.fuse(json)` on AOT/Wasm + native `TextDecoder`/`JSON.parse` on dart2js**: parses JSON directly from UTF-8 bytes without allocating an intermediate UTF-16 `String` on AOT/Wasm, while preserving V8/SpiderMonkey/JSC native decoding on dart2js, with monomorphic `utf8BomOffset` BOM skipping.
3. **Single-pass UTF-8 decoding + pre-configured `DsvFormat` reuse**: reuses static `_csvFormat` and `_tsvFormat` singletons and decodes UTF-8 directly via `const Utf8Decoder()`, bypassing `package:http` `MediaType.parse` overhead.
4. **Flat `.then` continuations & `204`/`205` short-circuiting**: eliminates nested `async`/`await` state machines and drains empty `204`/`205` responses without allocating buffers or invoking decoders.

## Summary (key workloads, µs/op: baseline → optimized)

| Target | `buffer.64k` | `blob.64k` | `text.64k` | `json.1000` | `json.204` | `csv.500` |
|---|---:|---:|---:|---:|---:|---:|
| Node.js upstream | 32.73 | 44.08 | 16.15 | 441.88 | 0.48 | 132.01 |
| macOS CLI AOT | 133.94 → 1.33 | 124.46 → 1.40 | 76.49 → 37.40 | 1365.14 → 548.93 | 2.11 → 0.99 | 308.15 → 258.69 |
| macOS CLI dart2js (Node) | 48.77 → 0.87 | 41.15 → 1.15 | 33.08 → 8.23 | 389.03 → 349.98 | 1.82 → 0.79 | 229.82 → 253.37 |
| macOS CLI dart2wasm (Node) | 73.47 → 0.80 | 74.56 → 0.89 | 223.30 → 92.80 | 935.35 → 476.88 | 1.57 → 0.69 | 322.00 → 221.19 |
| macOS Flutter release | 118.45 → 1.02 | 79.47 → 0.97 | 50.36 → 30.93 | 788.24 → 451.82 | 1.47 → 0.86 | 176.32 → 166.01 |
| iOS Flutter release | 66.71 → 0.57 | 64.45 → 0.58 | 29.18 → 19.03 | 416.18 → 267.49 | 0.91 → 0.53 | 107.68 → 106.52 |
| Android Flutter release | 273.29 → 1.32 | 297.60 → 1.34 | 60.14 → 40.52 | 745.36 → 547.66 | 1.65 → 1.11 | 215.95 → 209.03 |
| Chrome desktop upstream | 116.91 | 123.49 | 89.09 | 234.69 | 0.62 | 117.19 |
| Chrome desktop JS | 54.81 → 0.71 | 55.19 → 0.78 | 66.10 → 9.30 | 275.00 → 236.11 | 1.73 → 0.66 | 205.57 → 173.82 |
| Chrome desktop Wasm | 164.21 → 0.56 | 38.09 → 0.56 | 142.06 → 76.85 | 585.71 → 314.29 | 0.81 → 0.40 | 181.93 → 173.26 |
| Firefox desktop upstream | 269.84 | 108.11 | 144.58 | 409.09 | 1.77 | 717.95 |
| Firefox desktop JS | 54.24 → 1.70 | 59.03 → 1.78 | 47.62 → 25.21 | 301.89 → 333.33 | 3.08 → 2.40 | 288.46 → 333.33 |
| Firefox desktop Wasm | 20.06 → 1.17 | 16.15 → 1.22 | 250.00 → 285.71 | 866.67 → 636.36 | 1.86 → 0.66 | 541.67 → 421.05 |
| Safari desktop upstream | 8.13 | 36.67 | 13.64 | 222.22 | 0.77 | 76.92 |
| Safari desktop JS | 17.46 → 0.60 | 18.92 → 0.65 | 21.28 → 8.23 | 229.51 → 220.59 | 1.37 → 0.53 | 121.50 → 115.70 |
| Safari desktop Wasm | 220.59 → 0.52 | 328.36 → 0.54 | 318.18 → 141.73 | 937.50 → 444.44 | 1.39 → 0.40 | 388.89 → 333.33 |
| Chrome Android upstream | 105.56 | 355.81 | 100.00 | 4609.09 | 38.89 | 10800.00 |
| Chrome Android JS | 251.76 → 1.66 | 280.00 → 1.71 | 168.35 → 8.64 | 583.96 → 239.33 | 3.72 → 1.40 | 709.09 → 583.33 |
| Chrome Android Wasm | 44.37 → 0.90 | 48.82 → 0.98 | 119.83 → 88.14 | 675.00 → 425.03 | 1.35 → 0.68 | 283.00 → 251.90 |
| Firefox Android upstream | 560.00 | 695.65 | 500.00 | 516.13 | 3.97 | 370.37 |
| Firefox Android JS | 85.71 → 3.51 | 108.28 → 3.69 | 65.22 → 59.88 | 289.47 → 267.86 | 5.38 → 2.66 | 560.00 → 433.33 |
| Firefox Android Wasm | 33.61 → 1.43 | 32.61 → 1.58 | 384.62 → 319.15 | 1250.00 → 866.67 | 2.23 → 1.08 | 535.71 → 520.00 |

## Full results

### macOS CLI AOT

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 3.39 | 1.99 | 1.71× |
| `text.64k` | 16.15 | 76.49 | 37.40 | 2.05× |
| `buffer.64k` | 32.73 | 133.94 | 1.33 | 100.99× |
| `blob.64k` | 44.08 | 124.46 | 1.40 | 89.22× |
| `json.small` | 4.13 | 4.15 | 2.19 | 1.89× |
| `json.1000` | 441.88 | 1365.14 | 548.93 | 2.49× |
| `json.204` | 0.48 | 2.11 | 0.99 | 2.13× |
| `csv.500` | 132.01 | 308.15 | 258.69 | 1.19× |
| `csvAs.500` | 148.94 | 319.68 | 231.25 | 1.38× |
| `tsv.500` | 144.57 | 296.20 | 240.04 | 1.23× |
| `xml.200` | n/a | 715.83 | 661.14 | 1.08× |

### macOS CLI dart2js in Node.js

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 3.39 | 1.08 | 3.13× |
| `text.64k` | 16.15 | 33.08 | 8.23 | 4.02× |
| `buffer.64k` | 32.73 | 48.77 | 0.87 | 56.30× |
| `blob.64k` | 44.08 | 41.15 | 1.15 | 35.92× |
| `json.small` | 4.13 | 3.84 | 1.88 | 2.04× |
| `json.1000` | 441.88 | 389.03 | 349.98 | 1.11× |
| `json.204` | 0.48 | 1.82 | 0.79 | 2.31× |
| `csv.500` | 132.01 | 229.82 | 253.37 | 0.91× |
| `csvAs.500` | 148.94 | 274.67 | 259.33 | 1.06× |
| `tsv.500` | 144.57 | 218.21 | 255.02 | 0.86× |
| `xml.200` | n/a | 1437.00 | 1071.50 | 1.34× |

### macOS CLI dart2wasm in Node.js

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 2.55 | 2.69 | 0.95× |
| `text.64k` | 16.15 | 223.30 | 92.80 | 2.41× |
| `buffer.64k` | 32.73 | 73.47 | 0.80 | 91.71× |
| `blob.64k` | 44.08 | 74.56 | 0.89 | 84.12× |
| `json.small` | 4.13 | 3.28 | 1.86 | 1.76× |
| `json.1000` | 441.88 | 935.35 | 476.88 | 1.96× |
| `json.204` | 0.48 | 1.57 | 0.69 | 2.27× |
| `csv.500` | 132.01 | 322.00 | 221.19 | 1.46× |
| `csvAs.500` | 148.94 | 288.84 | 199.59 | 1.45× |
| `tsv.500` | 144.57 | 334.73 | 254.49 | 1.32× |
| `xml.200` | n/a | 1131.30 | 1092.71 | 1.04× |

### macOS Flutter release

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 2.48 | 1.44 | 1.72× |
| `text.64k` | 16.15 | 50.36 | 30.93 | 1.63× |
| `buffer.64k` | 32.73 | 118.45 | 1.02 | 115.81× |
| `blob.64k` | 44.08 | 79.47 | 0.97 | 81.75× |
| `json.small` | 4.13 | 2.66 | 1.83 | 1.45× |
| `json.1000` | 441.88 | 788.24 | 451.82 | 1.74× |
| `json.204` | 0.48 | 1.47 | 0.86 | 1.71× |
| `csv.500` | 132.01 | 176.32 | 166.01 | 1.06× |
| `csvAs.500` | 148.94 | 182.24 | 174.42 | 1.04× |
| `tsv.500` | 144.57 | 160.35 | 179.17 | 0.89× |
| `xml.200` | n/a | 511.31 | 503.32 | 1.02× |

### iOS Flutter release

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 1.26 | 0.83 | 1.52× |
| `text.64k` | 16.15 | 29.18 | 19.03 | 1.53× |
| `buffer.64k` | 32.73 | 66.71 | 0.57 | 116.39× |
| `blob.64k` | 44.08 | 64.45 | 0.58 | 110.44× |
| `json.small` | 4.13 | 1.67 | 1.10 | 1.52× |
| `json.1000` | 441.88 | 416.18 | 267.49 | 1.56× |
| `json.204` | 0.48 | 0.91 | 0.53 | 1.71× |
| `csv.500` | 132.01 | 107.68 | 106.52 | 1.01× |
| `csvAs.500` | 148.94 | 114.34 | 112.09 | 1.02× |
| `tsv.500` | 144.57 | 108.40 | 111.01 | 0.98× |
| `xml.200` | n/a | 311.33 | 310.51 | 1.00× |

### Android Flutter release

| Case | Node.js upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 8.50 | 2.43 | 1.81 | 1.35× |
| `text.64k` | 16.15 | 60.14 | 40.52 | 1.48× |
| `buffer.64k` | 32.73 | 273.29 | 1.32 | 207.26× |
| `blob.64k` | 44.08 | 297.60 | 1.34 | 222.56× |
| `json.small` | 4.13 | 3.12 | 2.33 | 1.34× |
| `json.1000` | 441.88 | 745.36 | 547.66 | 1.36× |
| `json.204` | 0.48 | 1.65 | 1.11 | 1.49× |
| `csv.500` | 132.01 | 215.95 | 209.03 | 1.03× |
| `csvAs.500` | 148.94 | 224.96 | 219.55 | 1.02× |
| `tsv.500` | 144.57 | 222.81 | 210.22 | 1.06× |
| `xml.200` | n/a | 575.22 | 580.26 | 0.99× |

### Chrome desktop (dart2js -O4)

| Case | Chrome desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 6.06 | 3.63 | 1.12 | 3.25× |
| `text.64k` | 89.09 | 66.10 | 9.30 | 7.10× |
| `buffer.64k` | 116.91 | 54.81 | 0.71 | 76.89× |
| `blob.64k` | 123.49 | 55.19 | 0.78 | 70.40× |
| `json.small` | 6.84 | 3.80 | 1.45 | 2.62× |
| `json.1000` | 234.69 | 275.00 | 236.11 | 1.16× |
| `json.204` | 0.62 | 1.73 | 0.66 | 2.63× |
| `csv.500` | 117.19 | 205.57 | 173.82 | 1.18× |
| `csvAs.500` | 128.33 | 243.94 | 221.11 | 1.10× |
| `tsv.500` | 115.22 | 201.25 | 188.11 | 1.07× |
| `xml.200` | 254.39 | 753.40 | 737.50 | 1.02× |

### Chrome desktop (dart2wasm -O2)

| Case | Chrome desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 6.06 | 1.63 | 1.17 | 1.39× |
| `text.64k` | 89.09 | 142.06 | 76.85 | 1.85× |
| `buffer.64k` | 116.91 | 164.21 | 0.56 | 293.82× |
| `blob.64k` | 123.49 | 38.09 | 0.56 | 68.41× |
| `json.small` | 6.84 | 2.27 | 1.18 | 1.93× |
| `json.1000` | 234.69 | 585.71 | 314.29 | 1.86× |
| `json.204` | 0.62 | 0.81 | 0.40 | 2.03× |
| `csv.500` | 117.19 | 181.93 | 173.26 | 1.05× |
| `csvAs.500` | 128.33 | 200.00 | 182.93 | 1.09× |
| `tsv.500` | 115.22 | 188.51 | 169.57 | 1.11× |
| `xml.200` | 254.39 | 559.14 | 568.18 | 0.98× |

### Firefox desktop (dart2js -O4)

| Case | Firefox desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 122.14 | 7.82 | 1.95 | 4.02× |
| `text.64k` | 144.58 | 47.62 | 25.21 | 1.89× |
| `buffer.64k` | 269.84 | 54.24 | 1.70 | 31.88× |
| `blob.64k` | 108.11 | 59.03 | 1.78 | 33.12× |
| `json.small` | 83.87 | 5.91 | 3.79 | 1.56× |
| `json.1000` | 409.09 | 301.89 | 333.33 | 0.91× |
| `json.204` | 1.77 | 3.08 | 2.40 | 1.28× |
| `csv.500` | 717.95 | 288.46 | 333.33 | 0.87× |
| `csvAs.500` | 384.62 | 340.43 | 300.00 | 1.13× |
| `tsv.500` | 295.45 | 700.00 | 290.91 | 2.41× |
| `xml.200` | 764.71 | 2500.00 | 3000.00 | 0.83× |

### Firefox desktop (dart2wasm -O2)

| Case | Firefox desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 122.14 | 2.89 | 4.18 | 0.69× |
| `text.64k` | 144.58 | 250.00 | 285.71 | 0.88× |
| `buffer.64k` | 269.84 | 20.06 | 1.17 | 17.09× |
| `blob.64k` | 108.11 | 16.15 | 1.22 | 13.22× |
| `json.small` | 83.87 | 3.64 | 2.10 | 1.73× |
| `json.1000` | 409.09 | 866.67 | 636.36 | 1.36× |
| `json.204` | 1.77 | 1.86 | 0.66 | 2.84× |
| `csv.500` | 717.95 | 541.67 | 421.05 | 1.29× |
| `csvAs.500` | 384.62 | 666.67 | 437.50 | 1.52× |
| `tsv.500` | 295.45 | 473.68 | 600.00 | 0.79× |
| `xml.200` | 764.71 | 2400.00 | 1700.00 | 1.41× |

### Safari desktop (dart2js -O4)

| Case | Safari desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 2.34 | 3.31 | 0.98 | 3.39× |
| `text.64k` | 13.64 | 21.28 | 8.23 | 2.59× |
| `buffer.64k` | 8.13 | 17.46 | 0.60 | 29.28× |
| `blob.64k` | 36.67 | 18.92 | 0.65 | 29.19× |
| `json.small` | 2.39 | 2.22 | 1.15 | 1.93× |
| `json.1000` | 222.22 | 229.51 | 220.59 | 1.04× |
| `json.204` | 0.77 | 1.37 | 0.53 | 2.57× |
| `csv.500` | 76.92 | 121.50 | 115.70 | 1.05× |
| `csvAs.500` | 66.08 | 130.00 | 126.13 | 1.03× |
| `tsv.500` | 67.26 | 107.14 | 104.48 | 1.03× |
| `xml.200` | 393.94 | 615.38 | 600.00 | 1.03× |

### Safari desktop (dart2wasm -O2)

| Case | Safari desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 2.34 | 2.55 | 1.08 | 2.37× |
| `text.64k` | 13.64 | 318.18 | 141.73 | 2.24× |
| `buffer.64k` | 8.13 | 220.59 | 0.52 | 427.39× |
| `blob.64k` | 36.67 | 328.36 | 0.54 | 602.70× |
| `json.small` | 2.39 | 3.76 | 1.31 | 2.86× |
| `json.1000` | 222.22 | 937.50 | 444.44 | 2.11× |
| `json.204` | 0.77 | 1.39 | 0.40 | 3.50× |
| `csv.500` | 76.92 | 388.89 | 333.33 | 1.17× |
| `csvAs.500` | 66.08 | 444.44 | 372.09 | 1.19× |
| `tsv.500` | 67.26 | 421.05 | 340.91 | 1.24× |
| `xml.200` | 393.94 | 928.57 | 818.18 | 1.13× |

### Chrome Android (dart2js -O4)

| Case | Chrome Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 21.37 | 6.79 | 2.44 | 2.78× |
| `text.64k` | 100.00 | 168.35 | 8.64 | 19.48× |
| `buffer.64k` | 105.56 | 251.76 | 1.66 | 151.60× |
| `blob.64k` | 355.81 | 280.00 | 1.71 | 163.74× |
| `json.small` | 28.21 | 7.98 | 3.07 | 2.60× |
| `json.1000` | 4609.09 | 583.96 | 239.33 | 2.44× |
| `json.204` | 38.89 | 3.72 | 1.40 | 2.66× |
| `csv.500` | 10800.00 | 709.09 | 583.33 | 1.22× |
| `csvAs.500` | 10800.00 | 700.05 | 607.69 | 1.15× |
| `tsv.500` | 7650.00 | 691.67 | 559.30 | 1.24× |
| `xml.200` | 12800.00 | 1500.00 | 1520.20 | 0.99× |

### Chrome Android (dart2wasm -O2)

| Case | Chrome Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 21.37 | 2.47 | 1.64 | 1.50× |
| `text.64k` | 100.00 | 119.83 | 88.14 | 1.36× |
| `buffer.64k` | 105.56 | 44.37 | 0.90 | 49.30× |
| `blob.64k` | 355.81 | 48.82 | 0.98 | 49.81× |
| `json.small` | 28.21 | 3.71 | 1.74 | 2.13× |
| `json.1000` | 4609.09 | 675.00 | 425.03 | 1.59× |
| `json.204` | 38.89 | 1.35 | 0.68 | 1.98× |
| `csv.500` | 10800.00 | 283.00 | 251.90 | 1.12× |
| `csvAs.500` | 10800.00 | 250.00 | 249.04 | 1.00× |
| `tsv.500` | 7650.00 | 233.84 | 264.42 | 0.88× |
| `xml.200` | 12800.00 | 872.73 | 928.57 | 0.94× |

### Firefox Android (dart2js -O4)

| Case | Firefox Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 388.89 | 10.17 | 4.46 | 2.28× |
| `text.64k` | 500.00 | 65.22 | 59.88 | 1.09× |
| `buffer.64k` | 560.00 | 85.71 | 3.51 | 24.41× |
| `blob.64k` | 695.65 | 108.28 | 3.69 | 29.38× |
| `json.small` | 202.90 | 8.81 | 4.93 | 1.79× |
| `json.1000` | 516.13 | 289.47 | 267.86 | 1.08× |
| `json.204` | 3.97 | 5.38 | 2.66 | 2.02× |
| `csv.500` | 370.37 | 560.00 | 433.33 | 1.29× |
| `csvAs.500` | 459.46 | 521.74 | 500.00 | 1.04× |
| `tsv.500` | 461.54 | 457.14 | 437.50 | 1.04× |
| `xml.200` | 1062.50 | 3000.00 | 3000.00 | 1.00× |

### Firefox Android (dart2wasm -O2)

| Case | Firefox Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `text.small` | 388.89 | 4.60 | 3.16 | 1.45× |
| `text.64k` | 500.00 | 384.62 | 319.15 | 1.21× |
| `buffer.64k` | 560.00 | 33.61 | 1.43 | 23.51× |
| `blob.64k` | 695.65 | 32.61 | 1.58 | 20.68× |
| `json.small` | 202.90 | 5.76 | 3.55 | 1.62× |
| `json.1000` | 516.13 | 1250.00 | 866.67 | 1.44× |
| `json.204` | 3.97 | 2.23 | 1.08 | 2.07× |
| `csv.500` | 370.37 | 535.71 | 520.00 | 1.03× |
| `csvAs.500` | 459.46 | 555.56 | 571.43 | 0.97× |
| `tsv.500` | 461.54 | 533.33 | 538.46 | 0.99× |
| `xml.200` | 1062.50 | 1833.33 | 2000.00 | 0.92× |

