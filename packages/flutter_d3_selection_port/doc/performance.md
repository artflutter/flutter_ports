# d3-selection performance

Measured on 2026-12-01. All values are **nanoseconds per operation** (lower is better). Each workload warms for 150 ms, calibrates its batch size to at least 16 ms per batch (limiting timer-quantization noise on Firefox and Safari), runs 9 measured batches, and reports the median. A checksum sink consumes every result.

Three code bases execute the same 11 workloads:

- **Upstream**: pinned `third_party/d3-selection` 3.0.0 running on a minimal in-memory DOM node in Node.js or in the same browser.
- **Baseline**: frozen literal Dart baseline in `test/port/baseline_selection.dart` (`RegExp`-based CSS selector matching, two-pass `keyValues` list keyed `data()` join, unconditional `compareDocumentPosition` in `order()`, growable list merges).
- **Optimized**: the shipped `flutter_d3_selection_port` package.

Raw samples (including min, max, and runtime/user-agent strings) are archived in [benchmark_results.json](benchmark_results.json).

## Environment

- Desktop: Apple M3 Max, macOS 27.0.1 (`arm64`), Flutter `3.50.0-0.4.pre`, Dart `3.14.0-315.3.beta`, Node.js `v24.22.1`.
- Mobile native (`flutter build --release`): connected iPhone (iOS 27.3 `arm64`) and Pixel 8a (Android 17 `arm64`).
- Desktop browsers: Chrome 158, Firefox, Safari (`dart2js -O4` and `dart2wasm -O2`).
- Mobile browsers (Pixel 8a over `adb reverse`): Chrome Android and Firefox Android.

## Faster forms

1. **Zero-`RegExp` fast-path CSS selector engine**: ASCII code-unit classifier + bounded selector cache dispatches `*`, tag, `#id`, `.class`, and `tag.class` directly without `RegExp`, and parses compound, attribute, pseudo-class, and descendant/child combinators via a hand-written character scanner.
2. **Single-pass O(n) keyed `data()` join**: stores `key -> groupIndex` in a `HashMap<String, int>` and removes matched keys on the fly, eliminating the intermediate `keyValues` list allocation and the second hash-lookup pass over unmatched nodes.
3. **O(n) in-place `order()`, `sort()`, `remove()`, and `merge()`**: tracks O(1) `childIndex` per `D3Node`, skips already-ordered groups in O(n), reorders full same-parent permutations in place without repeated list shifts, compacts batch removals in one pass, and pre-allocates fixed-length merge lists.
4. **Compact lazy storage on `D3Node` & `D3SceneRenderCache`**: attributes, styles, classes (with lazy `class` attribute sync), properties, locals, and listeners allocate lazily on first use, while `D3ScenePainter` caches parsed colors, transforms, `ui.Path`s, and `TextPainter`s per `node.revision` with pre-allocated `Paint`s.

## Summary (key workloads, ns/op: baseline → optimized)

