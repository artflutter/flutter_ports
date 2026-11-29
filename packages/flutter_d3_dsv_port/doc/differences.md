# d3-dsv port differences

The native forms follow [D3 ADR 0028](../../flutter_d3_port/doc/adr/0028-dsv-native-forms.md).
All source references below are d3-dsv v3.0.1.

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test |
|---|---|---|---|---|---|
| `adapt-dsv-typed-api` | `lib/src/dsv.dart` | `src/dsv.js`:7-163 | adapt | Native string maps and generic converters replace generated JS row builders; `__proto__` is an ordinary key; duplicate headers use the last cell; numeric keys retain insertion order. A table carries columns alongside its typed rows. Delimiters are validated. Formatting accepts heterogeneous nullable scalars, native number text and UTC DateTime. BOMs are preserved. | `test/port/native_api_test.dart`, `test/csv_test.dart` |
| `adapt-dsv-typed-values` | `lib/src/autoType.dart` | `src/autoType.js`:1-24 | adapt | New sealed values replace mutation of a string map. DateTime uses the native local zone; invalid ISO dates have a null payload. Raw strings preserve whitespace. | `test/autoType_test.dart`, `test/port/reference_test.dart` |
| `adapt-dsv-fast-forms` | `lib/src/dsv.dart`, `lib/src/autoType.dart` | `src/dsv.js`:73-153, `src/autoType.js`:1-20 | adapt | Single-pass UTF-16 scanner with substring slices and conditional unescaping; code-unit formatting scan; incremental output buffer; bounded ISO classifier. Measurements in performance.md. | `test/port/faster_forms_test.dart`, `test/port/reference_test.dart` |
| `harness-dsv-typed-tests` | `test/*_test.dart` | `test/{csv,tsv,dsv,autoType}-test.js` | harness | Fixtures are embedded, converters use typed records/lists, undefined is null, column coercion happens at the call site, array autoType tests use indexed maps, and DateTime tests use equivalent instants without requiring the host to be America/Los_Angeles. In-place autoType assertions instead pin source preservation. | All 136 upstream named cases |
