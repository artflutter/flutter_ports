// Original code, not ported from d3-selection: the pure Dart public library.

/// A fully typed, pure Dart port of `d3-selection` 3.0.0 with zero Flutter or
/// HTML DOM imports (D3 ADR 0040).
///
/// Exports the lightweight retained-mode virtual scene tree (`D3Node`,
/// `D3Bounds`, `D3Event`, `D3EventInit`, `D3PointerEvent`, `D3Point`), the
/// zero-`RegExp` CSS selector engine (`selector`, `selectorAll`, `matcher`),
/// XML namespaces (`namespace`, `namespaces`, `xhtml`), scoped `D3Local<T>`
/// (`local`), typed `pointer`/`pointers`/`sourceEvent`, and the full keyed
/// D3 data-join engine (`select`, `selectAll`, `create`, `creator`,
/// `D3Selection<D>`, `D3DataJoin<D>`, `D3EnterSelection<D>`,
/// `D3EnterNode<D>`, `style`, `d3SelectionVersion`).
library;

export 'package:flutter_d3_selection_port/src/index.dart';
export 'package:flutter_d3_selection_port/src/scene/css_selector.dart';
export 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
export 'package:flutter_d3_selection_port/src/scene/d3_pointer_event.dart';
export 'package:flutter_d3_selection_port/src/upstream.dart';
