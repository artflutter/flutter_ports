# d3-dsv performance

Measured on 2026-11-29. Units are **microseconds per operation** (lower is better).
Each operation processes 1,000 rows, except that fields within a row vary by
workload. All numbers below are measured, not estimates. Raw JSON captures are in
[benchmarks/2026-11-29](benchmarks/2026-11-29/).

## Method and environments

- Host: Apple M3 Max, macOS 27.0.1, darwin-arm64; Flutter 3.50.0-0.4.pre,
  Dart 3.14.0-315.3.beta. Node.js v24.22.1 (darwin-arm64).
- Native release: Flutter `--release` builds on macOS, Pixel 8a (Android 17),
  and iPhone 17 Pro (iOS 27.3), using the same Dart workloads.
- Desktop Chrome, Firefox and Safari; Android Chrome and Firefox on the Pixel.
  Every browser runs upstream JavaScript plus baseline/optimized dart2js and
  dart2wasm. Raw JSON includes the exact user agent. Chrome and Firefox desktop
  captures are headless; Safari and mobile captures use foreground tabs.
- Warmup: 200 ms per case; seven timed batches; median ns/op divided by 1,000
  for these tables. Batch size adapts to warmup throughput. Results feed a sink.
- `parseRows.plain1000`: four unquoted fields; `parseRows.quoted1000`: quoted
  values and doubled quotes; `parse.records1000`: headers plus four fields.
  Formatting uses four string fields. Inference uses a numeric id, string name,
  ISO date and boolean. Upstream autoType receives fresh object copies because
  it mutates; Dart returns new maps with sealed values.
- The baseline ran before optimization. Its retained implementation uses
  character indexing, unconditional quote replacement, regex formatting and ISO
  classification, and mapped/joined row strings. The optimized version uses
  UTF-16 scans, substring slices, conditional quote unescaping, bounded ISO
  recognition and incremental StringBuffer writes. Dart has no capacity option
  for StringBuffer. Correctness fixes to malformed fields were applied to the
  retained baseline too; benchmark inputs are unchanged.
- This is a shared development host, with other builds/tests active during some
  captures. Scheduler, thermal and JIT variation affect the figures; these are
  observations, not universal speed guarantees. Node is a desktop reference;
  mobile-versus-desktop timings are not same-hardware language comparisons.
  Browser upstream columns provide the same-device JavaScript comparison.

## CLI: Node, native AOT, dart2js and dart2wasm

The JavaScript and Wasm CLI artifacts run under Node; browser results are separate.

| Case | Node upstream | AOT base → opt | Speedup | JS base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 104.2 | 317.0 → 105.2 | 3.01× | 108.5 → 137.0 | 0.79× | 463.1 → 112.4 | 4.12× |
| `parseRows.quoted1000` | 202.7 | 439.6 → 205.4 | 2.14× | 283.0 → 252.5 | 1.12× | 561.0 → 209.5 | 2.68× |
| `parse.records1000` | 172.7 | 448.9 → 219.1 | 2.05× | 335.4 → 447.1 | 0.75× | 557.8 → 195.0 | 2.86× |
| `formatRows.1000` | 152.6 | 481.6 → 205.4 | 2.34× | 281.4 → 106.2 | 2.65× | 283.3 → 114.7 | 2.47× |
| `format.records1000` | 196.5 | 628.4 → 300.9 | 2.09× | 473.1 → 224.9 | 2.10× | 514.1 → 335.8 | 1.53× |
| `autoType.1000` | 263.9 | 1,412.8 → 1,487.9 | 0.95× | 1,132.6 → 1,048.0 | 1.08× | 954.6 → 914.0 | 1.04× |

## Flutter native release

| Case | Node desktop reference | macOS base → opt | Speedup | Android base → opt | Speedup | iOS base → opt | Speedup |
|---|---:|---:|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 104.2 | 442.4 → 132.6 | 3.34× | 448.1 → 147.4 | 3.04× | 207.3 → 69.1 | 3.00× |
| `parseRows.quoted1000` | 202.7 | 518.7 → 255.1 | 2.03× | 540.6 → 274.7 | 1.97× | 261.9 → 134.2 | 1.95× |
| `parse.records1000` | 172.7 | 595.0 → 257.8 | 2.31× | 579.8 → 279.2 | 2.08× | 291.2 → 130.0 | 2.24× |
| `formatRows.1000` | 152.6 | 695.8 → 223.6 | 3.11× | 738.1 → 268.6 | 2.75× | 295.2 → 127.9 | 2.31× |
| `format.records1000` | 196.5 | 885.6 → 398.5 | 2.22× | 975.5 → 469.6 | 2.08× | 404.1 → 218.8 | 1.85× |
| `autoType.1000` | 263.9 | 2,076.4 → 1,513.7 | 1.37× | 1,930.8 → 1,472.4 | 1.31× | 971.8 → 735.3 | 1.32× |

## Browsers

### desktop-chrome

| Case | Upstream JS | dart2js base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 92.5 | 89.2 → 68.3 | 1.31× | 418.0 → 117.3 | 3.56× |
| `parseRows.quoted1000` | 179.0 | 196.2 → 177.8 | 1.10× | 486.4 → 195.5 | 2.49× |
| `parse.records1000` | 133.3 | 241.9 → 224.4 | 1.08× | 502.1 → 179.1 | 2.80× |
| `formatRows.1000` | 92.9 | 166.1 → 82.1 | 2.02× | 224.8 → 94.6 | 2.38× |
| `format.records1000` | 122.6 | 248.9 → 159.7 | 1.56× | 351.9 → 192.3 | 1.83× |
| `autoType.1000` | 193.4 | 830.4 → 845.9 | 0.98× | 807.4 → 745.3 | 1.08× |