| Target | `selector.tag.100` | `selector.class.100` | `data.keyed.200` | `order.sorted.200` | `gup.cycle.100` |
|---|---:|---:|---:|---:|---:|
| Node.js upstream | 1462 | 5900 | 20062 | 15190 | 50650 |
| macOS CLI AOT | 106146 → 1194 | 121222 → 1168 | 23381 → 15119 | 1004 → 838 | 99179 → 36031 |
| macOS CLI dart2js (Node) | 28620 → 571 | 30630 → 890 | 29443 → 22813 | 731 → 616 | 68186 → 35068 |
| macOS CLI dart2wasm (Node) | 151413 → 872 | 140088 → 1121 | 25242 → 18284 | 606 → 1286 | 175589 → 40084 |
| macOS Flutter release | 90436 → 995 | 119955 → 959 | 20556 → 12984 | 853 → 769 | 123015 → 27701 |
| iOS Flutter release | 45169 → 581 | 65683 → 553 | 12759 → 7424 | 454 → 451 | 65805 → 15493 |
| Android Flutter release | 86761 → 969 | 111868 → 1139 | 23204 → 12733 | 913 → 729 | 124573 → 30671 |
| Chrome desktop JS | 14218 → 338 | 15437 → 496 | 13457 → 12121 | 535 → 461 | 34216 → 19472 |
| Chrome desktop Wasm | 75000 → 424 | 76081 → 744 | 14205 → 7836 | 488 → 369 | 91374 → 15547 |
| Firefox desktop JS | 141304 → 1562 | 87912 → 2899 | 116667 → 73826 | 2418 → 1218 | 191781 → 145038 |
| Firefox desktop Wasm | 279070 → 2783 | 340000 → 4660 | 69519 → 45576 | 1605 → 2170 | 633333 → 117647 |
| Safari desktop JS | 25316 → 383 | 21053 → 721 | 32823 → 31185 | 472 → 464 | 36496 → 23411 |
| Safari desktop Wasm | 73529 → 979 | 80000 → 1262 | 17483 → 11161 | 310 → 398 | 94675 → 21038 |
| Chrome Android JS | 33170 → 637 | 33843 → 1066 | 25232 → 21705 | 838 → 884 | 76271 → 40143 |
| Chrome Android Wasm | 141053 → 689 | 141441 → 1341 | 22924 → 13276 | 578 → 544 | 175892 → 26348 |
| Firefox Android JS | 56122 → 945 | 56391 → 2143 | 69307 → 49505 | 1897 → 803 | 174419 → 73620 |
| Firefox Android Wasm | 238095 → 1803 | 235294 → 2777 | 50360 → 27132 | 807 → 1320 | 319149 → 95238 |

## Full results

### macOS CLI AOT

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 106146 | 1194 | 88.89× |
| `selector.class.100` | 5900 | 121222 | 1168 | 103.79× |
| `selector.id.100` | 2297 | 102327 | 372 | 275.18× |
| `selector.compound.100` | 1923 | 365744 | 3076 | 118.90× |
| `data.keyed.200` | 20062 | 23381 | 15119 | 1.55× |
| `data.index.200` | 1887 | 5587 | 1463 | 3.82× |
| `order.sorted.200` | 15190 | 1004 | 838 | 1.20× |
| `order.reverse.200` | 96974 | 218779 | 2128 | 102.81× |
| `sort.200` | 120650 | 230985 | 28937 | 7.98× |
| `merge.200` | 979 | 1644 | 988 | 1.66× |
| `gup.cycle.100` | 50650 | 99179 | 36031 | 2.75× |

### macOS CLI dart2js in Node.js

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 28620 | 571 | 50.14× |
| `selector.class.100` | 5900 | 30630 | 890 | 34.40× |
| `selector.id.100` | 2297 | 29137 | 407 | 71.66× |
| `selector.compound.100` | 1923 | 85418 | 3792 | 22.53× |
| `data.keyed.200` | 20062 | 29443 | 22813 | 1.29× |
| `data.index.200` | 1887 | 3967 | 1746 | 2.27× |
| `order.sorted.200` | 15190 | 731 | 616 | 1.19× |
| `order.reverse.200` | 96974 | 96830 | 1882 | 51.46× |
| `sort.200` | 120650 | 170500 | 30641 | 5.56× |
| `merge.200` | 979 | 2400 | 851 | 2.82× |
| `gup.cycle.100` | 50650 | 68186 | 35068 | 1.94× |

### macOS CLI dart2wasm in Node.js

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 151413 | 872 | 173.62× |
| `selector.class.100` | 5900 | 140088 | 1121 | 124.97× |
| `selector.id.100` | 2297 | 136320 | 728 | 187.29× |
| `selector.compound.100` | 1923 | 271945 | 4914 | 55.35× |
| `data.keyed.200` | 20062 | 25242 | 18284 | 1.38× |
| `data.index.200` | 1887 | 7405 | 2147 | 3.45× |
| `order.sorted.200` | 15190 | 606 | 1286 | 0.47× |
| `order.reverse.200` | 96974 | 103366 | 3211 | 32.19× |
| `sort.200` | 120650 | 155859 | 94562 | 1.65× |
| `merge.200` | 979 | 939 | 1429 | 0.66× |
| `gup.cycle.100` | 50650 | 175589 | 40084 | 4.38× |

### macOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 90436 | 995 | 90.88× |
| `selector.class.100` | 5900 | 119955 | 959 | 125.04× |
| `selector.id.100` | 2297 | 92107 | 326 | 282.51× |
| `selector.compound.100` | 1923 | 339298 | 2791 | 121.58× |
| `data.keyed.200` | 20062 | 20556 | 12984 | 1.58× |
| `data.index.200` | 1887 | 5068 | 1286 | 3.94× |
| `order.sorted.200` | 15190 | 853 | 769 | 1.11× |
| `order.reverse.200` | 96974 | 202548 | 1850 | 109.47× |
| `sort.200` | 120650 | 230729 | 25058 | 9.21× |
| `merge.200` | 979 | 1450 | 756 | 1.92× |
| `gup.cycle.100` | 50650 | 123015 | 27701 | 4.44× |

### iOS Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 45169 | 581 | 77.78× |
| `selector.class.100` | 5900 | 65683 | 553 | 118.76× |
| `selector.id.100` | 2297 | 50351 | 185 | 272.35× |
| `selector.compound.100` | 1923 | 179764 | 1554 | 115.70× |
| `data.keyed.200` | 20062 | 12759 | 7424 | 1.72× |
| `data.index.200` | 1887 | 3066 | 777 | 3.94× |
| `order.sorted.200` | 15190 | 454 | 451 | 1.01× |
| `order.reverse.200` | 96974 | 161641 | 1110 | 145.63× |
| `sort.200` | 120650 | 152389 | 16704 | 9.12× |
| `merge.200` | 979 | 830 | 488 | 1.70× |
| `gup.cycle.100` | 50650 | 65805 | 15493 | 4.25× |

### Android Flutter release

| Case | Node.js desktop | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 1462 | 86761 | 969 | 89.55× |
| `selector.class.100` | 5900 | 111868 | 1139 | 98.25× |
| `selector.id.100` | 2297 | 87716 | 413 | 212.32× |
| `selector.compound.100` | 1923 | 307308 | 3353 | 91.66× |
| `data.keyed.200` | 20062 | 23204 | 12733 | 1.82× |
| `data.index.200` | 1887 | 5668 | 1554 | 3.65× |
| `order.sorted.200` | 15190 | 913 | 729 | 1.25× |
| `order.reverse.200` | 96974 | 216945 | 2178 | 99.62× |
| `sort.200` | 120650 | 243266 | 31365 | 7.76× |
| `merge.200` | 979 | 1672 | 895 | 1.87× |
| `gup.cycle.100` | 50650 | 124573 | 30671 | 4.06× |

### Chrome desktop JS

| Case | Chrome desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 859 | 14218 | 338 | 42.03× |
| `selector.class.100` | 3581 | 15437 | 496 | 31.14× |
| `selector.id.100` | 1329 | 14071 | 248 | 56.66× |
| `selector.compound.100` | 1280 | 47478 | 1994 | 23.81× |
| `data.keyed.200` | 9053 | 13457 | 12121 | 1.11× |
| `data.index.200` | 984 | 2056 | 1183 | 1.74× |
| `order.sorted.200` | 6015 | 535 | 461 | 1.16× |
| `order.reverse.200` | 59245 | 70000 | 1388 | 50.42× |
| `sort.200` | 76214 | 92566 | 22825 | 4.06× |
| `merge.200` | 524 | 1245 | 501 | 2.49× |
| `gup.cycle.100` | 26471 | 34216 | 19472 | 1.76× |

### Chrome desktop Wasm

