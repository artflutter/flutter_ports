# Brush performance

Two sets of figures, with Flutter 3.50.0-0.4.pre / Dart 3.14.0-315.3.beta:

- 2026-12-02, the command-line matrix with the method below: macOS 27 arm64
  Dart AOT, and dart2js, dart2wasm and the JavaScript kernels in Node.js
  v24.22.1 darwin-arm64. Two runs; the raw lines are in
  `benchmarks/cli-2026-12-02/run-1/` and `run-2/`. They measure the package at
  commit 145a75c3, before the changes of the sections from
  [Event gate](#event-gate) on, which have their own figures.
- 2026-12-01, browsers and devices with the old method, not run again: see
  the last benchmark section. The old command-line figures of that day
  (`benchmarks/aot-*.jsonl`, `js-*.jsonl`, `wasm-*.jsonl` and `node.jsonl`)
  are replaced by the 2026-12-02 runs.

## Forms

Before implementation optimization, a nested-list resize microbenchmark on
Dart 3.13.7 ran
1,000,000 updates per batch: 50,097 / 8,317 / 17,577 / 6,517 / 6,747 / 3,836 µs
(six JIT batches, including warmup). This exploratory result is not compared to
the full controller below because it excludes dispatch, hit testing and input
state. Its source is `tool/bench/exploratory_baseline.dart`.
The reproducible paired baseline freezes the same state machine with
eager immutable snapshots and an allocating selected-index filtering pass in
`test/support/baseline`. The optimized form keeps lazy snapshots, scalar double
bounds and a single unboxed filtering pass. Twins exercise 200 randomized inputs.

## Workloads

Each workload has its own brush with the selection (20, 20, 80, 80) in the
extent (0, 0, 100, 100), and both forms get the same inputs.

The overlay painter retains its Paint objects and draws rectangles with
`drawRect` ([Overlay painting](#overlay-painting)).

| Workload | What it measures |
|---|---|
| `resize.pointer` | 1,024 `handlePointerMove` calls on the south-east handle of a brush with no listener. x and y step from 30 to 93, then start again at 30, so each move changes the selection. With no listener, `_emit` returns at once: no snapshot, no event, no dispatch. |
| `resize.pointer.controller` | The same moves with the listener set that `D3BrushController` installed before it became a change listener of the behavior (`start.flutter brush.flutter end.flutter`), the path of an app with start, brush and end listeners, and a listener that counts. Each move builds the snapshot and a `BrushEvent` and dispatches it. |
| `resize.pointer.endOnly` | The same moves with one `end` listener. At commit 145a75c3, each move still built the snapshot and the event, and the dispatch found no `brush` listener; since the [event gate](#event-gate), a move builds neither. |
| `hitTest.grid` | 1,024 `hitTest` calls on a 32 × 32 grid from -10 to 110.125 on both axes: outside the extent, the overlay, the selection and the eight handles. |
| `filter.random.2400` | One `filterInto` call over 2,400 points with random coordinates in [0, 100) (a 32-bit linear congruential generator, seed 42); 856 points are selected. The figures are nanoseconds per point. |

None of the workloads has the rest of the Flutter path: `D3BrushView` also
makes a `BrushInput` for each pointer move when the behavior has an event
listener ([Pointer move feed of the Flutter view](#pointer-move-feed-of-the-flutter-view)),
and the gesture arena, `notifyListeners` and the frame come on top.

## Method

`tool/bench/run_bench.dart cli|web|native <output-directory>` builds the
matrix. JS is dart2js `-O4`, Wasm is `-O2`, native apps use `--release`. The
runner (`bench_runner.dart`, and the same rules in `brush_bench.mjs`):

1. measures the step of the clock: the median of five full steps of
   `Stopwatch.elapsedTicks` (`performance.now()` in the JavaScript kernels);
2. records the result of the first call as `check`;
3. warms each workload for 300 ms;
4. doubles the batch from one call until one timed batch lasts at least 50 ms
   and 200 clock steps, so one step is at most 0.5 % of a batch;
5. times nine batches and reports the median, min and max per operation, the
   batch size, the clock step, `steps` (the shortest batch in clock steps) and
   `valid`, false when a batch lasted fewer than 100 clock steps.

The `cli` mode fails when a workload gives another `check` on another target
or in the other form, so the JavaScript kernels and both Dart forms compute
the same results. In the 2026-12-02 runs, each line is valid; the clock steps
were 0.042 µs (AOT), 1 to 2 µs (dart2js and dart2wasm in Node.js) and
0.25 to 0.29 µs (`performance.now()` in Node.js). The two forms run in
separate processes, the baseline first. The `web` mode serves its pages with
`Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy`, for a browser
that gives a finer clock to a cross-origin isolated page; no browser run has
used it yet. The floor of 200 clock steps holds with any clock.

## Results, 2026-12-02 command line

Median nanoseconds per operation (per point for the filter), run 1 / run 2.

| Runtime | Workload | Baseline | Optimized | Speedup |
|---|---|---:|---:|---:|
| macOS Dart AOT | resize.pointer | 10.63 / 10.37 | 6.68 / 6.62 | 1.59× / 1.57× |
| macOS Dart AOT | resize.pointer.controller | 28.50 / 28.04 | 27.30 / 27.08 | 1.04× / 1.04× |
| macOS Dart AOT | resize.pointer.endOnly | 22.56 / 23.39 | 22.44 / 22.45 | 1.01× / 1.04× |
| macOS Dart AOT | hitTest.grid | 5.36 / 5.65 | 5.43 / 5.47 | 0.99× / 1.03× |
| macOS Dart AOT | filter.random.2400 | 4.50 / 4.42 | 1.84 / 1.85 | 2.44× / 2.40× |
| Node dart2js | resize.pointer | 11.86 / 11.37 | 8.33 / 8.34 | 1.42× / 1.36× |
| Node dart2js | resize.pointer.controller | 21.43 / 20.03 | 22.55 / 22.35 | 0.95× / 0.90× |
| Node dart2js | resize.pointer.endOnly | 18.18 / 18.24 | 18.85 / 18.74 | 0.96× / 0.97× |
| Node dart2js | hitTest.grid | 3.34 / 3.36 | 3.38 / 3.32 | 0.99× / 1.01× |
| Node dart2js | filter.random.2400 | 3.63 / 3.74 | 2.45 / 2.44 | 1.48× / 1.53× |
| Node dart2wasm | resize.pointer | 9.49 / 9.28 | 5.05 / 5.09 | 1.88× / 1.82× |
| Node dart2wasm | resize.pointer.controller | 24.88 / 25.82 | 27.25 / 27.71 | 0.91× / 0.93× |
| Node dart2wasm | resize.pointer.endOnly | 23.92 / 24.80 | 26.49 / 27.21 | 0.90× / 0.91× |
| Node dart2wasm | hitTest.grid | 4.27 / 4.30 | 4.25 / 4.33 | 1.00× / 0.99× |
| Node dart2wasm | filter.random.2400 | 3.33 / 3.37 | 2.02 / 2.01 | 1.65× / 1.68× |

What the figures show:

- Resize without listeners: the optimized form is 1.57× to 1.59× faster on
  AOT, 1.36× to 1.42× on dart2js and 1.82× to 1.88× on dart2wasm. This holds
  only for a brush with no listener.
- Resize with start, brush and end listeners, the listeners of
  `D3BrushController` at commit 145a75c3 (it is now a change listener of the
  behavior and builds no event, see
  [Pointer move feed of the Flutter view](#pointer-move-feed-of-the-flutter-view)):
  each move makes a `BrushEvent` that holds the selection, so both forms make
  a snapshot at each move. The optimized form is 1.04× faster on AOT and slower
  on dart2js (0.90× to 0.95×) and dart2wasm (0.91× to 0.93×). One binary of
  both forms in the order baseline, optimized, optimized, baseline gave on
  dart2js 20.08 / 20.07 ns against 22.87 / 23.77 ns (16 % slower on the mean),
  and on dart2wasm 25.57 / 24.45 ns against 25.58 / 26.08 ns (3 % slower on
  the mean). An `end` listener alone gave the same picture before the
  [event gate](#event-gate).
- Hit testing: both forms run the same comparisons; no difference.
- Filtering: the baseline collects the selected indexes in a growable list
  and then writes the mask; the optimized form writes the mask in one pass.
  On random points it is 2.40× to 2.44× faster on AOT, 1.48× to 1.53× on
  dart2js and 1.65× to 1.68× on dart2wasm.

## JavaScript kernels

`tool/bench/brush_bench.mjs` runs three kernels with the inputs and the timing
rules above. None is an end-to-end upstream brush.

- `resize.pointer` is the `move()` arithmetic of d3-brush v3.0.0
  `src/brush.js` (lines 432-490) for one mouse pointer on the se handle. It
  makes a new selection array at each move, as upstream does. It leaves out
  `redraw()` (SVG attribute writes) and the emit, which upstream runs at each
  move with or without listeners. It compares with the Dart `resize.pointer`
  (no listener) as arithmetic only.
- `hitTest.grid` and `filter.random.2400` are JavaScript transcriptions of
  `BrushBehavior.hitTest` and `BrushBehavior.filterInto` of the port at commit
  145a75c3; on these inputs the later forms give the same `check`.
  Upstream has neither: the browser hit-tests the SVG rects of the brush, and
  d3-brush has no batch filter. They compare V8 with the Dart compilers on the
  same arithmetic, not the port with upstream.

Behavioral parity is a separate test: it runs the pinned modules in jsdom
(`tool/reference/generate_reference.mjs`).

| Node.js v24.22.1 kernel | Run 1 median [min, max] ns | Run 2 median [min, max] ns |
|---|---:|---:|
| resize.pointer | 25.26 [24.99, 27.47] | 25.72 [24.89, 27.73] |
| hitTest.grid | 2.46 [2.41, 2.48] | 2.47 [2.44, 2.51] |
| filter.random.2400 | 2.05 [2.03, 2.08] | 2.03 [2.01, 2.06] |

The kernels of 2026-12-01 did other work (a one-axis, four-region hit test
and two clamps for a resize); their figures are dropped. The browser files
`benchmarks/*-upstream.json` hold those old kernels.

## Browsers and devices, 2026-12-01 run (old method)

These rows were not run again. They used the old suite and runner:

- `resize.pointer` with no listener, with x and y from 30 to 129 on a
  100 × 100 extent, so 29 of each 100 moves left the selection unchanged and
  returned early;
- `hitTest` on the diagonal x = y, 0 to 119;
- `filter.2400` on periodic coordinates (`i * 37 % 101`), which a branch
  predictor partly learns: with the selection of that suite (20, 20, 53, 53),
  the optimized AOT filter cost 1.35 to 1.38 ns per point on these and 1.56
  to 1.57 ns on random points (one binary, two rounds);
- 150 ms of warm-up and batches sized from the warm-up average to about 16 ms,
  with no check of the clock step, and pages without cross-origin isolation.

None of the rows has a listener: the resize speedups below are the
no-listener case, not the Flutter path (see the 2026-12-02 results). Median
[min, max] ns per operation (per point for the filter).

Native release apps and Chrome:

| Runtime | Case | Baseline median [min, max] ns | Optimized median [min, max] ns | Speedup |
|---|---|---:|---:|---:|
| macOS Flutter release | resize.pointer | 13.59 [12.53, 15.03] | 9.30 [8.96, 9.90] | 1.46× |
| macOS Flutter release | hitTest | 10.54 [10.02, 14.32] | 10.90 [9.63, 31.37] | 0.97× |
| macOS Flutter release | filter.2400 | 3.76 [3.61, 3.88] | 1.95 [1.89, 2.11] | 1.93× |
| Pixel 8a Flutter release | resize.pointer | 14.98 [14.15, 17.00] | 9.05 [9.01, 9.15] | 1.66× |
| Pixel 8a Flutter release | hitTest | 9.11 [8.98, 9.17] | 9.20 [9.03, 9.39] | 0.99× |
| Pixel 8a Flutter release | filter.2400 | 2.94 [2.93, 2.94] | 1.64 [1.63, 1.68] | 1.79× |
| iPhone Flutter release | resize.pointer | 6.60 [6.57, 6.63] | 4.78 [4.61, 4.94] | 1.38× |
| iPhone Flutter release | hitTest | 4.91 [4.73, 5.04] | 4.89 [4.85, 4.92] | 1.00× |
| iPhone Flutter release | filter.2400 | 1.71 [1.50, 1.78] | 0.94 [0.90, 1.01] | 1.82× |
| Chrome desktop js | resize.pointer | 11.75 [11.19, 17.66] | 8.20 [8.09, 8.57] | 1.43× |
| Chrome desktop js | hitTest | 3.83 [3.77, 4.01] | 3.70 [3.62, 4.00] | 1.03× |
| Chrome desktop js | filter.2400 | 2.25 [2.20, 2.35] | 2.27 [2.12, 2.57] | 0.99× |
| Chrome desktop wasm | resize.pointer | 10.65 [10.08, 10.79] | 6.68 [6.63, 6.72] | 1.59× |
| Chrome desktop wasm | hitTest | 6.63 [6.58, 6.91] | 6.30 [6.22, 6.39] | 1.05× |
| Chrome desktop wasm | filter.2400 | 2.71 [2.56, 3.32] | 1.52 [1.50, 1.52] | 1.78× |
| Chrome Android js | resize.pointer | 24.41 [24.24, 24.93] | 18.72 [18.37, 18.85] | 1.30× |
| Chrome Android js | hitTest | 14.07 [13.96, 14.07] | 13.99 [13.90, 14.08] | 1.01× |
| Chrome Android js | filter.2400 | 4.59 [4.56, 4.76] | 3.97 [3.92, 4.03] | 1.15× |
| Chrome Android wasm | resize.pointer | 13.45 [13.13, 14.11] | 7.47 [7.31, 15.85] | 1.80× |
| Chrome Android wasm | hitTest | 9.13 [8.95, 9.31] | 9.04 [8.93, 9.16] | 1.01× |
| Chrome Android wasm | filter.2400 | 3.10 [3.08, 3.12] | 1.89 [1.88, 1.94] | 1.64× |

Safari and Firefox: the clocks of these pages were coarse. In most rows the
median, min and max fall on whole clock steps, 5 to 19 steps a batch (for
example 7 / 7 / 8 steps in the Safari js baseline filter), so one step is 5 %
to 20 % of a batch. Two Firefox desktop rows have a batch timed at 0
(min 0.00). Do not read these rows as the speed of the code:

| Runtime | Case | Baseline median [min, max] ns | Optimized median [min, max] ns | Speedup |
|---|---|---:|---:|---:|
| Firefox desktop js | resize.pointer | 157.51 [63.00, 598.54] | 43.86 [32.32, 152.37] | 3.59× |
| Firefox desktop js | hitTest | 27.90 [21.46, 150.24] | 27.67 [24.41, 681.97] | 1.01× |
| Firefox desktop js | filter.2400 | 15.67 [5.39, 46.02] | 7.72 [0.00, 15.43] | 2.03× |
| Firefox desktop wasm | resize.pointer | 260.42 [48.83, 11235.89] | 53.99 [23.48, 82.16] | 4.82× |
| Firefox desktop wasm | hitTest | 51.40 [0.00, 154.19] | 36.54 [18.27, 95.42] | 1.41× |
| Firefox desktop wasm | filter.2400 | 8.10 [5.89, 47.85] | 6.54 [4.90, 14.71] | 1.24× |
| Safari desktop js | resize.pointer | 15.65 [11.48, 46.95] | 11.59 [11.59, 12.28] | 1.35× |
| Safari desktop js | hitTest | 8.16 [7.07, 9.24] | 8.14 [7.60, 9.23] | 1.00× |
| Safari desktop js | filter.2400 | 1.39 [1.39, 1.59] | 1.86 [1.74, 1.98] | 0.75× |
| Safari desktop wasm | resize.pointer | 6.78 [6.26, 9.39] | 4.85 [4.53, 5.17] | 1.40× |
| Safari desktop wasm | hitTest | 5.42 [5.42, 6.50] | 5.31 [4.93, 6.06] | 1.02× |
| Safari desktop wasm | filter.2400 | 2.13 [1.98, 2.28] | 2.03 [1.90, 2.41] | 1.05× |
| Firefox Android js | resize.pointer | 34.39 [32.09, 36.68] | 19.88 [18.55, 19.88] | 1.73× |
| Firefox Android js | hitTest | 16.82 [14.72, 17.87] | 15.96 [14.89, 17.02] | 1.05× |
| Firefox Android js | filter.2400 | 3.18 [2.97, 3.39] | 3.02 [2.82, 3.23] | 1.05× |
| Firefox Android wasm | resize.pointer | 14.00 [12.14, 16.81] | 10.45 [9.75, 11.14] | 1.34× |
| Firefox Android wasm | hitTest | 13.13 [11.49, 13.13] | 12.46 [10.90, 12.46] | 1.05× |
| Firefox Android wasm | filter.2400 | 3.94 [3.66, 4.22] | 2.54 [2.54, 2.71] | 1.55× |

Browser versions and the raw lines are in `benchmarks/*.json`; the iPhone ran
iOS 27.3, the Pixel 8a Android 17.

## Event gate

`_emit` builds a selection snapshot and an event only for an event type with a
listener. The brush keeps the listener names of each type by the typename rules
of Dispatch, and one bit for each type with a name. The earlier form kept one
map of typenames for all three types: an `end` listener alone made each changed
pointer move build a `brush` event for no listener, and a removal by a namespace
such as `.` could keep a key that Dispatch no longer held.

Measured 2026-12-02 on macOS 27 arm64. The workload is `resize.pointer` of the
suite of that time: 1,024 moves of the south-east handle, 29 of each 100 with no change. The
earlier form is the package at commit 145a75c3. Dart AOT runs both forms in one
binary in the order earlier, new, new, earlier. dart2js `-O4` runs each form in
its own Node.js v24.22.1 process, in the same order: in one process, the shared
Dispatch code made the figures of the second form depend on the first. Each
figure is the median of 9 batches of at least 40 ms after 300 ms of warm-up.

| Runtime | Listeners | Earlier form (ns per move) | Gate per type (ns per move) |
|---|---|---:|---:|
| macOS Dart AOT | none | 6.42, 6.55 | 6.09, 6.08 |
| macOS Dart AOT | `end` only | 18.06, 18.16 | 6.23, 6.15 |
| macOS Dart AOT | `start`, `brush` and `end` (the Flutter controller) | 22.89, 23.08 | 23.25, 23.02 |
| macOS Dart AOT | `brush`, then removed with `.` | 17.89, 17.95 | 6.10, 6.13 |
| Node dart2js | none | 7.51, 7.15 | 7.27, 7.39 |
| Node dart2js | `end` only | 15.26, 15.50 | 7.39, 7.15 |
| Node dart2js | `start`, `brush` and `end` (the Flutter controller) | 19.55, 20.03 | 16.69, 16.45 |
| Node dart2js | `brush`, then removed with `.` | 15.26, 15.97 | 7.27, 7.15 |

A set of names for each type with `Set.isEmpty` as the gate cost 6.58 to
6.67 ns with no listener in the same AOT binary, where the bit test cost 5.98
to 6.28 ns.

## Modifier keys

The move step follows brush.js as written: a handle clamps its `dx` and then
adds it, and the step keeps `dx`, `dy` and `w1`, `n1`, `e1` and `s1` for the
Alt and Space keys. This is a parity change, and it costs time on the VM.

Measured 2026-12-02 on macOS 27 arm64 with no listener: 1,024 moves of the
south-east handle, as `resize.pointer`. The earlier form is the package with
the [event gate](#event-gate). Dart AOT runs both forms in one binary, 4 rounds in the order
earlier, new, new, earlier, each sample 20,480,000 moves; the figure is the
median of 8 samples, for each of 2 runs. dart2js `-O4` and dart2wasm `-O2` run
each form in its own Node.js v24.22.1 process, the median of 8 samples of
4,096,000 moves, 2 runs of each form.

| Runtime | Earlier form (ns per move) | Upstream move step (ns per move) |
|---|---:|---:|
| macOS Dart AOT | 5.46, 5.52 | 6.87, 6.87 |
| Node dart2js | 7.93, 7.81 | 7.57, 7.32 |
| Node dart2wasm | 5.13, 5.04 | 5.13, 5.05 |

`@pragma('vm:prefer-inline')` on the move step took the AOT figure from 7.35 to
6.95 ns in the same binary. The six stores of the kept values cost nothing in
isolation. The upstream handle formula costs about 0.4 ns. The rest appears when
the key handlers that call the move step are live code; with the same hot path
and no key handlers, the AOT figure is 5.9 ns.

## Moves and the shared lifecycle

The moves follow d3-transition and the `Emitter` of brush.js (row
`adapt-brush-transition`): a move checks its selection once, a timed move
waits for the next frame, and a counter shares one lifecycle between the
gesture and the moves. The earlier form read a snapshot of the old selection
and set the selection three times in each move. This is a parity change; the
pointer move path has no change.

Measured 2026-12-02 on macOS 27 arm64 with Dart AOT, both forms in one binary.
The earlier form is the package with the [modifier keys](#modifier-keys). Each figure is the median
of 8 samples of 4,000,000 operations, 4 rounds in the order earlier, new, new,
earlier, for each of 2 runs. A move alternates two selections with no duration;
a gesture is a pointer down on the selection, one pointer move and a pointer up.

| Operation | Listeners | Earlier form (ns) | Shared lifecycle (ns) |
|---|---|---:|---:|
| move | none | 24.70, 24.72 | 11.84, 11.92 |
| move | `start`, `brush` and `end` | 97.87, 93.07 | 79.94, 83.14 |
| gesture | none | 17.56, 17.58 | 18.60, 18.84 |
| gesture | `start`, `brush` and `end` | 63.58, 62.92 | 69.63, 65.51 |

## Hit test and the selection of a gesture

The hit test takes the rects that brush.js draws, the handles first: they
reach `handleSize / 2` past the selection, also outside the extent, and a
rect of zero size gets no hit. A box test on the selection grown by
`handleSize / 2` comes before the handle tests, and the size test of the
selection runs only when there are no handles: a form with the size tests on
each path took 8.3 ns on dart2js. The move step keeps the selection of `started()` in brush.js,
four stores in each step that finds a selection, so that a step after a
listener clears the selection compares with that one. This is a parity
change, and it costs time on the web.

Measured 2026-12-03 on macOS 27 arm64 with no listener: `resize.pointer`
(1,024 moves of the south-east handle) and `hitTest` (1,024 points of the
diagonal from 0 to 119 on the selection [20, 20, 80, 80]). The earlier form is
the package with the [shared lifecycle](#moves-and-the-shared-lifecycle). Dart AOT runs both forms in one binary, 4
rounds in the order earlier, new, new, earlier, each sample 20,480,000
operations; the figure is the median of 8 samples, for each of 2 runs.
dart2js `-O4` and dart2wasm `-O2` run each form in its own Node.js v24.22.1
process, the median of 8 samples of 20,480,000 operations, 2 runs of each form.

| Runtime | Case | Earlier form (ns) | New form (ns) |
|---|---|---:|---:|
| macOS Dart AOT | move | 7.10, 6.95 | 7.23, 7.02 |
| macOS Dart AOT | hitTest | 7.06, 7.00 | 5.47, 5.72 |
| Node dart2js | move | 7.54, 8.01 | 8.33, 8.45 |
| Node dart2js | hitTest | 4.74, 4.88 | 4.05, 4.15 |
| Node dart2wasm | move | 5.18, 5.11 | 5.85, 5.72 |
| Node dart2wasm | hitTest | 6.05, 5.93 | 4.71, 4.85 |

## Batch filter

`filterInto` tests the presence of a selection and the mode once, before the
points: with no selection it fills the mask with 0, and each mode has its own
loop, which reads each coordinate that it tests once and adds the mask byte to
the count. The earlier form tested the presence and the mode at each point and
read each coordinate twice. The masks and the counts are the same
(`test/port/faster_forms_test.dart`).

The suite case `filter.2400` of that time scanned points with a period of
101, which the branch predictor learns: the earlier loop took 1.46 and 1.50 ns
per point on them with Dart AOT, and 1.71 and 1.67 ns on random points; with
dart2wasm, 2.05 and 2.00 ns against 2.18 and 2.22 ns. The figures below come
from a case of 2,400 seeded Park-Miller points in [0, 100), the same doubles
in each runtime and in `brush_bench.mjs`. The suite now has
`filter.random.2400` in place of both cases ([Workloads](#workloads)).

Measured 2026-12-03 on macOS 27 arm64 with these random points and the
selection of the suite at its filter case, [20, 20, 53, 53] ([20, 53] for an
axis brush). The earlier form is the package with the
[hit test of this section](#hit-test-and-the-selection-of-a-gesture). Dart AOT runs
both forms in one binary, 4 rounds in the order earlier, new, new, earlier,
each sample 9,600,000 points; the figure is the median of 8 samples, for each
of 2 runs. dart2js `-O4` and dart2wasm `-O2` run each form in its own Node.js
v24.22.1 process, and dart2js also in the JavaScriptCore shell of macOS, with
the same samples, 2 runs of each form.

| Runtime | Mode | Earlier form (ns per point) | Loop per mode (ns per point) |
|---|---|---:|---:|
| macOS Dart AOT | xy | 1.71, 1.67 | 1.43, 1.39 |
| macOS Dart AOT | x | 1.43, 1.43 | 1.10, 1.07 |
| macOS Dart AOT | y | 1.90, 1.88 | 1.11, 1.10 |
| macOS Dart AOT | no selection | 0.83, 0.83 | 0.56, 0.56 |
| Node dart2js | xy | 2.97, 2.94 | 1.77, 1.80 |
| Node dart2js | x | 2.64, 2.61 | 1.12, 1.15 |
| Node dart2js | y | 2.62, 2.68 | 1.14, 1.20 |
| Node dart2js | no selection | 1.14, 1.15 | 0.47, 0.46 |
| Node dart2wasm | xy | 2.18, 2.22 | 1.71, 1.67 |
| Node dart2wasm | x | 1.94, 1.97 | 1.13, 1.13 |
| Node dart2wasm | y | 2.14, 2.21 | 1.14, 1.13 |
| Node dart2wasm | no selection | 1.18, 1.12 | 0.46, 0.46 |
| JavaScriptCore dart2js | xy | 1.79, 1.76 | 1.65, 1.64 |
| JavaScriptCore dart2js | x | 1.66, 1.64 | 1.37, 1.38 |
| JavaScriptCore dart2js | y | 1.92, 1.88 | 1.38, 1.38 |
| JavaScriptCore dart2js | no selection | 1.14, 0.84 | 0.29, 0.29 |

A loop with one index `j` and the reads `points[2 * j]` and
`points[2 * j + 1]` gave the same figures on dart2js and dart2wasm. With Dart
AOT, the two shapes moved by up to 0.3 ns with the code layout of the binary,
in both directions. A test with `&` on four 0 or 1 values in place of `&&` was
slower with Dart AOT. In the same JavaScriptCore shell, the frozen baseline
took 3.72 and 3.67 ns per point in xy mode: the Safari desktop row of the
summary, where the baseline was faster, does not repeat there. Safari itself
was not run again. The filter rows of the tables above are the earlier loop:
on random points in the 2026-12-02 table, on the periodic points in the
2026-12-01 tables.

## Pointer move feed of the Flutter view

Measured 2026-12-02 on macOS 27 arm64 with Flutter 3.50.0-0.4.pre / Dart
3.14.0-315.3.beta. The view once built a `BrushInput` for each pointer move with
the four `HardwareKeyboard` modifier getters (eight scans of the pressed keys),
and `D3BrushController` listened through Dispatch, so each move also built a
selection snapshot and a `BrushEvent`. Now the view reads the modifiers at the
pointer down and at key events, the controller is a change listener of the
behavior, and a move builds a `BrushInput` only when the app has an event
listener (`hasListeners`).

| Target | Case | Before (ns/move) | After (ns/move) |
|---|---|---:|---:|
| Dart AOT, one binary, ABBA batches of 1,000,000 moves | input feed and core move | 118.1 / 117.5 | 13.9 / 13.9 |
| Dart AOT, same binary | after, with an app `brush` listener | | 34.5 / 33.6 |
| `flutter test` (JIT, debug), old and new runs in ABBA order | `GestureBinding.handlePointerEvent` of 200,000 moves | 702.2 / 672.4 | 479.8 / 487.9 |

Each cell gives two runs: the median of the batches of a side for AOT (six
before and after, three with a listener), and the second timed round of each
process for `flutter test`. The AOT kernel emulates the
pressed-key map of `HardwareKeyboard` with a `LinkedHashMap` of `==` keys and no
key held, the cheapest case of the old form; both sides count a notification in
place of `notifyListeners`. The `flutter test` figures include the hit-test
path, the gesture arena and the controller notification.

### Cursor region in the pointer path (2026-12-03)

The mouse cursors of `D3BrushView` made each mouse move slower. For each mouse
move, Flutter hit-tests the whole tree again (`MouseTracker`, for the cursors
and the enter and exit events). The cursor region is a `MouseRegion` in the
overlay `Stack` child, and a `RenderStack` pushes the offset of each child, so
the region and the child of the view each built a new `Matrix4` at each move;
the region also put one annotation into the map that `MouseTracker` builds
for each move.

A bisect on the VM found the step (`flutter test`, JIT with asserts, 400
batches of 1,024 moves through `GestureBinding.handlePointerEvent` into a
600 x 300 view, 2 runs per tree, a shared machine with a load average of 8):

| Tree | Mean ns per move, 2 runs |
|---|---|
| 145a75c3, before the changes of this file | 4,810 / 4,908 |
| The input path, the view lifecycle and the painter, without the core changes (76ccf7fe) | 4,559 / 5,128 |
| The same on the core changes (c80129b7) | 4,511 / 4,703 |
| With the cursors and the extent from the view size (6b8ff1b0) | 5,433 / 5,404 |
| 5a136927 | 5,109 / 5,122 |
| 0837e6a8, before this change | 5,109 / 6,376 |

A second round on 0837e6a8 took one part out at a time (measurement only):
5,161 / 5,096 as it is, 4,790 / 4,734 without the `MouseRegion`. Without the
per-move `_cursorAt`, the `_selectionChanged` listener or the size render
object in the hit-test path, the time did not move. A CPU
profile of the Chrome JavaScript build (one run per side, 100 µs sampling,
about 676,000 moves) put the extra time of the series in the hit test of
`MouseTracker`: `Matrix4` copies for the stack offsets (+254 ms), the walk
into the overlay (+127 ms), garbage collection (+91 ms) and the annotation
map (about +150 ms).

The view now hit-tests the child and the overlay of its stack with no offset
push (both sit at the origin of the stack), and the stack adds no hit-test
entry of its own. The view adds the accepted pointer to the gesture arena from
its own `Listener`, with no `RawGestureDetector` (two hit-test entries fewer),
and sets the cursor only when the region under the mouse changes. The cursor
region stays: its annotation map is the cost of the cursors.

Chrome 158 on an Apple M3 Max, profile `--wasm` builds of the pointer driver
`.handover/d3-brush-review-2026-12-02/perf/codex/scripts/profile_pointer_codex.dart`
(one `D3BrushView` of 600 x 300 with the default style, 1,024 moves through
`GestureBinding.handlePointerEvent` per frame, 60 warm-up frames and 600
measured frames), a new browser profile for each run, the runs in the order
before, top, after, after, top, before. "Before" is 145a75c3, "top" the series
before this change. Dispatch is the time of the 1,024 moves of a frame, per
move: the mean of all moves, and the p95 of the frames. Means of 2 runs:

| Renderer | Measure | Before | Top | After |
|---|---|---:|---:|---:|
| CanvasKit (dart2js) | dispatch mean, µs per move | 10.09 | 11.28 | 10.07 |
| CanvasKit (dart2js) | dispatch p95, µs per move | 15.04 | 17.42 | 15.04 |
| CanvasKit (dart2js) | build p50 / p95, ms | 8.93 / 15.76 | 10.07 / 18.20 | 9.01 / 15.82 |
| CanvasKit (dart2js) | frame rate, fps | 90.6 | 81.5 | 90.4 |
| skwasm | dispatch mean, µs per move | 2.55 | 2.79 | 2.24 |
| skwasm | dispatch p95, µs per move | 4.15 | 4.41 | 2.52 |
| skwasm | build p50 / p95, ms | 2.63 / 4.46 | 2.67 / 4.74 | 2.47 / 2.79 |
| web Impeller | dispatch mean, µs per move | 2.77 | 3.02 | 2.36 |
| web Impeller | dispatch p95, µs per move | 4.67 | 4.81 | 2.62 |
| web Impeller | build p50 / p95, ms | 2.86 / 5.01 | 2.89 / 5.13 | 2.62 / 2.90 |

On CanvasKit the view is back at the time of 145a75c3 (0.998 times the mean,
the same p95); with dart2wasm it is faster than at 145a75c3 (0.88 and 0.85
times the mean, 0.61 and 0.56 times the p95). The frame rate of skwasm and
web Impeller is 120 fps on all sides. The raster p95 of web Impeller
(2.11 ms before, 2.58 ms at the top and after) comes from the series before
this change, not from the pointer path.

The demo page of [Demo frame timing](#demo-frame-timing) does not move the
mouse, so this change does not run in its frames. The same builds of it, in
the same order, gave these means of 2 runs, ms (CanvasKit: 4 runs of the top
and after, two rounds):

| Renderer | Build p50, top / after | Build p95, top / after | Raster p50, top / after | Raster p95, top / after |
|---|---:|---:|---:|---:|
| CanvasKit | 0.90 / 0.92 | 1.14 / 1.17 | 2.36 / 2.39 | 2.60 / 2.63 |
| skwasm | 0.69 / 0.68 | 0.84 / 0.85 | 2.34 / 2.47 | 2.74 / 2.76 |
| web Impeller | 1.14 / 1.06 | 1.51 / 1.52 | 0.96 / 0.87 | 2.03 / 1.97 |

The runs of a side spread by up to 7 % on these pages, so the two sides do
not differ. The raw files are in `.handover/d3-brush-review-2026-12-02/perf/claude-ptr/`.

## Overlay painting

Measured 2026-12-02 on macOS 27 arm64 (Apple M3 Max) with Flutter
3.50.0-0.4.pre / Dart 3.14.0-315.3.beta. `D3BrushPainter` drew each rectangle
as a wide line with `drawRawPoints`: the fill, the outline as four lines, and
four opaque handle bars. It now draws the selection with two `drawRect` calls,
a fill and a stroke, and paints no handles by default, as upstream.

One app runs both forms in ABBA order, two rounds, so each side has four runs.
"Record" is one frame with one overlay (`PictureRecorder`, the draws,
`endRecording`), 200,000 frames a run. "toImage" is `Picture.toImage` of one
1000 x 1000 picture of 400 overlays, the median of 15 images a run. "Fill and
outline" draws the same anti-aliased fill and outline in both forms; "default
look" compares the old default (fill, outline, four handle bars) with the new
one (fill and outline with crisp edges). The runs of a side are in run order.

| Target | Case | drawRawPoints form | drawRect form |
|---|---|---|---|
| macOS profile, Impeller (Metal) | record, fill and outline (ns/frame) | 2085 / 2123 / 2127 / 2138 | 1928 / 1930 / 2053 / 2093 |
| macOS profile, Impeller (Metal) | toImage, fill and outline (ms) | 1.58 / 1.47 / 1.49 / 1.59 | 0.63 / 0.63 / 0.63 / 0.66 |
| macOS profile, Impeller (Metal) | record, default look (ns/frame) | 3155 / 3350 / 3397 / 3375 | 1936 / 1955 / 2037 / 2081 |
| macOS profile, Impeller (Metal) | toImage, default look (ms) | 9.12 / 3.06 / 3.03 / 2.92 | 0.75 / 0.61 / 0.58 / 0.57 |
| Chrome 158 headless, CanvasKit (dart2js release) | record, fill and outline (ns/frame) | 4663 / 4573 / 4719 / 4735 | 4645 / 4525 / 4575 / 4717 |
| Chrome 158 headless, CanvasKit (dart2js release) | toImage, fill and outline (ms) | 7.50 / 6.70 / 6.70 / 7.00 | 6.60 / 6.40 / 6.00 / 6.20 |
| Chrome 158 headless, CanvasKit (dart2js release) | record, default look (ns/frame) | 10086 / 10136 / 10252 / 10364 | 4715 / 4774 / 4729 / 4783 |
| Chrome 158 headless, CanvasKit (dart2js release) | toImage, default look (ms) | 7.90 / 8.20 / 8.50 / 7.80 | 6.10 / 6.20 / 6.60 / 6.20 |

`drawRect` is not slower than `drawRawPoints` for the same fill and outline:
the record is equal on CanvasKit and a few percent faster on Impeller, and the
raster is faster on both (Impeller about 2.4 times for 400 overlays). The first
default-look run on Impeller (9.12 ms) includes a first-use cost. Chrome used
the Metal adapter of the GPU. Two rounds give a weak interval: read these as a
direction. The probe source is outside the package
(`.handover/d3-brush-review-2026-12-02/probes/fix/u3-painter-style/`).

## Demo frame timing

`apps/d3_demo/tool/profile_brush.dart` drives every brush of the demo page
through the brush state machine for 660 frames: since 2026-12-02 the scatter
brush and the x brush of the overview, before that one brush shared by both
plots. It calls `handlePointerMove` on the behavior of each
`D3BrushController` of the page from a frame callback: the change listener of
the controller runs, but no pointer event passes through `D3BrushView`. The
first 60 frames warm caches. Both charts have 2,400 points. A frame
is over budget when either Flutter build or raster duration exceeds the budget.
This excludes OS compositor and input-device latency, and does not guarantee
every possible interaction is jank-free. Captured frames vary slightly because
engine timing batches arrive asynchronously. The rows below are the page of
2026-12-01, with the shared brush.

| Target, profile mode | Frames | Build p50 / p95 µs | Raster p50 / p95 µs | Over 16,667 µs | Over 8,333 µs |
|---|---:|---:|---:|---:|---:|
| macOS / Metal Impeller | 591 | 652 / 894 | 527 / 604 | 0 | 0 |
| Pixel 8a / Vulkan Impeller | 596 | 2,655 / 3,680 | 2,651 / 3,588 | 0 | 0 |

### Demo page: one filter pass per brush event (2026-12-02)

The page of 2026-12-01 scanned the 2,400 points three times per frame (the
readout and both plot painters, with `contains`), wrote each point into two
full-length buffers with the excluded copy parked at -10000, and submitted both
buffers. Its readout changed width with each move, so the page, the Scaffold,
the chips and the buttons laid out and painted again. The page now runs one
`filterInto` pass for the plot whose brush moved, compacts the selected points
to the front of a retained `Float32List`, draws the base points once in a
static layer, and keeps each readout behind a fixed-size repaint boundary.
`apps/d3_demo/test/brush_page_test.dart` pins the counts of the first three
rows. The Dart figures come from one AOT binary that runs the old and the new
point work alternately (four legs each, 20,000 events per leg).

| Measure, 30 moves of a scatter drag | Before | After |
|---|---:|---:|
| Render objects painted per move | 120 | 6 (2 are the cursor region of the brush view and its `IgnorePointer`, which pass the paint through) |
| Points given to `drawRawPoints` per frame | 9,600 | 125 mean, 263 max |
| Point scans per brush event | 3 | 1 (0 at a start or end that moves nothing) |
| Dart point work per event, macOS AOT, 2 runs, µs | 70.4–72.9 | 7.6–8.0 |

One macOS profile binary held both pages and ran the legs old, new, new, old
with the drive above (2 runs, Metal Impeller, a shared machine with a load
average of 4 to 8). Ranges are over the four legs of each side.

| Page | Build p50 / p95 µs | Raster p50 / p95 µs |
|---|---:|---:|
| Shared brush, parked points | 515–574 / 966–1,012 | 439–482 / 909–937 |
| One filter pass, retained layers | 493–584 / 880–925 | 484–525 / 906–919 |

On macOS the frame times stay within the noise of these runs: the fixed cost
of a frame hides the point work, so no frame-time gain is claimed.

### Demo page: each point drawn once (2026-12-03)

The page of 2026-12-02 kept every point in a static layer and drew the
selected points again in a layer above it. The web renderers raster each layer
in each frame, so each selected point was rastered twice, and in Chrome on
CanvasKit the raster time rose above that of the page of 2026-12-01. Two
builds of that page, each with one change, found the cause (CanvasKit, 2 runs
per side, raster p50): a static layer without the selected points took it from
2.85–2.91 to 2.18 ms, and one layer with the same double drawing left it at
2.87 before and 2.91–2.92 ms after. The page now draws each plot in one layer:
the unselected points, then the selected points, each point once and with no
parked copy. The one `filterInto` pass of a brush event writes both lists.
`apps/d3_demo/test/brush_page_test.dart` pins one `drawRawPoints` call of the
unselected and one of the selected scatter points for each move of a drag.

Chrome 158 on an Apple M3 Max, profile `--wasm` build, a new browser profile
for each run, 60 warm-up frames and 600 measured frames of the drive of
`tool/profile_brush.dart`, the legs A, B, B, A for each pair of pages (2 runs
of the old pages, 4 of the new one). Means of the runs, ms:

| Renderer | Page | Build p50 / p95 | Raster p50 / p95 |
|---|---|---:|---:|
| CanvasKit | 2026-12-01 | 1.12 / 1.36 | 2.54 / 2.75 |
| CanvasKit | 2026-12-02 | 0.94 / 1.19 | 2.92 / 3.29 |
| CanvasKit | 2026-12-03 | 0.97 / 1.21 | 2.25 / 2.52 |
| skwasm | 2026-12-01 | 0.80 / 0.98 | 2.92 / 3.40 |
| skwasm | 2026-12-02 | 0.69 / 0.85 | 2.88 / 3.27 |
| skwasm | 2026-12-03 | 0.71 / 0.85 | 2.34 / 2.68 |
| web Impeller | 2026-12-01 | 0.96 / 1.60 | 0.75 / 1.78 |
| web Impeller | 2026-12-02 | 0.85 / 1.40 | 0.78 / 1.79 |
| web Impeller | 2026-12-03 | 0.89 / 1.42 | 0.68 / 1.58 |

The Dart point work per brush event of the AOT binary above (four legs of
each page per run, 2 runs) is 71.6–74.2 µs on the page of 2026-12-01,
7.7–8.1 µs on that of 2026-12-02 and 10.1–10.5 µs now: the compaction writes
all 2,400 points, not only the selected ones.

### Demo page: lazy per-frame filter pass (2026-12-03)

In the 2026-12-03 page above, `_BrushedPoints.update` ran `filterInto` and
compacted all 2,400 points synchronously inside the `D3BrushController`
listener, so it executed inside `GestureBinding.handlePointerEvent` on every
pointer move. When an input device delivers multiple moves before a frame
pumps, the page repeated the full 2,400-point filter and compaction for each
move.

`_BrushedPoints` now marks the plot dirty and notifies its point layer and
readout once (`markDirty`); additional moves before the frame only record the
latest `BrushBehavior`. The first reader in the frame (readout build or point
painter) runs a single lazy `_sync` pass (`filterInto` + compaction) only if
the selection bounds changed since the last pass. `apps/d3_demo/test/brush_page_test.dart`
pins that five moves before one pump run exactly one filter pass and moving
away and back to the same bounds before a pump runs none, while keeping the
existing 6-render-object repaint isolation unchanged.

Measured 2026-12-03 on Pixel 8a (`akita`, Android 17, 120 Hz, Vulkan Impeller,
Flutter `3.50.0-0.4.pre` profile mode), 2 runs per side in symmetric 3-way
ABCCBA order (`BASE` `145a75c3`, `SERIES` `5a136927`/`0837e6a8`, `FIX`):

| Driver & metric (Pixel 8a, 120 Hz, 2 runs) | BASE | SERIES | FIX | FIX / SERIES | FIX / BASE |
|---|---:|---:|---:|---:|---:|
| Demo profile (600 frames): `build_p50_us` | 2910 / 2952 | 2866 / 3061 | 2986 / 3008 | 1.01× | 1.02× |
| Demo profile (600 frames): `build_p95_us` | 4788 / 4924 | 4658 / 4873 | 4776 / 4707 | 1.00× | 0.98× |
| Demo profile (600 frames): `raster_p50_us` | 2939 / 2888 | 2589 / 2816 | 2753 / 2577 | 0.99× | 0.91× |
| Demo profile (600 frames): `raster_p95_us` | 4067 / 4069 | 3614 / 3704 | 3676 / 3628 | 1.00× | 0.90× |
| Pointer driver (600 frames): `build_p50_us` | 2870 / 2855 | 2421 / 1734 | 2479 / 2507 | 1.20× | 0.87× |
| Pointer driver (600 frames): `build_p95_us` | 5090 / 4547 | 3577 / 2539 | 3830 / 3556 | 1.21× | 0.77× |
| Pointer driver (1 move/frame): `single_dispatch_p50_us` | 44 / 44 | 271 / 186 | 54 / 53 | 0.23× | 1.22× |
| Pointer driver (128 moves × 200): `batch_dispatch_p50_ns` | 1426.4 / 1415.3 | 24900.1 / 25805.8 | 1248.0 / 1253.1 | 0.049× | 0.88× |
| Pointer driver (128 moves × 200): `batch_dispatch_mean_ns` | 1590.8 / 1634.6 | 25232.3 / 26652.9 | 1444.1 / 1408.4 | 0.055× | 0.88× |

Multi-move pointer dispatch drops from 24.9–25.8 µs/move (`SERIES`) to
1.25 µs/move (`FIX`, 20.3× faster than `SERIES` and 12 % faster than `BASE`),
live single-move dispatch drops from 186–271 µs to 53–54 µs, and full-page
demo frame times stay unchanged vs `SERIES` (0 frames over 120 Hz, preserving
the ~10 % Vulkan Impeller raster gain over `BASE`).

## Core Wasm regression (2026-12-03)

Compared main `145a75c3`, each core revision of the reviewed series, and its
head `0837e6a8`, using the **same suite from `0837e6a8`** throughout. In
particular, `resize.pointer` changes its selection on all 1,024 moves and
`hitTest.grid` uses the full 32 by 32 grid, unlike the earlier probes above.
Each revision's library was extracted with `git show` into an ignored directory
of the working tree; the suite and timing runner were copied without changing
the workloads, timings or baseline branch. Dependencies came from the resolved
workspace. Nothing was checked out over the working files.

Dart 3.14.0-315.3.beta, macOS 27.0.1 arm64, Node v24.22.1; dart2wasm `-O2`.
The bisect ran the revisions forward, then backward, one process at a time:
two runs per revision, with ABBA ordering for every pair. Each run reports the
median of nine batches after 300 ms warm-up, with at least 50 ms and 200 clock
steps per batch, as `bench_runner.dart` specifies. Cells give both runs, in
ns per operation.

| Revision | resize.pointer | resize.pointer.controller | hitTest.grid |
|---|---:|---:|---:|
| `145a75c3` | 5.01, 5.02 | 30.86, 27.55 | 4.28, 4.27 |
| `a57ae3c4` | 5.34, 5.31 | 26.84, 26.23 | 4.23, 4.23 |
| `f418f128` | 5.30, 5.28 | 26.60, 26.79 | 4.27, 4.30 |
| `1995af70` | 5.28, 5.34 | 23.06, 23.85 | 4.29, 4.22 |
| `71b53959` | 6.04, 5.98 | 24.47, 24.09 | 4.03, 3.96 |
| `5ebf13be` | 5.99, 6.08 | 23.60, 23.89 | 4.03, 4.04 |
| `6a4ccf07` | 6.49, 6.46 | 25.42, 24.97 | 3.98, 3.96 |
| `c80129b7` | 6.56, 6.54 | 28.29, 28.65 | 4.02, 4.04 |
| `6b8ff1b0` | 6.21, 6.30 | 27.74, 28.80 | 3.82, 3.82 |
| `6c902765` | 6.24, 6.27 | 28.13, 28.15 | 3.83, 3.85 |
| `0837e6a8` | 6.30, 6.19 | 28.87, 28.44 | 3.83, 3.88 |

The main move increase is `71b53959`: 5.31 to 6.01 ns, from the four saved
selection coordinates and their later reads. These preserve the selection of
upstream `started()` after a listener clears the current selection; removing
them would undo the listener fix. `6a4ccf07` adds the change-listener loop:
6.04 to 6.47 ns. Even the constant empty list still has a length load and a
loop branch in the optimized Wasm. Later changes do not add another steady
no-listener move cost. The allocating listener case also varies with later
revisions, although their event equality methods are not called by this suite.

Node does **not** reproduce the reported Chrome hit-test regression: its series
head is faster than main. Inspection of the generated Wasm nevertheless found
a cost introduced by the `h > 0` guard in `71b53959`: an integer-to-double
helper call. The existing `/ 2` also calls that helper. Using `2.0` and `0.0`
removes both conversions without changing the rectangles or handle order.

The fix keeps the upstream move structure and makes these local changes:

- Refresh the saved selection immediately before the locks and comparison,
  where brush.js:479 does, instead of before all the move geometry. The four
  fields and the behavior after clearing a selection remain intact.
- Represent no change listeners by null. An emission skips the loop; a
  nonempty list still uses copy-on-write edits, so a call in progress retains
  its listeners even if a callback removes the last one.
- Use double operands in the hit-test arithmetic (`adapt-brush-fast`).
- Prefer VM inlining for the emitter and hit test. The no-listener gate and
  geometry then stay in their callers on AOT, as the move step already does.

Isolated Wasm variants, two forward/reverse runs: the null listener list alone
moves in 5.58/5.59 ns versus 6.30/6.19 ns at the series head; double operands
alone hit-test in 2.63/2.85 ns versus 3.83/3.88 ns. Moving the saved-selection
refresh alone gives 6.14/6.29 ns; together, the three changes give
5.32/5.27 ns for moves and 2.67/2.62 ns for hit tests. Keeping the saved values
in four extra locals was slower (6.82/6.79 ns) and was not retained.

The first combined candidate was within 2% of the series head on AOT. A
separate AOT forward/reverse probe of that candidate and VM inlining of the
emitter, hit test, and both found a clear gain with both: moves
8.05/8.10 to 7.25/7.27 ns, controller moves 30.61/30.01 to 28.89/29.31 ns,
and hit tests 3.74/3.72 to 3.27/3.31 ns. Both hints are retained; they do not
change the Dart semantics or request inlining on the web compilers.

### Final runtime comparison

Separate binaries for main, series head and fix, compiled with `dart compile
exe`, `dart compile js -O4`, and `dart compile wasm -O2`. Each runtime ran
main, head, fix, fix, head, main: two fresh processes per side, ABBA for every
pair. No tests or compilers ran alongside these measurements. All five suite
checksums agree across revisions and runtimes, and every batch passes the
clock-floor check. Cells give the two run medians, ns per operation.

The first post-inlining Wasm block had substantial drift: unchanged main's
no-listener move went from 5.01 to 5.89 ns, and the fix's allocating listener
case was 33.09/32.92 versus the head's 31.88/30.45 ns. That entire block is
retained as `drift-*.jsonl`; it is not silently discarded. Wasm was repeated
once, in the same order, and that repeat is below. The pre-inlining candidate
and the final fix have identical Wasm instructions (`wasm-opt -S`, byte-for-byte
text comparison), so those earlier 5.32/5.27 ns move results remain evidence
for the same code. AOT and dart2js use the first post-inlining block.

| Runtime | Workload | Main `145a75c3` | Series `0837e6a8` | Fix |
|---|---|---:|---:|---:|
| Dart AOT | `resize.pointer` | 6.78, 6.69 | 8.10, 8.19 | 7.24, 7.22 |
| Dart AOT | `resize.pointer.controller` | 28.70, 28.15 | 31.31, 30.98 | 29.41, 30.02 |
| Dart AOT | `hitTest.grid` | 5.58, 5.49 | 3.77, 3.81 | 3.23, 3.28 |
| Node dart2js | `resize.pointer` | 8.33, 8.29 | 10.93, 10.77 | 10.66, 10.64 |
| Node dart2js | `resize.pointer.controller` | 22.54, 22.86 | 27.22, 27.26 | 26.89, 26.81 |
| Node dart2js | `hitTest.grid` | 3.35, 3.30 | 3.06, 3.00 | 3.00, 3.03 |
| Node dart2wasm | `resize.pointer` | 4.99, 5.00 | 6.25, 6.19 | 5.23, 5.32 |
| Node dart2wasm | `resize.pointer.controller` | 27.67, 27.69 | 28.07, 28.94 | 27.43, 26.98 |
| Node dart2wasm | `hitTest.grid` | 4.28, 4.24 | 3.83, 3.85 | 2.63, 2.64 |

Using the mean of the two run medians, the fix versus the series head improves
Wasm no-listener moves by 15%, listener moves by 5%, and hit tests by 31%.
AOT improves by 11%, 5%, and 14%, respectively. dart2js moves improve by about
2%; its listener and hit-test differences are small, with no regression. These are Node measurements, not a claim about Chrome or Pixel.
The retained upstream modifier/gesture semantics still cost time versus main
on the move workloads; the fix removes most of the added Wasm no-listener
cost after `f418f128` without reverting those semantics.

The package's 281 VM tests pass, including the upstream hit-region and
listener re-entrancy traces and the change-listener mutation tests. Formatting,
`dart analyze --fatal-infos packages/flutter_d3_brush_port apps/d3_demo`, the
package header check and `git diff --check` pass. The sandbox blocks CPU
probing via `sysctl`; VM tests used `FLUTTER_HOST_ARCH=arm64` so Flutter did
not misidentify this arm64 runtime as Intel and try to write a warning flag
outside the workspace. Chrome tests (`flutter test --platform chrome`) cannot
run in this sandbox; no browser timing or test result is claimed for this fix.
Raw JSONL runs and reproduction scripts are retained in
`.handover/d3-brush-review-2026-12-02/perf/codex-fix/` of the main repository;
temporary revision sources and binaries are in `.dart_tool/brush_perf/` of
the fix worktree.

## Reproduction

Run the benchmark driver from `packages/flutter_d3_brush_port`. The `cli` mode
writes one `.jsonl` file for each target and stops when the checks differ.
The `web` mode serves port 8787; visit `http://localhost:8787/?label=<browser>`
and the page runs baseline, optimized and JavaScript kernel legs. Android uses
`adb reverse tcp:8787 tcp:8787`. The `native` mode prepares a temporary Flutter
app; run `flutter run --release -d <device>` there. For profiling, run the demo
entry above in profile mode on a device. No shell files are required.

A repeat of the aligned final layout while the full VM suite ran recorded
604 macOS frames, zero over 16,667 µs and one over 8,333 µs. It is retained in
`benchmarks/demo-profile-macos-under-load.json`. The table above uses the final
repeat after the VM suite finished. The earlier, narrower overview profile is
also retained as `demo-profile-initial.json`; it is not the final-layout result.