### desktop-firefox

| Case | Upstream JS | dart2js base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 122.0 | 154.8 → 134.6 | 1.15× | 1,930.4 → 266.1 | 7.25× |
| `parseRows.quoted1000` | 188.6 | 201.8 → 240.1 | 0.84× | 1,731.4 → 325.4 | 5.32× |
| `parse.records1000` | 163.8 | 477.8 → 365.5 | 1.31× | 2,044.0 → 522.2 | 3.91× |
| `formatRows.1000` | 127.7 | 253.3 → 171.0 | 1.48× | 606.8 → 316.3 | 1.92× |
| `format.records1000` | 168.0 | 361.3 → 321.5 | 1.12× | 880.0 → 738.8 | 1.19× |
| `autoType.1000` | 177.0 | 1,022.9 → 1,049.8 | 0.97× | 1,780.0 → 1,733.6 | 1.03× |

### desktop-safari

| Case | Upstream JS | dart2js base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 64.1 | 92.6 → 62.5 | 1.48× | 1,470.3 → 359.6 | 4.09× |
| `parseRows.quoted1000` | 149.0 | 204.0 → 166.5 | 1.23× | 1,511.5 → 471.8 | 3.20× |
| `parse.records1000` | 83.4 | 150.0 → 117.2 | 1.28× | 1,495.8 → 423.1 | 3.53× |
| `formatRows.1000` | 93.6 | 185.5 → 77.1 | 2.41× | 189.7 → 270.4 | 0.70× |
| `format.records1000` | 136.9 | 214.5 → 169.5 | 1.27× | 345.0 → 420.2 | 0.82× |
| `autoType.1000` | 104.2 | 570.8 → 583.8 | 0.98× | 1,170.2 → 1,261.0 | 0.93× |

### mobile-chrome

| Case | Upstream JS | dart2js base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 167.0 | 170.0 → 132.6 | 1.28× | 547.7 → 200.0 | 2.74× |
| `parseRows.quoted1000` | 301.0 | 383.7 → 354.2 | 1.08× | 854.0 → 361.9 | 2.36× |
| `parse.records1000` | 203.6 | 575.1 → 567.3 | 1.01× | 710.8 → 332.1 | 2.14× |
| `formatRows.1000` | 173.0 | 322.6 → 233.7 | 1.38× | 382.5 → 161.5 | 2.37× |
| `format.records1000` | 280.7 | 534.0 → 502.7 | 1.06× | 596.0 → 344.4 | 1.73× |
| `autoType.1000` | 357.6 | 1,747.8 → 1,824.2 | 0.96× | 1,458.3 → 1,364.4 | 1.07× |

### mobile-firefox

| Case | Upstream JS | dart2js base → opt | Speedup | Wasm base → opt | Speedup |
|---|---:|---:|---:|---:|---:|
| `parseRows.plain1000` | 190.4 | 256.7 → 228.6 | 1.12× | 6,110.0 → 748.5 | 8.16× |
| `parseRows.quoted1000` | 294.8 | 345.0 → 317.7 | 1.09× | 4,825.5 → 901.5 | 5.35× |
| `parse.records1000` | 313.5 | 860.0 → 934.4 | 0.92× | 6,134.0 → 1,338.8 | 4.58× |
| `formatRows.1000` | 232.3 | 507.3 → 346.6 | 1.46× | 1,038.8 → 982.5 | 1.06× |
| `format.records1000` | 326.2 | 829.8 → 713.5 | 1.16× | 1,388.4 → 1,018.7 | 1.36× |
| `autoType.1000` | 298.8 | 1,920.8 → 2,153.6 | 0.89× | 3,541.7 → 3,344.0 | 1.06× |

## Reproduction

Run these direct commands from the package directory with the documented SDK:

```text
dart run tool/bench/run_bench.dart /tmp/dsv-base node,aot,js,wasm baseline
dart run tool/bench/run_bench.dart /tmp/dsv-opt node,aot,js,wasm
python3 tool/bench/browser_server.py --baseline /tmp/dsv-base/build --optimized /tmp/dsv-opt/build --output /tmp/dsv-browser
```

Open `http://localhost:8769/run?label=desktop-chrome`, changing the label per
browser. For Android use `adb reverse tcp:8769 tcp:8769` and the same localhost
address. The page runs five variants and saves each result with its user agent.

For native builds, prepare a new isolated app:

```text
python3 tool/bench/prepare_native.py /tmp/dsv-native
```

From that new directory, run `flutter build macos --release`,
`flutter build apk --release`, or `flutter build ios --release`. Install and run
on the intended device. The host runs baseline and optimized variants, prints
`BENCH` JSON and `DSV_NATIVE_DONE`, and saves `dsv-results.txt` in its temporary
directory. `BENCH_HOST` optionally selects the result server's LAN address for
iOS. Local result capture does not depend on network permission. On iOS, retrieve
`tmp/dsv-results.txt` using `devicectl device copy from` with the app's data
container. Keep the phone foregrounded until both variants finish.

The benchmark does not ship in the pub archive. Re-run correctness twins and
Node vectors before interpreting speed changes.