| Case | Chrome desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 859 | 75000 | 424 | 176.68× |
| `selector.class.100` | 3581 | 76081 | 744 | 102.32× |
| `selector.id.100` | 1329 | 74537 | 450 | 165.69× |
| `selector.compound.100` | 1280 | 157000 | 2712 | 57.89× |
| `data.keyed.200` | 9053 | 14205 | 7836 | 1.81× |
| `data.index.200` | 984 | 3465 | 1501 | 2.31× |
| `order.sorted.200` | 6015 | 488 | 369 | 1.32× |
| `order.reverse.200` | 59245 | 65975 | 1950 | 33.84× |
| `sort.200` | 76214 | 107432 | 51140 | 2.10× |
| `merge.200` | 524 | 569 | 564 | 1.01× |
| `gup.cycle.100` | 26471 | 91374 | 15547 | 5.88× |

### Firefox desktop JS

| Case | Firefox desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 3839 | 141304 | 1562 | 90.46× |
| `selector.class.100` | 10373 | 87912 | 2899 | 30.33× |
| `selector.id.100` | 5698 | 71111 | 1360 | 52.28× |
| `selector.compound.100` | 5606 | 177778 | 11041 | 16.10× |
| `data.keyed.200` | 60606 | 116667 | 73826 | 1.58× |
| `data.index.200` | 3778 | 8882 | 3504 | 2.54× |
| `order.sorted.200` | 24263 | 2418 | 1218 | 1.99× |
| `order.reverse.200` | 130841 | 278689 | 3610 | 77.20× |
| `sort.200` | 164557 | 379310 | 200000 | 1.90× |
| `merge.200` | 1252 | 1502 | 1444 | 1.04× |
| `gup.cycle.100` | 108527 | 191781 | 145038 | 1.32× |

### Firefox desktop Wasm

| Case | Firefox desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 3839 | 279070 | 2783 | 100.29× |
| `selector.class.100` | 10373 | 340000 | 4660 | 72.96× |
| `selector.id.100` | 5698 | 352941 | 2561 | 137.82× |
| `selector.compound.100` | 5606 | 684211 | 14827 | 46.15× |
| `data.keyed.200` | 60606 | 69519 | 45576 | 1.53× |
| `data.index.200` | 3778 | 16427 | 9508 | 1.73× |
| `order.sorted.200` | 24263 | 1605 | 2170 | 0.74× |
| `order.reverse.200` | 130841 | 266667 | 6362 | 41.92× |
| `sort.200` | 164557 | 407407 | 220930 | 1.84× |
| `merge.200` | 1252 | 2926 | 2629 | 1.11× |
| `gup.cycle.100` | 108527 | 633333 | 117647 | 5.38× |

### Safari desktop JS

| Case | Safari desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 837 | 25316 | 383 | 66.04× |
| `selector.class.100` | 2867 | 21053 | 721 | 29.21× |
| `selector.id.100` | 1772 | 18692 | 378 | 49.47× |
| `selector.compound.100` | 1342 | 44910 | 2493 | 18.02× |
| `data.keyed.200` | 6446 | 32823 | 31185 | 1.05× |
| `data.index.200` | 827 | 2057 | 3870 | 0.53× |
| `order.sorted.200` | 5731 | 472 | 464 | 1.02× |
| `order.reverse.200` | 17751 | 42895 | 1052 | 40.79× |
| `sort.200` | 27165 | 81633 | 24712 | 3.30× |
| `merge.200` | 349 | 569 | 538 | 1.06× |
| `gup.cycle.100` | 15796 | 36496 | 23411 | 1.56× |

### Safari desktop Wasm

| Case | Safari desktop upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 837 | 73529 | 979 | 75.12× |
| `selector.class.100` | 2867 | 80000 | 1262 | 63.37× |
| `selector.id.100` | 1772 | 75472 | 862 | 87.56× |
| `selector.compound.100` | 1342 | 179775 | 4073 | 44.14× |
| `data.keyed.200` | 6446 | 17483 | 11161 | 1.57× |
| `data.index.200` | 827 | 4116 | 1677 | 2.45× |
| `order.sorted.200` | 5731 | 310 | 398 | 0.78× |
| `order.reverse.200` | 17751 | 35242 | 1708 | 20.63× |
| `sort.200` | 27165 | 73733 | 48780 | 1.51× |
| `merge.200` | 349 | 870 | 698 | 1.25× |
| `gup.cycle.100` | 15796 | 94675 | 21038 | 4.50× |

