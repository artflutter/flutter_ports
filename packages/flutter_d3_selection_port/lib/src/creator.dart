// Ported from d3-selection v3.0.0 src/creator.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/namespace.dart';
import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, creates D3Node elements

/// A creator callback that constructs a new [D3Node] inheriting or overriding
/// the namespace of [parent].
typedef D3Creator = D3Node Function(D3Node? parent);

D3Creator _creatorInherit(String name) => (parent) {
  final uri = parent?.namespace ?? xhtml;
  return D3Node(name, namespace: uri);
};

D3Creator _creatorFixed(D3QualifiedName fullname) =>
    (_) => D3Node(fullname.local, namespace: fullname.space);

/// Given an element [name], returns a function that creates a new [D3Node] of
/// that name, assuming `parent` is the parent element for namespace
/// inheritance.
///
/// Ported from `creator` in `d3-selection/src/creator.js:20-25`.
D3Creator creator(String name) {
  final fullname = namespace(name);
  return switch (fullname) {
    D3QualifiedName() => _creatorFixed(fullname),
    D3LocalName(:final local) => _creatorInherit(local),
  };
}
