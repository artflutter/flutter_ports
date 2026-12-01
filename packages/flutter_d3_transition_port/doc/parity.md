# d3-transition 3.0.1 parity

| Upstream source | Dart source | Status |
|---|---|---|
| src/index.js | lib/src/index.dart | ported |
| src/active.js | lib/src/active.dart | ported |
| src/interrupt.js | lib/src/interrupt.dart | ported |
| src/selection/index.js | – | n/a: no prototype of d3-selection; `transition`, `transitionFrom` and `interruptAll` take the targets |
| src/selection/interrupt.js | lib/src/selection/interrupt.dart | ported (`interruptAll`) |
| src/selection/transition.js | lib/src/selection/transition.dart | ported (`transition`, `transitionFrom`) |
| src/transition/attr.js | – | n/a: no DOM attribute; `tweenOf`, `tweenDouble`, `tweenColor` and the flat tweens |
| src/transition/attrTween.js | – | n/a: no DOM attribute; `tween` |
| src/transition/delay.js | lib/src/transition/delay.dart | ported (`delay`, `delayBy`, `delayGet`) |
| src/transition/duration.js | lib/src/transition/duration.dart | ported (`duration`, `durationBy`, `durationGet`) |
| src/transition/ease.js | lib/src/transition/ease.dart | ported (`ease`, `easeGet`) |
| src/transition/easeVarying.js | lib/src/transition/easeVarying.dart | ported |
| src/transition/end.js | lib/src/transition/end.dart | ported (`Future<void>`) |
| src/transition/filter.js | lib/src/transition/filter.dart | ported (a function; no selector) |
| src/transition/index.js | lib/src/transition/index.dart | ported (`D3Transition<T>`) |
| src/transition/interpolate.js | lib/src/transition/interpolate.dart | ported (the number and color branches) |
| src/transition/merge.js | lib/src/transition/merge.dart | ported |
| src/transition/on.js | lib/src/transition/on.dart | ported (`on`, `onGet`) |
| src/transition/remove.js | – | n/a: no DOM tree |
| src/transition/schedule.js | lib/src/transition/schedule.dart | ported (the seven states) |
| src/transition/select.js | – | n/a: no DOM tree |
| src/transition/selectAll.js | – | n/a: no DOM tree |
| src/transition/selection.js | lib/src/transition/index.dart | ported (`selection()`) |
| src/transition/style.js | – | n/a: no CSS style |
| src/transition/styleTween.js | – | n/a: no CSS style |
| src/transition/text.js | – | n/a: no DOM text |
| src/transition/textTween.js | – | n/a: no DOM text |
| src/transition/transition.js | lib/src/transition/transition.dart | ported (chained `transition()`) |
| src/transition/tween.js | lib/src/transition/tween.dart | ported (`tween`, `tweenGet`, `tweenValue`) |

The 33 upstream spec files keep their names and their 180 cases. 83 cases pass and 97 skip: 73
cases of the eleven DOM files skip as `n/a`, 7 cases skip as `n/a` because they compare a method
with the method of d3-selection or use a CSS selector, 4 cases of the document element skip as
`n/a`, and 13 coercion and type checks skip as `diverges: adapt-transition-typed-api`. Each case
runs on the VM, in Chrome with JavaScript and in Chrome with WebAssembly, with the fake clock of
d3-timer. The 12 Node.js reference cases compare each lifecycle event and each eased tween value
with upstream, and 40 seeded twin scenarios compare the flat channels with the frozen first port.