### Chrome Android JS

| Case | Chrome Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 2541 | 33170 | 637 | 52.06× |
| `selector.class.100` | 8483 | 33843 | 1066 | 31.75× |
| `selector.id.100` | 3683 | 30893 | 484 | 63.80× |
| `selector.compound.100` | 3527 | 94737 | 3977 | 23.82× |
| `data.keyed.200` | 18388 | 25232 | 21705 | 1.16× |
| `data.index.200` | 1504 | 4545 | 2097 | 2.17× |
| `order.sorted.200` | 9182 | 838 | 884 | 0.95× |
| `order.reverse.200` | 81347 | 127508 | 2929 | 43.54× |
| `sort.200` | 110000 | 169892 | 45455 | 3.74× |
| `merge.200` | 950 | 976 | 892 | 1.10× |
| `gup.cycle.100` | 52159 | 76271 | 40143 | 1.90× |

### Chrome Android Wasm

| Case | Chrome Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 2541 | 141053 | 689 | 204.71× |
| `selector.class.100` | 8483 | 141441 | 1341 | 105.48× |
| `selector.id.100` | 3683 | 138596 | 728 | 190.38× |
| `selector.compound.100` | 3527 | 292453 | 4511 | 64.83× |
| `data.keyed.200` | 18388 | 22924 | 13276 | 1.73× |
| `data.index.200` | 1504 | 6897 | 2643 | 2.61× |
| `order.sorted.200` | 9182 | 578 | 544 | 1.06× |
| `order.reverse.200` | 81347 | 84444 | 3135 | 26.94× |
| `sort.200` | 110000 | 149515 | 79883 | 1.87× |
| `merge.200` | 950 | 828 | 802 | 1.03× |
| `gup.cycle.100` | 52159 | 175892 | 26348 | 6.68× |

### Firefox Android JS

| Case | Firefox Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 2394 | 56122 | 945 | 59.36× |
| `selector.class.100` | 5761 | 56391 | 2143 | 26.32× |
| `selector.id.100` | 3390 | 55363 | 949 | 58.37× |
| `selector.compound.100` | 2863 | 128205 | 7949 | 16.13× |
| `data.keyed.200` | 37037 | 69307 | 49505 | 1.40× |
| `data.index.200` | 1851 | 7018 | 2321 | 3.02× |
| `order.sorted.200` | 16097 | 1897 | 803 | 2.36× |
| `order.reverse.200` | 95808 | 160000 | 2046 | 78.22× |
| `sort.200` | 121212 | 294118 | 155340 | 1.89× |
| `merge.200` | 927 | 1436 | 1043 | 1.38× |
| `gup.cycle.100` | 81395 | 174419 | 73620 | 2.37× |

### Firefox Android Wasm

| Case | Firefox Android upstream | Baseline | Optimized | Speedup |
|---|---:|---:|---:|---:|
| `selector.tag.100` | 2394 | 238095 | 1803 | 132.02× |
| `selector.class.100` | 5761 | 235294 | 2777 | 84.74× |
| `selector.id.100` | 3390 | 228571 | 1615 | 141.50× |
| `selector.compound.100` | 2863 | 466667 | 9659 | 48.32× |
| `data.keyed.200` | 37037 | 50360 | 27132 | 1.86× |
| `data.index.200` | 1851 | 11618 | 3079 | 3.77× |
| `order.sorted.200` | 16097 | 807 | 1320 | 0.61× |
| `order.reverse.200` | 95808 | 258065 | 3817 | 67.61× |
| `sort.200` | 121212 | 365854 | 127119 | 2.88× |
| `merge.200` | 927 | 2144 | 1917 | 1.12× |
| `gup.cycle.100` | 81395 | 319149 | 95238 | 3.35× |
