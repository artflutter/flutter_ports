# D3 ADR 0036: Native forms of d3-fetch

- Status: accepted (2026-12-01): its code and the tests of section Tests pass.
- Date: 2026-12-01
- Supersedes: nothing
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0028](0028-dsv-native-forms.md)

## Context

`d3-fetch` 3.0.1 wraps the browser Fetch API (`fetch`, `Response`), `DOMParser` (`xml`, `html`, `svg`), `d3-dsv` (`dsv`, `csv`, `tsv`), and browser `new Image` (`image`). Per [porting-flow.md](../porting-flow.md) §2.17 (Fetch, gate 7), library code forbids `dart:js_interop` and must compile across every Dart and Flutter platform (VM, AOT, Android, iOS, macOS, Windows, Linux, Chrome JS, and WebAssembly). A native port must also enforce strict static typing with zero `dynamic`, zero JS runtime, and offline deterministic testability via injectable HTTP clients.

## Decision

1. **Standalone package (`packages/flutter_d3_fetch_port`):** Ports `d3-fetch` 3.0.1 (ISC) as its own package (D3 ADR 0008), depending on `flutter_d3_dsv_port: ^0.1.0`, `http: ^1.6.0` (cross-platform VM + Web HTTP fetching with injectable `http.Client`), and `xml: ^7.0.1` (pure-Dart XML/SVG/XHTML parsing).
2. **100% pure Dart core (`lib/d3_fetch.dart`):** Imports zero Flutter or `dart:ui` libraries so it runs on Dart VM, AOT, dart2js, and dart2wasm. Exports:
   - `FetchRequestInit`: immutable, statically typed request configuration (`method`, `headers: Map<String, String>`, `body: FetchBody?`, `client: http.Client?`, `encoding: Encoding?`), where `sealed class FetchBody` supports `FetchBody.text`, `FetchBody.bytes`, and `FetchBody.fields` without `dynamic` or `Object?`.
   - `FetchStatusException(int statusCode, String reasonPhrase, Uri uri)`: thrown whenever `statusCode < 200 || statusCode >= 300`, matching upstream `!response.ok` rejection (`message == '$statusCode $reasonPhrase'`).
   - `D3Blob(Uint8List bytes, String contentType)`: typed binary payload replacing browser `Blob`, with `size`, `type`, `text()`, and zero-copy `slice()`.
   - `text(Uri uri, [FetchRequestInit? init]) -> Future<String>`: UTF-8 decoding (matching WHATWG Fetch, not `package:http`'s Latin-1 default), returning `''` on `204`/`205`.
   - `buffer(Uri uri, [FetchRequestInit? init]) -> Future<Uint8List>` and alias `bytes(...) -> Future<Uint8List>`: zero-copy `Uint8List` response payload, returning an empty `Uint8List` on `204`/`205`.
   - `blob(Uri uri, [FetchRequestInit? init]) -> Future<D3Blob>`: wraps response `Uint8List` and `Content-Type` header.
   - `json(Uri uri, [FetchRequestInit? init]) -> Future<Object?>` and `jsonAs<T>(Uri uri, T Function(Object? value) decode, [FetchRequestInit? init]) -> Future<T?>`: returns `null` on HTTP `204 No Content` or `205 Reset Content` (mirroring upstream `undefined`), otherwise decodes JSON directly from UTF-8 bytes.
   - `dsv`/`csv`/`tsv` returning `Future<DsvParsedTable<DsvRow>>` and `dsvAs<T>`/`csvAs<T>`/`tsvAs<T>` returning `Future<DsvParsedTable<T>>` with typed `DsvRowConverter<T>` powered by `flutter_d3_dsv_port`.
   - `xml`/`html`/`svg` returning `Future<XmlDocument>` via `package:xml`.
3. **Flutter layer (`lib/flutter_d3_fetch_port.dart`):** Re-exports `d3_fetch.dart` and adds:
   - `image(Uri uri, [FetchImageInit? init]) -> Future<ui.Image>` (ported from `src/image.js`) and `imageFromUrl(String url, [FetchImageInit? init]) -> Future<ui.Image>`, decoding fetched image bytes natively with `ui.instantiateImageCodec`.
   - `AssetBundle` loader helpers (`D3AssetBundleFetch` extension and top-level `assetText`, `assetBuffer`, `assetBlob`, `assetJson`, `assetJsonAs`, `assetCsv`, `assetCsvAs`, `assetTsv`, `assetTsvAs`, `assetDsv`, `assetDsvAs`, `assetXml`, `assetHtml`, `assetSvg`, `assetImage`) so Flutter apps can load bundled assets through the same typed parsers without HTTP.
4. **Faster forms:** Zero-copy `Uint8List` extraction in `buffer`/`blob`, single-pass fused `utf8.fuse(json)` decoding in `json`/`jsonAs`, single-pass UTF-8 decoding straight into `d3-dsv` / `XmlDocument.parse` bypassing `package:http`'s `MediaType.parse` overhead, pre-configured `DsvFormat` reuse for `,` and `\t`, and flat continuation callbacks minimizing `Future` microtask wrappers on resolved responses. Figures: `packages/flutter_d3_fetch_port/doc/performance.md`.

## Rejected

- Conditional `dart:io` / `dart:js_interop` HTTP implementations: violates AGENTS.md rule 5 (`dart:js_interop` forbidden in library code) and duplicates what `package:http` already maintains across VM, JS, and Wasm.
- Relying on `http.Response.body`: defaults to Latin-1 instead of UTF-8 when a `Content-Type` header omits `charset`, and parses `Content-Type` via `MediaType.parse` on every call.
- Returning `dynamic` from `json()` or untyped `Object` for `init`/`row` overloads: violates the repository hard typing requirement; typed `*As<T>` overloads (`jsonAs`, `dsvAs`, `csvAs`, `tsvAs`) replace JS's arity-sniffing `(input, init, row)` overload.

## Consequences

- Every test runs offline and deterministically on VM, Chrome JS, and Chrome Wasm via `package:http/testing.dart` `MockClient`.
- `html()` uses `package:xml`'s strict XML parser (suitable for XHTML and well-formed HTML fragments); callers needing permissive HTML5 tag-soup recovery can fetch via `text()` and pass the string to a dedicated HTML5 parser.
- `lib/src/image.dart` is exported only from `lib/flutter_d3_fetch_port.dart` so `lib/d3_fetch.dart` remains 100% pure Dart.

## Tests

- `packages/flutter_d3_fetch_port/test/export_test.dart`
- `packages/flutter_d3_fetch_port/test/upstream_test.dart`
- `packages/flutter_d3_fetch_port/test/port/fetch_test.dart`
- `packages/flutter_d3_fetch_port/test/port/reference_test.dart`
- `packages/flutter_d3_fetch_port/test/port/faster_forms_test.dart`
- `packages/flutter_d3_fetch_port/test/port/flutter_fetch_test.dart`
- `apps/d3_demo/test/fetch_page_test.dart`
