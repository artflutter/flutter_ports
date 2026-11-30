# d3-dispatch port differences

The package follows [D3 ADR 0029](../../flutter_d3_port/doc/adr/0029-dispatch-native-forms.md).

| ID | Dart file and symbol | Upstream file@version:lines | Category | Reason | Pinning test | Re-check on bump |
|---|---|---|---|---|---|---|
| `adapt-dispatch-typed-api` | `lib/src/dispatch.dart`, `test/dispatch_test.dart` | d3-dispatch `src/dispatch.js`@v3.0.1:3-85; `test/dispatch-test.js` | adapt | `Dispatch<T>` and `DispatchCallback<T>` carry a single typed payload; records/classes replace context and varargs. Types are strings. `on` always mutates, with null/omission removing; `onGet` reads and `onRemove` removes. Invalid type names throw `ArgumentError`. Two JS-only tests retain their names and commented bodies with a divergence skip: coercing non-strings and passing a non-function. | All 36 upstream cases tracked (34 pass, 2 skips); `test/port/faster_forms_test.dart` | Recheck API and invalid-name set. |
| `adapt-dispatch-fast-forms` | `lib/src/dispatch.dart` | d3-dispatch `src/dispatch.js`@v3.0.1:16-23, 41-85 | adapt | Code-unit scan with exact ECMAScript whitespace, direct single-type lookup, compact per-type arrays, in-place ordinary mutations, tombstone and copy on active removal, captured-length indexed invocation with no allocation. Copy duplicates arrays while retaining immutable entries. | Node traces, frozen baseline twins, nested mutation tests | Compare ordering, validation atomicity, snapshot generations and copy isolation. |
