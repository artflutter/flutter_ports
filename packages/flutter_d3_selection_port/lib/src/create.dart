// Ported from d3-selection v3.0.0 src/create.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/creator.dart';
import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/select.dart';
import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, detached D3Node root.
final D3Node _defaultDocumentRoot = D3Node('html', namespace: xhtml);

/// Given an element [name], returns a single-element [D3Selection] containing a
/// newly detached [D3Node] with the given name and resolved namespace.
///
/// Ported from `create` in `d3-selection/src/create.js:4-6`.
D3Selection<Null> create(String name) =>
    select(creator(name)(_defaultDocumentRoot));
