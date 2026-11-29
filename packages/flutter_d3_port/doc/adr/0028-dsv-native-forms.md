# D3 ADR 0028: Native forms of d3-dsv

- Status: accepted (2026-11-29)
- Date: 2026-11-29
- Related: [D3 ADR 0007](0007-native-dart-forms.md), [D3 ADR 0008](0008-module-packages.md), [D3 ADR 0009](0009-native-spec-harness.md)

## Context

d3-dsv 3.0.1 parses and formats CSV, TSV and custom delimiters. Its row compiler
uses JavaScript `new Function`, arrays carry a `columns` property, callbacks may
change the row type, and `autoType` mutates string cells into heterogeneous values.
The standalone pure-Dart package must represent these operations statically,
without a JavaScript runtime or runtime dependencies.

## Decision

1. `flutter_d3_dsv_port` exports `d3_dsv.dart` and the equivalent package-named
   library. The five source files retain upstream names and share private helpers
   as parts of `src/index.dart`. `bin/` is excluded as non-library code.

2. `DsvRow = Map<String, String>` holds raw cells. `DsvParsedTable<T> extends
   ListBase<T>` holds mutable typed rows and `final List<String> columns`, including
   duplicate header names in input order. Growing a non-nullable table uses `add`
   or `addAll`; assigning a larger length follows Dart List rules.

3. `dsvFormat(String delimiter)` returns a `DsvFormat`. Its separator is one
   UTF-16 code unit excluding quote, CR and LF. `parse(String)` returns
   `DsvParsedTable<DsvRow>`. `parseAs<T>(String, T? Function(DsvRow, int,
   List<String>))` returns `DsvParsedTable<T>`. `parseRows(String)` returns
   `List<List<String>>`; `parseRowsAs<T>(String, T? Function(List<String>, int))`
   returns `List<T>`. Null skips a row; false and zero remain. Indices count input
   records before filtering. Header callbacks start at zero for the first data row.

4. The native row builder iterates header cells in order. Missing cells become
   empty strings, excess cells are ignored, and duplicate names take the last
   cell. Map insertion order is native Dart order, including numeric names.
   `__proto__` is an ordinary safe key. No code generation or evaluation occurs.

5. Quoting follows upstream's RFC-4180-style rules: delimiters, quotes, CR and LF
   cause output quoting; embedded quotes double; quoted newlines stay in the
   field. Input accepts LF, CR and CRLF, an optional final newline and unterminated
   final quotes. Output uses LF, as upstream does. A BOM is preserved in the first
   header or cell, as upstream does; callers can remove it before parsing.

6. `format` and `formatBody` accept `Iterable<Map<String, Object?>>` plus optional
   `List<String>` columns. `formatRows`, `formatRow` and `formatValue` accept
   heterogeneous nullable cells explicitly. This is the formatting boundary,
   where different scalar types belong in one row; generic parsing never erases
   its result type. Dates format in UTC at millisecond precision. Number text
   follows native Dart with a whole-number `.0` removed and negative zero as zero.
   Columns default to first-seen map key order. All CSV and TSV shortcuts expose
   the same signatures, including `ParseAs` and `ParseRowsAs`.

7. `autoType(DsvRow)` returns a new `Map<String, DsvValue>` without changing its
   input. `DsvValue` is sealed: `DsvNull`, `DsvBool(bool)`, `DsvNumber(double)`,
   `DsvDate(DateTime?)`, `DsvString(String)`. Null inside `DsvDate` represents an
   invalid ISO date, distinct from an empty cell. Nullable getters `asDouble`,
   `asBool`, `asDateTime`, `asString` expose matching payloads. Empty text,
   lowercase booleans, NaN, numbers and ISO dates are classified in upstream order.
   Nonmatching strings retain their original whitespace. Date-only strings are
   UTC; date-times without offsets use local time. No `dynamic` is used.

8. The UTF-16 scanner slices unquoted fields and unescapes only doubled quotes.
   Formatting scans code units and writes rows incrementally to `StringBuffer`.
   Dart exposes no buffer capacity constructor. ISO classification uses a bounded
   scanner. A retained baseline and Node vectors check the faster forms.
   Figures: `flutter_d3_dsv_port/doc/performance.md`.

## Rejected

- A mutable heterogeneous raw row: loses the parser's string-cell guarantee.
- A JS bridge or runtime row compiler: prevents portable native Dart execution.
- Silently stripping a BOM: changes upstream behavior.

## Consequences

- Converters return domain classes, records or sealed values with inferred types.
- JavaScript array mutation tests use indexed string maps as native input twins.
- Numeric-header order and `__proto__` behavior intentionally follow native maps.

## Tests

- `flutter_d3_dsv_port/test/{csv,tsv,dsv,autoType}_test.dart`
- `flutter_d3_dsv_port/test/port/{reference,faster_forms,native_api}_test.dart`
- `flutter_d3_dsv_port/test/upstream_test.dart`
- `apps/d3_demo/test/dsv_page_test.dart`
